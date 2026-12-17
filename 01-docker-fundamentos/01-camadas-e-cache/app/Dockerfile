# Versão boa: imagem slim, dependências antes do código (cache), usuário sem root,
# healthcheck e CMD em forma exec (o node recebe o SIGTERM direto).
FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package*.json ./
RUN npm install --omit=dev
COPY server.js ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s CMD wget -qO- http://localhost:3000/health || exit 1
CMD ["node", "server.js"]
