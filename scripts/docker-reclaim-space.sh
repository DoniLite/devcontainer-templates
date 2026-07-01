#!/usr/bin/env bash
# Global Docker Desktop cleanup: reclaims disk across ALL projects on this
# machine, not just one. Destructive — removes stopped containers, unused
# networks, dangling/unused images, and unused volumes machine-wide.
# Run devcontainer-clean.sh for a single project instead if that's all you need.
set -euo pipefail

if [ "${1:-}" != "--yes" ]; then
  echo "This prunes Docker resources for EVERY project on this machine (not just one)." >&2
  echo "Re-run with --yes to confirm: $0 --yes" >&2
  docker system df
  exit 1
fi

echo "Before:"
docker system df
echo
docker system prune -af --volumes
echo
echo "After:"
docker system df
