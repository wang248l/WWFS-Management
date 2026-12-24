#!/bin/bash
# Deploy to the new droplet (2026-12-24). Run from the Mac mini (only its key can log in):
#   bash scripts/deploy-new-server.sh            # deploys the current branch's committed HEAD
#   bash scripts/deploy-new-server.sh <git-ref>  # or a branch / commit
# Ships the committed tree with git archive (never the working copy, never .env), then rebuilds and restarts.
# The server's .env and data volumes are not touched.
set -euo pipefail
HOST="${DEPLOY_HOST:-wwfs-new}"          # ssh alias: deploy@201.79.48.121, key ~/.ssh/wwfs_deploy_2026_12
REF="${1:-HEAD}"
cd "$(git rev-parse --show-toplevel)"
SHA=$(git rev-parse --short "$REF")
echo "Deploying $SHA to $HOST:/srv/WWFS-Management"
git archive --format=tar "$REF" | ssh "$HOST" "tar -C /srv/WWFS-Management -xf - && echo $SHA > /srv/WWFS-Management/.deployed-commit"
ssh "$HOST" "cd /srv/WWFS-Management && docker compose -p management build && docker compose -p management up -d"

ssh "$HOST" "docker ps --format '{{.Names}} {{.Status}}'"
echo "Done: $SHA"
