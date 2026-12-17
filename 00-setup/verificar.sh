#!/usr/bin/env bash
# Confere se tudo que o estudo usa está instalado
for cmd in "docker version --format {{.Server.Version}}" "docker compose version --short" \
           "kind version" "kubectl version --client" "helm version --short"; do
  name=${cmd%% *}
  if out=$($cmd 2>/dev/null | head -1); then printf '  ok  %-8s %s\n' "$name" "$out"
  else printf '  --  %-8s NÃO encontrado\n' "$name"; fi
done
