#!/usr/bin/env bash
# Uso: ./enviar-imagem.sh estoque-app:local   -> disponível no cluster como registry:5000/estoque-app:local
set -euo pipefail
img="$1"; name="${img%%:*}"; tag="${img#*:}"
DOCKER_HOST= docker tag "$img" "localhost:5000/$name:$tag"
DOCKER_HOST= docker push -q "localhost:5000/$name:$tag"
echo "No stack use: registry:5000/$name:$tag"
