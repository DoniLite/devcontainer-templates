#!/usr/bin/env bash
set -euo pipefail

cd /workspaces/app

if [ -f go.mod ]; then
  echo "Downloading Go modules"
  go mod download
else
  echo "No go.mod yet - run 'go mod init <module>' to get started."
fi

echo
echo "Devcontainer is ready."
echo "Run:  go run ."
echo "Postgres: postgres:5432 (db: app, user: postgres, password: postgres)"
echo "Redis:    redis:6379"
