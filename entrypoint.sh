#!/bin/sh
# vpngate FRONT on Railway: sing-box VLESS+WS inbound.
# Railway terminates TLS at its edge and forwards WebSocket to $PORT.
# Required env: FRONT_UUID. Optional: FRONT_DOMAIN (WS Host header check value).
set -eu
: "${FRONT_UUID:?set FRONT_UUID}"
PORT="${PORT:-8080}"
FRONT_DOMAIN="${FRONT_DOMAIN:-}"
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
