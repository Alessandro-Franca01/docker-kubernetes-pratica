# Docker → Swarm → Kubernetes · estudo prático

Roteiro de estudo com teoria curta (revisão) e muita prática usando projetos reais: **site-darcilene**, **Fisio-Gestor**, **simples-estoque** e **api-atendimento-docimiciliar**. As mesmas imagens passam por Compose, Swarm e Kubernetes, para comparar as ferramentas com o mesmo app.

- Teoria, comandos e checklist de progresso: [`docs/index.html`](docs/index.html) (abra no navegador ou publique no GitHub Pages pela pasta `docs/`)
- Guias rápidos: [`extras/`](extras/)

## Roteiro (cerca de 10 semanas, 5 a 6 horas por semana)

| Semana | Módulo | Prática principal |
|---|---|---|
| 0 | [00 · Ambiente](00-setup/) | Docker, kind, kubectl, Helm, k9s |
| 1 | [01 · Docker: revisão](01-docker-fundamentos/) | camadas, cache, sinais, volumes, redes, **site-darcilene** com Caddy |
| 2 | [02 · Docker avançado e Compose](02-docker-avancado/) | multi-stage, **Fisio-Gestor** (SPA), **simples-estoque** (Laravel + MariaDB + Redis) |
| 3–4 | [03 · Docker Swarm](03-docker-swarm/) | lab de 3 nós, serviços, Traefik, segredos, stack do estoque |
| 5 | [04 · Kubernetes: fundamentos](04-kubernetes-fundamentos/) | kind, Deployment, Service, probes, sites no cluster |
| 6–7 | [05 · Kubernetes intermediário](05-kubernetes-intermediario/) | Gateway API, StatefulSet, Job, HPA, estoque completo |
| 8 | [06 · Kubernetes para produção](06-kubernetes-producao/) | Helm (chart Laravel), Kustomize, NetworkPolicy, RBAC, Grafana |
| 9 | [07 · CI/CD e GitOps](07-cicd-gitops/) | GitHub Actions → GHCR, Argo CD |
| 10 | [08 · Projeto final](08-projeto-final/) | api-atendimento do zero à produção |

## Começando

```bash
git clone https://github.com/Alessandro-Franca01/docker-kubernetes-pratica.git
cd docker-kubernetes-pratica
./scripts/clonar-apps.sh        # Windows: .\scripts\clonar-apps.ps1
./00-setup/verificar.sh
```

Seus projetos são clonados em `apps/` (ignorado pelo git). Os Dockerfiles daqui usam `apps/<projeto>` como contexto de build, então os repositórios originais não são alterados.

## Estrutura

```
00-setup/                 ferramentas e verificação
01-docker-fundamentos/    exemplos curtos + projeto site-darcilene
02-docker-avancado/       Dockerfile Laravel genérico (app + web), Fisio-Gestor, compose do estoque
03-docker-swarm/          lab dind de 3 nós, Traefik, stack do estoque
04-kubernetes-fundamentos/ kind-config, contador, sites
05-kubernetes-intermediario/ Traefik + Gateway API, estoque completo (StatefulSet, Job, HPA)
06-kubernetes-producao/   chart Helm laravel-app, Kustomize, segurança, observabilidade
07-cicd-gitops/           workflow GHCR, Applications do Argo CD
08-projeto-final/         checklist de entrega
extras/                   colas de comandos, comparativo, diagnóstico
docs/index.html           parte teórica
```

## Como foi validado

Os exemplos de Docker, Compose e Swarm foram executados de ponta a ponta (builds, stack do estoque com login respondendo pelo Traefik num cluster de 3 nós). Os manifestos Kubernetes, o chart Helm e os overlays Kustomize foram validados com `helm lint`, `helm template` e `kubeconform` contra o schema do Kubernetes 1.35; rodar no kind é o seu primeiro exercício do módulo 04.
