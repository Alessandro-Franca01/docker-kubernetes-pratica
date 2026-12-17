# Projeto 1 · site-darcilene em container

O site hoje é gerado por `node build.mjs` e servido pelo Caddy. Aqui o mesmo fluxo vira uma imagem com **multi-stage build**: o Node só existe no estágio de build e a imagem final tem apenas o Caddy e o `dist/` (cerca de 25 MB de conteúdo).

```bash
./scripts/clonar-apps.sh                       # uma vez, na raiz do repositório
docker compose -f 01-docker-fundamentos/projeto-site-darcilene/compose.yaml up -d --build
curl -I localhost:8080/            # 200
curl -I localhost:8080/sobre       # URL limpa via try_files
curl -I localhost:8080/assets/...  # Cache-Control immutable
```

Sem Compose, o mesmo build fica assim (repare no `--build-context`, que traz o Caddyfile deste repositório):

```bash
docker build \
  -f 01-docker-fundamentos/projeto-site-darcilene/Dockerfile \
  --build-context config=01-docker-fundamentos/projeto-site-darcilene \
  -t site-darcilene:local apps/site-darcilene
```

## Exercícios

1. Compare `docker image ls` do estágio de build (`--target build`) com a imagem final.
2. Crie um `.dockerignore` em `apps/site-darcilene` ignorando `uploads/` e `node_modules/` e veja o "transferring context" cair.
3. Rode com `--read-only --tmpfs /data --tmpfs /config` e confirme que o site continua no ar (container imutável).
4. Bônus: suba um `cloudflare/cloudflared` no mesmo compose apontando para `http://site:8080`, como no seu plano de produção.
