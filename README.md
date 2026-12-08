# Blakecoin Core container image

[![Image build](https://github.com/arqop/docker-blakecoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-blakecoin/actions/workflows/publish.yml)

This repository builds a Linux amd64 container for the existing Blakecoin Core daemon. The source is pinned to commit `ec31d52c84efddf8d53f867fb58b44c5c64628bb` in the ARQOP fork [https://github.com/arqop/Blakecoin](https://github.com/arqop/Blakecoin). The Dockerfile verifies upstream build inputs by checksum where applicable.

- Image: `ghcr.io/arqop/blakecoin:v0.25.2`
- Source fork: https://github.com/arqop/Blakecoin
- Source commit: `ec31d52c84efddf8d53f867fb58b44c5c64628bb`

Blakecoin’s canonical chain remains unresolved because Bernard’s advancing tip conflicts with Chainz’s Graveyard snapshot. Preserve the existing data and do not interpret migration as canonical-chain confirmation.

## Compose

The sample Compose file publishes the P2P port only. RPC remains private on a dedicated Docker bridge. The daemon uses a bind-mounted data directory, outside the image. Copy the existing chain and wallet data into `./blakecoin-data` before startup when migrating an existing node. Set ownership to UID/GID 1000 where needed.

```sh
mkdir -p blakecoin-data
docker compose up -d
```

GitHub Actions builds on pushes to `main` and publishes an immutable version tag when a `v*` Git tag is pushed.
