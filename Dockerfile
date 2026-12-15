FROM debian:bookworm-slim

# Tonutils-Proxy publishes a Linux binary for amd64 only.
# CI passes the newest release tag so a cached layer never pins an old binary.
ARG TARGETARCH=amd64
ARG TONUTILS_PROXY_VERSION=latest

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y ca-certificates wget && \
    if [ "$TONUTILS_PROXY_VERSION" = "latest" ]; then \
      URL="https://github.com/xssnick/Tonutils-Proxy/releases/latest/download/tonutils-proxy-cli-linux-${TARGETARCH}"; \
    else \
      URL="https://github.com/xssnick/Tonutils-Proxy/releases/download/${TONUTILS_PROXY_VERSION}/tonutils-proxy-cli-linux-${TARGETARCH}"; \
    fi && \
    wget -q "$URL" -O /usr/local/bin/tonutils-proxy && \
    chmod +x /usr/local/bin/tonutils-proxy && \
    apt-get purge -y wget && apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /ton-proxy

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
