#!/bin/bash
set -euo pipefail

# ────────────────────────────────────────────────
# Settings (override with environment variables)
# ────────────────────────────────────────────────
PORT="${PORT:-8080}"
LISTEN_IP="${LISTEN_IP:-0.0.0.0}"
CONFIG_PATH="${CONFIG_PATH:-/ton-proxy/global.config.json}"
VERBOSITY="${VERBOSITY:-2}"
NO_HTTP="${NO_HTTP:-false}"

if ! [[ "$VERBOSITY" =~ ^[0-9]+$ ]]; then
    echo "Warning: VERBOSITY must be a number (got '$VERBOSITY'), using 2"
    VERBOSITY=2
fi

cmd=("tonutils-proxy")
cmd+=("-addr" "${LISTEN_IP}:${PORT}")
cmd+=("-verbosity" "$VERBOSITY")

# A mounted global config is optional; without it the proxy fetches the
# official TON network config itself.
if [ -f "$CONFIG_PATH" ]; then
    echo "Using global config: $CONFIG_PATH"
    cmd+=("-global-config" "$CONFIG_PATH")
else
    echo "No global config at $CONFIG_PATH, the proxy will fetch the default TON network config"
fi

# Only proxy TON sites and refuse ordinary http:// sites.
if [ "$NO_HTTP" = "true" ]; then
    echo "Ordinary HTTP requests are blocked (NO_HTTP=true)"
    cmd+=("-no-http")
fi

echo ""
echo "Starting Tonutils proxy:"
printf '  %q' "${cmd[@]}"
echo ""
echo ""

exec "${cmd[@]}"
