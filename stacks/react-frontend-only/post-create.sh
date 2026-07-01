#!/usr/bin/env bash
set -euo pipefail

sudo mkdir -p /home/node/.cache/node/corepack /home/node/.cache/yarn
sudo chown -R node:node /home/node/.cache

corepack enable

cd /workspaces/app
echo "Installing dependencies"
yarn install

echo
echo "Devcontainer is ready."
echo "Run: yarn dev --host 0.0.0.0  (or yarn start, depending on your tooling)"
