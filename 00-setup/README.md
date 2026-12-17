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
