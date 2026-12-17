# Módulo 03 · Docker Swarm

Objetivo: voltar a ter fluência em Swarm. Orquestração com a mesma sintaxe do Compose, ideal para VPS e clusters pequenos. Tudo roda num laboratório de 3 nós dentro do seu Docker.

## Lab: 3 nós no seu PC

```bash
cd 03-docker-swarm/lab
./criar-cluster.sh                       # manager1, worker1, worker2 + registry local
export DOCKER_HOST=tcp://localhost:2375   # a partir daqui seu "docker" fala com o manager
docker node ls
```

Para voltar ao Docker normal: `unset DOCKER_HOST`. Para apagar tudo: `./destruir-cluster.sh`.

> Cada nó é um container `docker:dind` com `privileged`. Se você estiver atrás de proxy corporativo, rode `LAB_EXTRA="-f compose.yaml -f meu-override.yaml" ./criar-cluster.sh` para montar certificados ou mirrors nos nós.

## Parte 1 · Serviços (pasta `01-servicos`)

Veja [01-servicos/README.md](01-servicos/README.md): criar, escalar, rolling update, rollback, drain de nó, constraints.

## Parte 2 · Traefik como porta de entrada (pasta `02-traefik`)

```bash
docker network create -d overlay --attachable proxy
docker stack deploy -c 02-traefik/stack.yml borda
curl -H "Host: whoami.localhost" http://localhost      # repita: Hostname muda
open http://localhost:8088                              # painel do Traefik
```

O Traefik lê os `deploy.labels` dos serviços pela API do manager e roteia por domínio. Publicado em `mode: host`, ele recebe o IP real do cliente.

## Projeto 4 · simples-estoque no Swarm (pasta `projeto-estoque`)

```bash
# 1. Imagens do módulo 02 no registry do lab
unset DOCKER_HOST
docker compose -f 02-docker-avancado/laravel/compose.yaml build
export DOCKER_HOST=tcp://localhost:2375
./03-docker-swarm/lab/enviar-imagem.sh estoque-app:local
./03-docker-swarm/lab/enviar-imagem.sh estoque-web:local

# 2. Segredos (ficam criptografados no Raft do manager, entregues em /run/secrets)
echo "base64:$(openssl rand -base64 32)" | docker secret create estoque_app_key -
openssl rand -hex 16                      | docker secret create estoque_db_password -
printf 'admin-estudo-123'                 | docker secret create estoque_admin_password -

# 3. Deploy
cd 03-docker-swarm/projeto-estoque
docker stack deploy -c stack.yml estoque
watch docker stack ps estoque
curl -I -H "Host: estoque.localhost" http://localhost/login
```

O que observar:

| Conceito | Onde no `stack.yml` |
|---|---|
| Segredos em arquivo (`*_FILE`), lidos pelo entrypoint | `x-laravel-env`, `secrets:` |
| Config versionada do cluster (php.ini) | `configs:` |
| Migração como **job** (`mode: replicated-job`) com retentativas | `migrate` |
| Rolling update `start-first` com rollback automático | `web`, `app` |
| Banco fixo num nó via label | `db` → `node.labels.db == true` |
| Limites de CPU e memória | `app.deploy.resources` |
| Rede overlay interna isolada do proxy | `networks: interno` |

## Exercícios

1. Atualize o `web` com uma tag nova e acompanhe `docker service ps estoque_web`. Depois force um erro (imagem inexistente) e veja o rollback automático.
2. Rotacione a senha do banco: crie `estoque_db_password_v2`, troque no stack com `source`/`target` e redeploy. Por que segredo no Swarm é imutável?
3. `docker node update --availability drain worker1`. O que acontece com o banco? (dica: volume local; é por isso que banco em Swarm pede storage compartilhado ou banco gerenciado)
4. Suba 3 managers e derrube um. O cluster continua? E com 2 de 3 fora? (quórum do Raft)
5. Faça o mesmo deploy para a **api-atendimento-docimiciliar** reaproveitando o Dockerfile Laravel do módulo 02.
