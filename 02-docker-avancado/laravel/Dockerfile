# syntax=docker/dockerfile:1
# Dockerfile genérico para apps Laravel (usado no simples-estoque e na api-atendimento).
# Um arquivo, dois alvos finais:
#   --target app  -> PHP-FPM com o código (porta 9000)
#   --target web  -> Nginx com os arquivos públicos, repassando o PHP para o FPM (porta 8080)
# Contexto de build: a pasta do app Laravel. Contexto extra "docker": esta pasta docker/.

ARG PHP_VERSION=8.4

# ---- dependências PHP (sem dev), cacheadas enquanto o composer.lock não mudar
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction

# ---- assets do front (Vite)
FROM node:22-alpine AS assets
WORKDIR /app
COPY . .
RUN if [ -f package.json ]; then (npm ci || npm install) && npm run build; else mkdir -p public/build; fi

# ---- imagem da aplicação (PHP-FPM)
FROM php:${PHP_VERSION}-fpm-alpine AS app
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_mysql bcmath intl zip opcache pcntl redis
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY --from=docker opcache.ini /usr/local/etc/php/conf.d/zz-opcache.ini
COPY --from=docker --chmod=755 entrypoint.sh /usr/local/bin/entrypoint

WORKDIR /var/www/html
COPY --chown=www-data:www-data . .
COPY --chown=www-data:www-data --from=vendor /app/vendor ./vendor
COPY --chown=www-data:www-data --from=assets /app/public/build ./public/build
RUN composer dump-autoload --optimize --no-dev --classmap-authoritative \
 && rm -rf node_modules tests .git \
 && mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache

USER www-data
EXPOSE 9000
ENTRYPOINT ["entrypoint"]
CMD ["php-fpm"]

# ---- servidor web (Nginx sem root), só com a pasta public/
FROM nginxinc/nginx-unprivileged:1.29-alpine AS web
ENV PHP_FPM_HOST=app
COPY --from=docker nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=app /var/www/html/public /var/www/html/public
EXPOSE 8080
