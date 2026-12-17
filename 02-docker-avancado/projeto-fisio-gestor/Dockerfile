# syntax=docker/dockerfile:1
# SPA React/Vite servida por Nginx sem root. Contexto de build: apps/Fisio-Gestor
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
# cache do npm entre builds (BuildKit cache mount): o download não se repete
RUN --mount=type=cache,target=/root/.npm npm install
COPY . .
# Atenção: o Vite embute variáveis no bundle JS. Tudo que entrar aqui fica PÚBLICO no navegador.
ARG GEMINI_API_KEY=""
RUN GEMINI_API_KEY="$GEMINI_API_KEY" npm run build

FROM nginxinc/nginx-unprivileged:1.29-alpine
COPY --from=spa nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
