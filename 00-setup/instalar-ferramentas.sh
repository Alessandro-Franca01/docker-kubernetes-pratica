#!/usr/bin/env bash
# Instala kind, kubectl, helm e k9s em ~/.local/bin (Linux/WSL, amd64 ou arm64)
set -euo pipefail
BIN="$HOME/.local/bin"; mkdir -p "$BIN"
ARCH=$(uname -m); case "$ARCH" in x86_64) ARCH=amd64;; aarch64|arm64) ARCH=arm64;; esac

latest() { curl -fsSL "https://api.github.com/repos/$1/releases/latest" | grep -m1 '"tag_name"' | cut -d'"' -f4; }

echo ">> kind";    KIND=$(latest kubernetes-sigs/kind)
curl -fsSLo "$BIN/kind" "https://github.com/kubernetes-sigs/kind/releases/download/$KIND/kind-linux-$ARCH"

echo ">> kubectl"; KV=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
curl -fsSLo "$BIN/kubectl" "https://dl.k8s.io/release/$KV/bin/linux/$ARCH/kubectl"

echo ">> helm";    curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | HELM_INSTALL_DIR="$BIN" USE_SUDO=false bash

echo ">> k9s";     K9S=$(latest derailed/k9s)
curl -fsSL "https://github.com/derailed/k9s/releases/download/$K9S/k9s_Linux_$ARCH.tar.gz" | tar -xz -C "$BIN" k9s

chmod +x "$BIN"/kind "$BIN"/kubectl "$BIN"/k9s
echo; echo "Pronto. Garanta que $BIN está no PATH:  export PATH=\"\$HOME/.local/bin:\$PATH\""
