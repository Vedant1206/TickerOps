#!/bin/bash
set -e

# Container registries → tickeropsdevvp1206
REGISTRY="tickeropsdevvp1206.azurecr.io"

# Container registries → Services → Repositories
REPO="tickerops-app"

TAG=$(git log -1 --format=%h -- app/)

docker build --platform linux/amd64 -t $REGISTRY/$REPO:$TAG app/

az acr login --name tickeropsdevvp1206 

docker push $REGISTRY/$REPO:$TAG