FROM ghcr.io/sagernet/sing-box:latest
# Nezha agent (monitoring) pinned release
ARG NEZHA_AGENT_VERSION=v2.5.2
RUN apk add --no-cache curl unzip \
 && curl -fsSL -o /tmp/nezha-agent.zip "https://github.com/nezhahq/agent/releases/download/${NEZHA_AGENT_VERSION}/nezha-agent_linux_amd64.zip" \
 && unzip -o /tmp/nezha-agent.zip -d /usr/local/bin \
 && chmod +x /usr/local/bin/nezha-agent \
 && rm -f /tmp/nezha-agent.zip
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
