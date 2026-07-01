#!/usr/bin/env bash
# Tear down THIS project's devcontainer: stop containers and drop its named
# volumes (node_modules caches, DB data, yarn/corepack caches). Run it from
# the host, after closing the devcontainer, once you're done testing/shipping
# a fix - no other repo or tool needed beyond Docker and this file.
#
# Works the same on Linux and on Windows via Git Bash, as long as Docker
# Desktop/Engine is running.
#
# To reclaim disk across every project on the machine instead of just this
# one, run: docker system prune -af --volumes
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

echo "Stopping containers and removing volumes for $(pwd)..."
docker compose down --volumes --remove-orphans

read -r -p "Also remove the built workspace image? [y/N] " REPLY
if [[ "$REPLY" =~ ^[Yy]$ ]]; then
  IMAGE="$(docker compose config --images | head -n1)"
  if [ -n "$IMAGE" ]; then
    docker image rm "$IMAGE" 2>/dev/null || echo "Image $IMAGE already gone or in use elsewhere."
  fi
fi

echo "Done."
docker system df
