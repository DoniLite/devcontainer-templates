#!/usr/bin/env bash
# Tear down one project's devcontainer: stop containers, drop its named
# volumes (node_modules caches, DB data, etc.) and remove the built image.
# Use this before running low on disk space, or before putting the laptop away.
set -euo pipefail

usage() {
  echo "Usage: $0 <path-to-.devcontainer>" >&2
  echo "Example: $0 ../obaas-survey/.devcontainer" >&2
  exit 1
}

[ $# -eq 1 ] || usage
DEVCONTAINER_DIR="$1"
[ -f "$DEVCONTAINER_DIR/docker-compose.yml" ] || {
  echo "No docker-compose.yml found in $DEVCONTAINER_DIR" >&2
  exit 1
}

cd "$DEVCONTAINER_DIR"

echo "Stopping containers and removing volumes for $(pwd)..."
docker compose down --volumes --remove-orphans

read -r -p "Also remove the built workspace image? [y/N] " REPLY
if [[ "$REPLY" =~ ^[Yy]$ ]]; then
  IMAGE="$(docker compose config --images | head -n1)"
  if [ -n "$IMAGE" ]; then
    docker image rm "$IMAGE" 2>/dev/null || echo "Image $IMAGE already gone or in use elsewhere."
  fi
fi

echo "Done. Disk usage reclaimed for this project."
docker system df
