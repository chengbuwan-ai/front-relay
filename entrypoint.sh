#!/bin/sh
# vpngate FRONT on Railway: sing-box VLESS+WS inbound + TCP relays.
# Railway terminates TLS at its edge and forwards WebSocket to $PORT.
# Required env: FRONT_UUID. Optional: FRONT_DOMAIN (WS Host header check value).
# TCP relays (dokodemo-door): 2222 -> Altare chengbuwan sshd (27305),
# 2223 -> Altare root gateway (25583). Targets overridable via env.
set -eu
: "${FRONT_UUID:?set FRONT_UUID}"
PORT="${PORT:-8080}"
FRONT_DOMAIN="${FRONT_DOMAIN:-}"
RELAY_HOST="${RELAY_HOST:-nl-ams04.altare.global}"
RELAY_PORT_USER="${RELAY_PORT_USER:-27305}"
RELAY_PORT_ROOT="${RELAY_PORT_ROOT:-25583}"
mkdir -p /etc/sing-box
cat > /etc/sing-box/config.json <<EOF
{
  "log": { "level": "info", "timestamp": true },
  "inbounds": [
    {
      "type": "vless",
      "tag": "vless-in",
      "listen": "::",
      "listen_port": ${PORT},
      "users": [ { "uuid": "${FRONT_UUID}" } ],
      "transport": {
        "type": "ws",
        "path": "/",
        "headers": { "Host": "${FRONT_DOMAIN}" }
      }
    },
    {
      "type": "dokodemo-door",
      "tag": "relay-user",
      "listen": "::",
      "listen_port": 2222,
      "network": "tcp",
      "override_address": "${RELAY_HOST}",
      "override_port": ${RELAY_PORT_USER}
    },
    {
      "type": "dokodemo-door",
      "tag": "relay-root",
      "listen": "::",
      "listen_port": 2223,
      "network": "tcp",
      "override_address": "${RELAY_HOST}",
      "override_port": ${RELAY_PORT_ROOT}
    }
  ],
  "outbounds": [
    { "type": "direct", "tag": "direct" }
  ],
  "route": { "final": "direct" }
}
EOF
sing-box check -c /etc/sing-box/config.json
exec sing-box run -c /etc/sing-box/config.json
