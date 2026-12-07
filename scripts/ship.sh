#!/bin/bash 
set -e
TITLE="$1"
cd ~/Desktop/Devops/TickerOps
BRANCH=$(git branch --show-current)

if [ -z "$TITLE" ]; then
  echo "Usage: scripts/ship.sh \"feat(x): message\""
  exit 1
fi

if [ "$BRANCH" = "dev" ] || [ "$BRANCH" = "main" ]; then
  echo "Branch name cannot be 'dev' or 'main'. Please create a new branch for your changes."
  exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
  echo "There are uncommitted changes. Please commit or stash them before proceeding."
  exit 1
fi

git status
git push -u origin "$BRANCH"

gh pr create --base dev --head "$BRANCH" --title "$TITLE" --body ""
gh pr merge "$BRANCH" --merge
gh pr create --base main --head dev --title "release: $TITLE" --body ""
gh pr merge dev --merge

git checkout main
git pull
git checkout dev
git pull

git push origin --delete "$BRANCH"
git branch -d "$BRANCH"
git fetch --prune

git branch -a