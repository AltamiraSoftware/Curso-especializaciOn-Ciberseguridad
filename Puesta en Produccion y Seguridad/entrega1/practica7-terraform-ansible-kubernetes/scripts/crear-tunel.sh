#!/usr/bin/env bash
set -euo pipefail

mkdir -p "$HOME/.config/systemd/user"

cat > "$HOME/.config/systemd/user/practica7-tunnel.service" <<'UNIT'
[Unit]
Description=Practica7 SSH tunnels to Kubernetes lab via Proxmox
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/ssh -N -T \
  -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o StrictHostKeyChecking=no \
  -L 127.0.0.1:30080:172.16.90.161:30080 \
  -L 127.0.0.1:16443:172.16.90.161:6443 \
  root@172.16.90.200
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
UNIT

if command -v loginctl >/dev/null 2>&1; then
  loginctl enable-linger "$USER" 2>/dev/null || true
fi

systemctl --user daemon-reload
systemctl --user enable --now practica7-tunnel.service
systemctl --user --no-pager --full status practica7-tunnel.service | sed -n '1,18p'

echo
echo "Web:        http://127.0.0.1:30080"
echo "Kubernetes: export KUBECONFIG=$(pwd)/kubeconfig-practica7-local"
echo "            kubectl get nodes"
