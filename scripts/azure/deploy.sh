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

# install ArgoCD (pinned version) into its own namespace
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/install.yaml

# wait until Kubernetes knows the new "Application" type (fresh installs need a few seconds)
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=60s

# give ArgoCD the instruction card, with ${TAG} ${CLIENT_ID} ${TENANT_ID} filled in → ArgoCD deploys the app
envsubst < k8s/argocd/tickerops-dev.yaml | kubectl apply -f -