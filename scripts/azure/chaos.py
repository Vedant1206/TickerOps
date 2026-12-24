"""AZ40: planned chaos. Block web traffic to the AKS nodes, then remove the block.
Run from TickerOps/:
  export AZURE_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
  python scripts/azure/chaos.py break   → /health stops answering
  python scripts/azure/chaos.py fix     → /health answers again
"""
import os
import sys

from azure.identity import DefaultAzureCredential
from azure.mgmt.containerservice import ContainerServiceClient
from azure.mgmt.network import NetworkManagementClient
from azure.mgmt.network.models import SecurityRule

SUB_ID = os.environ["AZURE_SUBSCRIPTION_ID"]  # from the shell, never hard-coded in git
RG = "tickerops-dev-rg"
AKS = "tickerops-dev-aks"
RULE = "chaos-block-web"  # name of the rule we add and later remove

credential = DefaultAzureCredential()  # reuses the az login token in ~/.azure

# the node NSG lives in the MC_ group that AKS creates (not owned by Terraform)
cluster = ContainerServiceClient(credential, SUB_ID).managed_clusters.get(RG, AKS)
node_rg = cluster.node_resource_group  # MC_tickerops-dev-rg_tickerops-dev-aks_canadacentral
network = NetworkManagementClient(credential, SUB_ID)
nsg = next(iter(network.network_security_groups.list(node_rg)))  # AKS makes exactly one

action = sys.argv[1] if len(sys.argv) > 1 else ""  # "break" or "fix" from the command line

if action == "break":
    rule = SecurityRule(
        priority=100,  # lower number = checked first, beats the AKS allow rule (500)
        direction="Inbound",
        access="Deny",
        protocol="Tcp",
        source_address_prefix="Internet",
        source_port_range="*",
        destination_address_prefix="*",
        destination_port_ranges=["80", "443"],  # web traffic only, kubectl still works
    )
    # begin_ = long-running Azure call; .result() waits until it's done
    network.security_rules.begin_create_or_update(node_rg, nsg.name, RULE, rule).result()
    print(f"BROKEN  deny 80/443 from Internet on {nsg.name}")
elif action == "fix":
    network.security_rules.begin_delete(node_rg, nsg.name, RULE).result()
    print(f"FIXED   rule {RULE} removed from {nsg.name}")
else:
    print("usage: python scripts/azure/chaos.py break|fix")
    sys.exit(2)  # 2 = wrong usage