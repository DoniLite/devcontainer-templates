FROM mcr.microsoft.com/devcontainers/go:1-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client redis-tools \
    && rm -rf /var/lib/apt/lists/*
