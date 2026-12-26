FROM rust:alpine@sha256:1906bb6dd3d6de828a5b0707f06fb35c1f1de4e79c3bceb0193df54e7caa6d32 AS builder
RUN apk add --no-cache musl-dev build-base
WORKDIR /src
ADD --checksum=sha256:c811e6f17d21e84c87a84558c80d35a59dfad88b775b84be433679b8cddde0f5 https://codeload.github.com/Alyx-Labs/papercraft/tar.gz/59b0e096b1a7c26baff753fe13e9b7ff5a38cf0d /tmp/source.tar.gz
RUN tar -xzf /tmp/source.tar.gz --strip-components=1 -C /src
ENV CARGO_PROFILE_RELEASE_LTO=off CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 CARGO_NET_RETRY=5
RUN cargo build --locked --release -p papercraft-server-cli --bin papercraft-server-cli && \
    target/release/papercraft-server-cli --version

FROM alpine:3.23.8@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2
LABEL org.opencontainers.image.source="https://github.com/dennysubke/notebook-sync-umbrel" \
      org.opencontainers.image.title="Notebook sync for Umbrel" \
      org.opencontainers.image.description="Community packaging of the unmodified upstream sync CLI for Linux" \
      org.opencontainers.image.version="0.16.2" \
      org.opencontainers.image.licenses="MIT OR Apache-2.0"
COPY --from=builder /src/target/release/papercraft-server-cli /usr/local/bin/papercraft-server-cli
COPY --from=builder /src/LICENSE-MIT /src/LICENSE-APACHE /src/NOTICE /src/ATTRIBUTION.md /src/THIRD-PARTY-LICENSES.md /src/apps/papercraft/assets/branding/LICENSE-brand.txt /usr/share/doc/notebook-sync/
RUN mkdir -p /data && chown 1000:1000 /data && chmod 0700 /data
USER 1000:1000
WORKDIR /data
ENV PAPERCRAFT_DATA_DIR=/data PAPERCRAFT_BIND=0.0.0.0:8787 PAPERCRAFT_DISABLE_REGISTRATION=true
EXPOSE 8787
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s CMD wget -qO /dev/null http://127.0.0.1:8787/api/v1/health || exit 1
ENTRYPOINT ["/usr/local/bin/papercraft-server-cli"]
CMD ["serve"]
