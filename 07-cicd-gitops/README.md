# Módulo 07 · CI/CD e GitOps

Objetivo: parar de fazer `kubectl apply` na mão. O CI (GitHub Actions) constrói e publica a imagem; o Argo CD puxa do git e aplica no cluster.

```
git push (app) ─► GitHub Actions ─► ghcr.io/…:sha
git push (este repo, tag nova no overlay) ─► Argo CD detecta ─► sync no cluster
```

## 1. CI: imagem no GHCR

1. Copie `workflows/build-push-ghcr.yml` para `.github/workflows/` do **Fisio-Gestor** e copie também o `Dockerfile` e o `nginx.conf` do módulo 02 para a raiz dele (no CI o contexto é o próprio repositório; troque `COPY --from=spa nginx.conf` por `COPY nginx.conf`).
2. Faça push. Em Actions acompanhe o build; em Packages aparece `fisio-gestor`.
3. Se o pacote for privado, o cluster precisa de credencial:

```bash
kubectl -n fisio-prod create secret docker-registry ghcr \
  --docker-server=ghcr.io --docker-username=Alessandro-Franca01 --docker-password=$GITHUB_TOKEN
```

## 2. GitOps com Argo CD

```bash
kubectl create namespace argocd
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl -n argocd rollout status deploy/argocd-server
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
kubectl -n argocd port-forward svc/argocd-server 8443:443      # https://localhost:8443  (usuário admin)

kubectl apply -f 07-cicd-gitops/argocd/app-fisio-gestor.yaml
```

Teste o ciclo completo:

1. Mude `newTag` em `06-kubernetes-producao/kustomize/fisio-gestor/overlays/prod/kustomization.yaml` para o sha que o CI gerou, commit e push.
2. Veja o Argo CD sincronizar sozinho (ou clique em Refresh).
3. Faça `kubectl -n fisio-prod scale deploy/fisio-gestor --replicas=1`. O selfHeal volta para 3.

## Exercícios

1. Automatize o passo 1: um job no CI do app que abre PR neste repositório trocando a tag (ou use o Argo CD Image Updater).
2. Faça o workflow quebrar com CVE alta (`fail-build: true`) e corrija trocando a imagem base.
4. Fixe cada `uses:` pelo SHA do commit (ex.: `actions/checkout@<sha> # v6`) e configure o Dependabot para atualizar. Leia o caso do [ataque às tags do trivy-action](https://www.aquasec.com/blog/trivy-supply-chain-attack-what-you-need-to-know/) para entender o motivo.
3. Crie a Application do `estoque` (`argocd/app-estoque-helm.yaml`) e compare a tela do Argo CD de um app Helm com a de um Kustomize.
