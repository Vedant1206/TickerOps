"""AZ39: after a destroy, is Azure really empty? (Azure SDK, no az CLI)
Run from TickerOps/:
  export AZURE_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
  python scripts/azure/cleanup_check.py; echo "exit=$?"
"""
import os
import sys

from azure.identity import DefaultAzureCredential
from azure.mgmt.keyvault import KeyVaultManagementClient
from azure.mgmt.resource.resources import ResourceManagementClient

SUB_ID = os.environ["AZURE_SUBSCRIPTION_ID"]  # from the shell, never hard-coded in git
KEEP = {"networkwatcherrg"}  # Azure makes this group itself, free → allowed to stay

credential = DefaultAzureCredential()  # reuses the az login token in ~/.azure
resources = ResourceManagementClient(credential, SUB_ID)
keyvaults = KeyVaultManagementClient(credential, SUB_ID)
leftovers = []  # everything that should not be here

# 1. resource groups (except the ones in KEEP)
for rg in resources.resource_groups.list():
    if rg.name.lower() not in KEEP:  # .lower() = Azure names ignore case
        leftovers.append(f"resource group  {rg.name}")

# 2. any resource outside KEEP groups (catches stray IPs, disks, NICs...)
for r in resources.resources.list():
    rg_name = r.id.split("/")[4]  # id = /subscriptions/<sub>/resourceGroups/<rg>/providers/...
    if rg_name.lower() not in KEEP:
        leftovers.append(f"resource        {r.type} {r.name}")

# 3. soft-deleted Key Vaults (hidden after destroy, still block reusing the name)
for vault in keyvaults.vaults.list_deleted():
    leftovers.append(f"deleted vault   {vault.name} (purge: az keyvault purge --name {vault.name})")

if leftovers:
    print(f"FAIL  {len(leftovers)} leftover(s):")
    for item in leftovers:
        print(f"  {item}")
    sys.exit(1)  # 1 = not clean
print("PASS  Azure is empty (only NetworkWatcherRG)")
sys.exit(0)  # 0 = clean