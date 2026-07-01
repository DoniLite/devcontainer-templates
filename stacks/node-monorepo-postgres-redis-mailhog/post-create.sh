#!/usr/bin/env bash
set -euo pipefail

sudo mkdir -p /home/node/.cache/node/corepack /home/node/.cache/yarn
sudo chown -R node:node /home/node/.cache

corepack enable

install_project() {
  local path="$1"

  echo "Installing dependencies in ${path}"
  cd "/workspaces/__PROJECT_SLUG__/${path}"
  yarn install
}

install_project "__BACKEND_DIR__"
install_project "__FRONTEND_DIR__"

echo
echo "Devcontainer is ready."
echo "Frontend: cd __FRONTEND_DIR__ && yarn dev --host 0.0.0.0"
echo "Backend:  cd __BACKEND_DIR__ && yarn start:dev"
echo "Mailhog:  http://localhost:8025"
