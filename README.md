# front-relay

VLESS-over-WebSocket relay front for a personal VPN Gate subscription
(sing-box, single container). Deployed on Railway; TLS is terminated at
Railway's edge and WebSocket traffic is forwarded to the container port.

## Deploy on Railway

1. New project → Deploy from GitHub repo (this repo), or `railway up`.
2. Service → Variables: set `FRONT_UUID` to your own UUID (keep it secret;
   it is the only credential). Optionally set `FRONT_DOMAIN` to the public
   hostname clients will use as the WebSocket Host header.
3. Service → Settings → Networking: generate a public domain (or attach a
   custom domain). Clients connect with `wss://<domain>:443`, path `/`.
4. Prefer an Asia region (Singapore) for lower latency to JP/KR nodes.

## 中文说明

个人 VPN Gate 订阅的 VLESS-WS 前置中继（sing-box 单容器），部署在 Railway：
TLS 由 Railway 边缘终止，WebSocket 转发到容器端口。

1. Railway 新建项目 → 从 GitHub 仓库部署本仓库，或 `railway up`。
2. 服务 → Variables：设置 `FRONT_UUID` 为你自己的 UUID（保密，它是唯一凭据）；
   可选设置 `FRONT_DOMAIN` 为客户端使用的域名（WS Host 头）。
3. 服务 → Settings → Networking：生成公开域名或绑定自定义域名；
   客户端以 `wss://<域名>:443`、路径 `/` 连接。
4. 地区优先选亚洲（新加坡），到日韩节点延迟更低。

## Notes

- Railway's free plan sleeps idle services; regular client health-check
  traffic through the relay keeps it awake in practice.
- Outbound is direct TCP to the target hosts; keep the UUID private.
