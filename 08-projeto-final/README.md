# Módulo 08 · Projeto final: api-atendimento-docimiciliar do zero à produção

Sem roteiro passo a passo: use o que construiu nos módulos anteriores. Marque cada item quando conseguir demonstrar.

## Entregas

**Imagem**
- [ ] Build da API com o Dockerfile Laravel do módulo 02 (alvos `app` e `web`), sem root, sem segredo em camada
- [ ] Imagem publicada no GHCR por GitHub Actions a cada push, com varredura de CVE

**Compose (desenvolvimento)**
- [ ] `compose.yaml` com web, app, migrate, db e healthchecks; `docker compose up` sobe tudo do zero

**Swarm (VPS simples)**
- [ ] Stack com Traefik, segredos via `*_FILE`, migração como job e rolling update `start-first`
- [ ] Rollback automático demonstrado com uma imagem quebrada

**Kubernetes**
- [ ] Deploy pelo chart `laravel-app` (`values-atendimento.yaml`), banco em StatefulSet
- [ ] HTTPRoute em `atendimento.localhost`, HPA e PDB ativos
- [ ] NetworkPolicy: banco só aceita conexões da API
- [ ] Entregue pelo Argo CD: uma mudança de tag no git chega sozinha ao cluster

**Operação**
- [ ] Painel no Grafana com CPU e memória do namespace
- [ ] Runbook curto (`RUNBOOK.md`): como ver logs, como fazer rollback, como restaurar o banco

## Desafios extras

- Backup do MariaDB com CronJob (`mariadb-dump` para um PVC ou para o MinIO do seu repositório Storage-Minio).
- TLS com cert-manager no Gateway (listener `websecure`, certificado autoassinado no kind).
- Publicar o site-darcilene no cluster atrás do Cloudflare Tunnel (`cloudflared` como Deployment apontando para o Service).
- Trocar o kind por um k3s numa VPS ou numa VM e repetir o deploy com o Argo CD.
