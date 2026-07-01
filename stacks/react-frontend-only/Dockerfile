FROM mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm

RUN mkdir -p /home/node/.cache/node/corepack /home/node/.cache/yarn \
    && chown -R node:node /home/node/.cache

RUN corepack enable
