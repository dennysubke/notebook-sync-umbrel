# Notebook sync for Umbrel

This repository builds Linux AMD64 and ARM64 containers for the [sync server CLI by Alyx Labs](https://github.com/Alyx-Labs/papercraft/tree/v0.16.2/apps/papercraft-server-cli). It is maintained independently for [Denny’s Umbrel App Store](https://github.com/dennysubke/dennys-umbrel-app-store/tree/master/denny-papercraft). The image includes the server only.

## Deployment

Use `ghcr.io/dennysubke/notebook-sync-umbrel:0.16.2` with a matching client. The store pins the multi-platform manifest by digest. The server listens on container port 8787 and stores its database and server identity in `/data`. Mount a private, persistent directory writable by UID and GID 1000. Stop the service before making a manual copy of that entire directory.

Keep the port on a private container network behind an authenticated HTTPS proxy. Registration is disabled by default. The Umbrel package enables account creation behind Umbrel login. Set `PAPERCRAFT_DISABLE_REGISTRATION=true` to close registration after provisioning. Read the [upstream server guide](https://github.com/Alyx-Labs/papercraft/blob/v0.16.2/docs/self-hosted-sync-server.md) before running the server separately.

## Build and verification

Run `docker build -t notebook-sync .` to build for the current host. The Dockerfile checks the upstream source archive against a pinned SHA-256 digest and compiles only the CLI with the upstream Cargo.lock. No patches are applied. Native GitHub runners check the CPU architecture, user, health response, protocol version, database initialization and restart before publishing a combined manifest.

The upstream software is available under MIT OR Apache-2.0. Its notices and license texts are in `/usr/share/doc/notebook-sync/` in the image. Upstream names belong to their owners. No endorsement by Alyx Labs or Umbrel is implied.
