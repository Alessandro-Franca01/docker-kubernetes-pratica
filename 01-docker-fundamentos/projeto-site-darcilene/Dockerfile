# Site institucional: build com Node, serve com Caddy (o mesmo servidor que você já usa).
# Contexto de build = apps/site-darcilene; o Caddyfile vem do contexto extra "config" (ver README)

# ---- estágio 1: gerar dist/ a partir dos .dc.html (build.mjs só usa módulos nativos do Node)
FROM node:22-alpine AS build
WORKDIR /src
COPY . .
RUN node build.mjs

# ---- estágio 2: só o resultado vai para a imagem final
FROM caddy:2-alpine
COPY --from=build /src/dist /srv
COPY --from=config Caddyfile /etc/caddy/Caddyfile
EXPOSE 8080
