#!/bin/sh
# Entrypoint do container Laravel.
# 1) Segredos em arquivo: para cada nome em SECRET_VARS, se existir NOME_FILE, exporta NOME
#    com o conteúdo do arquivo. Funciona igual com Docker secrets (Swarm) e Secrets do Kubernetes.
#    (lista explícita de propósito: varrer todo *_FILE pegaria coisas como SSL_CERT_FILE)
# 2) Gera os caches do Laravel com as variáveis de ambiente do runtime (não do build).
set -e

for name in ${SECRET_VARS:-APP_KEY DB_PASSWORD REDIS_PASSWORD MAIL_PASSWORD AWS_SECRET_ACCESS_KEY ADMIN_PASSWORD}; do
  file=$(printenv "${name}_FILE" || true)
  if [ -n "$file" ] && [ -r "$file" ]; then
    export "$name"="$(cat "$file")"
  fi
done

if [ "$1" = "php-fpm" ] && [ "${LARAVEL_CACHE:-true}" = "true" ]; then
  php artisan config:cache
  php artisan route:cache
  php artisan view:cache
fi

exec "$@"
