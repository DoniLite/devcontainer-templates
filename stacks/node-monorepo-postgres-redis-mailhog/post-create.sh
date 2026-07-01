#!/usr/bin/env bash
set -euo pipefail

sudo mkdir -p /home/node/.cache/node/corepack /home/node/.cache/yarn
sudo chown -R node:node /home/node/.cache

corepack enable

install_project() {
  local path="$1"

  echo "Installing dependencies in ${path}"
  cd "/workspaces/app/${path}"
  yarn install
}

install_project "backend"
install_project "frontend"

echo
echo "Devcontainer is ready."
echo "Frontend: cd frontend && yarn dev --host 0.0.0.0"
echo "Backend:  cd backend && yarn start:dev"
echo "Mailhog:  http://localhost:8025"
