#!/usr/bin/env bash
set -euo pipefail

cd /workspaces/app

if [ -f Cargo.toml ]; then
  echo "Fetching Cargo dependencies"
  cargo fetch
else
  echo "No Cargo.toml yet - run 'cargo init' to get started."
fi

echo
echo "Devcontainer is ready."
echo "Run:  cargo run"
echo "Postgres: postgres:5432 (db: app, user: postgres, password: postgres)"
