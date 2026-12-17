# Módulo 00 · Ambiente

Objetivo: deixar a máquina pronta para todos os módulos. Meia hora, uma vez só.

## Ferramentas

| Ferramenta | Para quê | Verificar |
|---|---|---|
| Docker Desktop (Windows/macOS) ou Docker Engine (Linux) | containers, Compose, Swarm | `docker version` |
| kind | cluster Kubernetes dentro do Docker | `kind version` |
| kubectl | cliente do Kubernetes | `kubectl version --client` |
| Helm | pacotes do Kubernetes | `helm version` |
| k9s (opcional) | painel no terminal para o cluster | `k9s version` |

### Windows (PowerShell como admin)

```powershell
wsl --install                      # se ainda não tiver WSL2
winget install Docker.DockerDesktop
winget install Kubernetes.kind Kubernetes.kubectl Helm.Helm Derailed.k9s
```

Dica: rode os exemplos de dentro do WSL (Ubuntu). Volumes e permissões se comportam como em produção e os scripts `.sh` funcionam sem adaptação.

### Linux / WSL

```bash
./00-setup/instalar-ferramentas.sh   # instala kind, kubectl, helm e k9s em ~/.local/bin
```

## Teste rápido

```bash
docker run --rm hello-world
./00-setup/verificar.sh
```

## Organização do estudo

```bash
./scripts/clonar-apps.sh      # ou .\scripts\clonar-apps.ps1 no Windows
```

Isso clona seus projetos em `apps/` (fora do git deste repositório). Os Dockerfiles e manifestos deste repositório apontam para lá, então seus repositórios originais não são alterados.

## Recursos de máquina

Docker sozinho é leve. O que pesa são os laboratórios com vários "nós" (Swarm em dind e kind), que rodam vários daemons ao mesmo tempo, e as ferramentas de observabilidade.

| Recomendado | Mínimo (com cuidado) |
|---|---|
| 16 GB de RAM, 4 núcleos, 40 GB livres em SSD | 8 GB de RAM, 2 núcleos, 25 GB livres |

Quanto cada laboratório consome (memória para o Docker / a VM, aproximado):

| Módulo | O que roda | RAM | CPU |
|---|---|---|---|
| 01 · Docker | containers avulsos, site-darcilene | 1 GB | 1 |
| 02 · Compose | estoque: nginx, php-fpm, worker, MariaDB, Redis | 1,5 a 2 GB | 2 |
| 03 · Swarm | 3 nós dind + registry + Traefik + stack do estoque | 3 a 4 GB | 2 a 4 |
| 04 · K8s fundamentos | kind com 3 nós + sites | 3 a 4 GB | 2 a 4 |
| 05 · K8s intermediário | + Traefik, metrics-server, estoque | 4 a 5 GB | 4 |
| 06 · Produção | + Prometheus e Grafana | 6 a 8 GB | 4 |
| 07 · GitOps | + Argo CD | +1 GB | +1 |

Regras práticas:

- **Um laboratório por vez.** Antes do módulo 04, derrube o Swarm (`03-docker-swarm/lab/destruir-cluster.sh`). Antes de voltar ao Swarm, `kind delete cluster --name estudo`.
- **Com 8 GB:** use kind com 1 nó só (`kind create cluster --name estudo`, sem o `--config`), pule o Prometheus/Grafana ou instale depois de apagar o estoque, e no Swarm suba só `manager1` + `worker1`.
- **Disco:** imagens e camadas crescem rápido. Veja com `docker system df` e limpe entre módulos com `docker system prune` (adicione `-a --volumes` só se não precisar mais de nada parado).
- Feche navegador com muitas abas e IDEs pesadas durante os labs de Kubernetes.

## Configuração por sistema

### Windows (Docker Desktop + WSL2)

No Windows, o Docker roda numa VM do WSL2, e quem limita CPU e memória é o arquivo `%UserProfile%\.wslconfig` (não a tela do Docker Desktop):

```ini
# Máquina com 16 GB: memory=8GB. Com 8 GB: memory=5GB e processors=2.
[wsl2]
memory=8GB
processors=4
swap=4GB
```

Depois de salvar: `wsl --shutdown` no PowerShell e abra o Docker Desktop de novo.

- Docker Desktop → Settings → General: "Use the WSL 2 based engine" ligado. Settings → Resources → WSL Integration: ligue a sua distro (Ubuntu).
- **Guarde os projetos dentro do WSL** (`~/estudo` no Ubuntu, não em `/mnt/c/...`). Builds e volumes ficam muito mais rápidos.
- Porta 80 ocupada? Veja com `netstat -ano | findstr :80` (IIS, Skype antigo e outros servidores costumam usar). Pare o serviço ou mude a porta no `kind-config.yaml` e no lab do Swarm.
- Antivírus pode deixar builds lentos: exclua a pasta do WSL (`\\wsl$`) da varredura em tempo real, se a política permitir.

### macOS (Docker Desktop, OrbStack ou Colima)

Também é uma VM. No Docker Desktop: Settings → Resources → CPUs 4, Memory 8 GB, Swap 2 GB, Disk 64 GB.

- **Apple Silicon (M1 a M4):** as imagens precisam ter versão `arm64`. Todas as usadas aqui têm. Ao publicar no GHCR use o build multi-arquitetura do módulo 02.
- Ative em Settings → General: "Use Virtualization framework" e "VirtioFS" (volumes mais rápidos).
- **Porta 5000** é usada pelo AirPlay Receiver. O registry do lab do Swarm usa essa porta: desligue em Ajustes do Sistema → Geral → AirDrop e Handoff → Receptor AirPlay, ou troque para `5001:5000` no `03-docker-swarm/lab/compose.yaml`.
- Alternativas mais leves ao Docker Desktop: OrbStack, ou Colima (`colima start --cpu 4 --memory 8 --disk 60`). kind funciona nas duas.

### Linux (Docker Engine nativo)

Sem VM: os containers usam direto a CPU e a memória da máquina, então não há o que reservar. Cuidados:

```bash
# Rodar docker sem sudo (depois saia e entre de novo na sessão)
sudo usermod -aG docker $USER

# Limites de inotify: sem isto o kind com vários nós falha com "too many open files"
echo 'fs.inotify.max_user_watches=524288' | sudo tee /etc/sysctl.d/99-kind.conf
echo 'fs.inotify.max_user_instances=512'  | sudo tee -a /etc/sysctl.d/99-kind.conf
sudo sysctl --system
```

- Prefira uma distribuição com **cgroup v2** (Ubuntu 22.04+, Debian 12+, Fedora). O kind atual não sobe em cgroup v1. Confira com `stat -fc %T /sys/fs/cgroup` (deve mostrar `cgroup2fs`).
- Para evitar que um lab trave a máquina, dá para limitar a memória total dos containers com um slice do systemd, mas para estudo basta acompanhar com `docker stats` e `htop`.
- Se usar o Docker Desktop for Linux em vez do Engine, ele também roda numa VM: ajuste em Settings → Resources como no Mac.

### Conferindo antes de começar

```bash
docker info --format 'CPUs: {{.NCPU}}  Memória: {{.MemTotal}}'   # o que o Docker enxerga
docker system df                                                 # espaço usado
docker stats --no-stream                                         # consumo dos containers agora
kubectl top nodes                                                # no kind, depois do metrics-server
```
