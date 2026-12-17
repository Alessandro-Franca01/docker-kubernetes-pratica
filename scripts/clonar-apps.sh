#!/usr/bin/env bash
# Clona (ou atualiza) os projetos reais usados nas práticas para ./apps
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p apps
for repo in site-darcilene Fisio-Gestor simples-estoque api-atendimento-docimiciliar; do
  if [ -d "apps/$repo/.git" ]; then
    echo ">> atualizando $repo"; git -C "apps/$repo" pull --ff-only
  else
    echo ">> clonando $repo"; git clone --depth 1 "https://github.com/Alessandro-Franca01/$repo.git" "apps/$repo"
  fi
done
