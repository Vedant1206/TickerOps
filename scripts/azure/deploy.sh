#!/bin/bash
set -e

export TAG=$(git log -1 --format=%h -- app/)

terraform -chdir=azure/envs/dev apply -target=module.acr

./scripts/azure/build-push.sh

terraform -chdir=azure/envs/dev apply

export CLIENT_ID=$(terraform -chdir=azure/envs/dev output -raw app_client_id)
export TENANT_ID=$(terraform -chdir=azure/envs/dev output -raw tenant_id)

read -s -p "api-key value: " API_KEY
echo
until az keyvault secret set --vault-name tickerops-dev-kv-vp1206 --name api-key --value "$API_KEY" --query name -o tsv; do
  echo "role not ready yet, retrying in 15s"
  sleep 15
done

az aks get-credentials --resource-group tickerops-dev-rg --name tickerops-dev-aks --overwrite-existing

kubectl apply -f k8s/aks/namespaces.yaml -f k8s/configmap.yaml -f k8s/hpa.yaml

for f in k8s/aks/*.yaml; do
  if [ "$f" = "k8s/aks/namespaces.yaml" ]; then
    continue
  fi

  # read file f, and swap ${CLIENT_ID} etc. for the real values
  envsubst < "$f" | kubectl apply -f -
done