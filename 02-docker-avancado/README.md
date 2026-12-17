# Módulo 02 · Docker avançado e Compose

Objetivo: imagens de produção (multi-stage, sem root, pequenas) e uma stack completa no Compose. As imagens daqui são reaproveitadas no Swarm e no Kubernetes.

## Projeto 2 · Fisio-Gestor (SPA React/Vite)

```bash
docker compose -f 02-docker-avancado/projeto-fisio-gestor/compose.yaml up -d --build
curl -I localhost:8020/pacientes/123     # 200: fallback de SPA no Nginx
```

Pontos de estudo: `RUN --mount=type=cache` (cache do npm entre builds), `ARG` no build do Vite (o valor vai parar no JS público!), `read_only: true` com `tmpfs`.

## Projeto 3 · simples-estoque (Laravel completo)

```bash
cd 02-docker-avancado/laravel
cp .env.example .env
sed -i "s#^APP_KEY=#APP_KEY=base64:$(openssl rand -base64 32)#" .env
docker compose up -d --build
docker compose ps                       # migrate: Exited (0), resto healthy
open http://localhost:8010              # login com ADMIN_EMAIL / ADMIN_PASSWORD
docker compose --profile ferramentas up -d   # Adminer em :8081
```

```
web (nginx :8080) ──fastcgi──► app (php-fpm :9000) ──► db (mariadb)
                                 worker (queue:work) ──► redis
migrate (roda uma vez) ─┘  depends_on: service_completed_successfully
```

O que este exemplo mostra:

| Conceito | Onde |
|---|---|
| Um Dockerfile, dois alvos (`--target app` e `--target web`) | `laravel/Dockerfile` |
| Dockerfile fora do contexto + `additional_contexts` | `compose.yaml` |
| `Dockerfile.dockerignore` específico do Dockerfile | `laravel/Dockerfile.dockerignore` |
| Healthchecks e `depends_on` com condições | `compose.yaml` |
| Job de migração que roda e termina | serviço `migrate` |
| Mesma imagem, comandos diferentes (app e worker) | `compose.yaml` |
| Âncoras YAML (`x-laravel-env`) para não repetir variáveis | `compose.yaml` |
| Profiles (`--profile ferramentas`) | serviço `adminer` |
| Segredos via `*_FILE` (preparação para Swarm/K8s) | `docker/entrypoint.sh` |

## Segurança e boas práticas

```bash
docker scout quickview estoque-app:local          # ou: trivy image estoque-app:local
docker scout cves --only-severity critical,high estoque-app:local
docker run --rm estoque-app:local id              # uid=82(www-data), não root
docker image history estoque-app:local            # nada de segredo em camadas
```

Checklist de imagem de produção: base slim/alpine com tag fixa, multi-stage, usuário sem root, `.dockerignore`, `HEALTHCHECK`, CMD em forma exec, sem segredo em `ARG`/`ENV`, `--read-only` sempre que possível.

## Registry: publicar no GitHub Container Registry

```bash
echo $GITHUB_TOKEN | docker login ghcr.io -u Alessandro-Franca01 --password-stdin
docker tag fisio-gestor:local ghcr.io/alessandro-franca01/fisio-gestor:1.0.0
docker push ghcr.io/alessandro-franca01/fisio-gestor:1.0.0

# Multi-arquitetura (amd64 + arm64, ex.: Raspberry Pi / Mac M):
docker buildx create --use --name multi
docker buildx build --platform linux/amd64,linux/arm64 \
  -f 02-docker-avancado/projeto-fisio-gestor/Dockerfile \
  --build-context spa=02-docker-avancado/projeto-fisio-gestor \
  -t ghcr.io/alessandro-franca01/fisio-gestor:1.0.0 --push apps/Fisio-Gestor
```

## Exercícios

1. Adicione um `HEALTHCHECK` no alvo `web` do Dockerfile Laravel e remova o do compose. Qual é melhor e por quê?
2. Quebre a migração de propósito (senha errada do banco) e veja o `app` não subir. Leia `docker compose logs migrate`.
3. Escale o worker: `docker compose up -d --scale worker=3`. Por que não dá para escalar o `web` do mesmo jeito? (porta publicada)
4. Faça a api-atendimento-docimiciliar usar o mesmo Dockerfile Laravel (troque só o `context`). Compare com o Dockerfile que ela já tem.
