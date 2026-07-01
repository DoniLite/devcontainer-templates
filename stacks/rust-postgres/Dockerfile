FROM mcr.microsoft.com/devcontainers/rust:1-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client pkg-config libssl-dev \
    && rm -rf /var/lib/apt/lists/*
