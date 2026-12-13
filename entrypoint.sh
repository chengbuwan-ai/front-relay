#!/bin/sh
# vpngate FRONT on Railway: sing-box VLESS+WS inbound.
# Railway terminates TLS at its edge and forwards WebSocket to $PORT.
# Required env: FRONT_UUID. Optional: FRONT_DOMAIN (WS Host header check value).
# Optional Nezha monitoring: NZ_CLIENT_SECRET + NZ_UUID (+ NZ_SERVER override).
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
# Nezha agent (optional): reports this host to the Nezha dashboard.
if [ -n "${NZ_CLIENT_SECRET:-}" ] && [ -n "${NZ_UUID:-}" ]; then
  mkdir -p /etc/nezha-agent
  cat > /etc/nezha-agent/config.yml <<EOF
client_secret: ${NZ_CLIENT_SECRET}
debug: false
disable_auto_update: true
disable_force_update: true
insecure_tls: false
report_delay: 3
server: ${NZ_SERVER:-nezha.railway.internal:8008}
tls: false
uuid: ${NZ_UUID}
EOF
  chmod 600 /etc/nezha-agent/config.yml
  /usr/local/bin/nezha-agent -c /etc/nezha-agent/config.yml &
fi
exec sing-box run -c /etc/sing-box/config.json
