"""AZ38: Azure status from Python (Azure SDK, no az CLI).
Run from TickerOps/:
  export AZURE_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
  python scripts/azure/status.py
"""
import os

from azure.identity import DefaultAzureCredential
from azure.mgmt.containerservice import ContainerServiceClient
from azure.mgmt.resource.resources import ResourceManagementClient

RG = "tickerops-dev-rg"  # resource group
AKS = "tickerops-dev-aks"  # AKS cluster
SUB_ID = os.environ["AZURE_SUBSCRIPTION_ID"]  # from the shell, never hard-coded in git

# who am I? reuses the az login token in ~/.azure (no keys in code)
credential = DefaultAzureCredential()

# 1. everything inside the resource group
resources = ResourceManagementClient(credential, SUB_ID)
print(f"Resources in {RG}:")
for r in resources.resources.list_by_resource_group(RG):
    print(f"  {r.type:<55} {r.name}")  # :<55 = pad to 55 chars so names line up

# 2. AKS details
aks = ContainerServiceClient(credential, SUB_ID)
cluster = aks.managed_clusters.get(RG, AKS)
print(f"\nAKS {cluster.name}:")
print(f"  state:       {cluster.provisioning_state} / {cluster.power_state.code.value}")  # .value = plain "Running"
print(f"  k8s version: {cluster.kubernetes_version}")
for pool in cluster.agent_pool_profiles:
    print(f"  pool {pool.name}: {pool.count} x {pool.vm_size} (k8s {pool.orchestrator_version})")