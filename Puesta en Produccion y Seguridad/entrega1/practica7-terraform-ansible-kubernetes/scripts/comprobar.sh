#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KUBECONFIG_PATH="${KUBECONFIG:-$ROOT_DIR/kubeconfig-practica7}"

echo "== Cluster =="
kubectl --kubeconfig "$KUBECONFIG_PATH" get nodes -o wide

echo
echo "== Aplicacion =="
kubectl --kubeconfig "$KUBECONFIG_PATH" -n practica7 get pods,svc -o wide
kubectl --kubeconfig "$KUBECONFIG_PATH" -n practica7 rollout status deployment/web-practica7 --timeout=120s

NODE_IP="$(kubectl --kubeconfig "$KUBECONFIG_PATH" get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')"
echo
echo "URL: http://$NODE_IP:30080/"
curl -i "http://$NODE_IP:30080/"
