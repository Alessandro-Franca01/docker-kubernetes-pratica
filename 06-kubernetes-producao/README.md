# Módulo 06 · Kubernetes para produção

Objetivo: empacotar e padronizar os deploys (Helm e Kustomize), fechar o cluster (NetworkPolicy, RBAC, quotas, Pod Security) e enxergar o que acontece (Prometheus e Grafana).

## Helm: um chart para todos os seus apps Laravel

O chart `helm/laravel-app` gera Deployment (nginx + php-fpm), worker, Job de migração como hook, Service, HTTPRoute, HPA, PDB e, para estudo, MariaDB e Redis.

```bash
helm lint 06-kubernetes-producao/helm/laravel-app
helm template estoque 06-kubernetes-producao/helm/laravel-app \
  -f 06-kubernetes-producao/helm/values-estoque.yaml --set secrets.values.APP_KEY=x | less

helm upgrade --install estoque 06-kubernetes-producao/helm/laravel-app -n estoque-helm --create-namespace \
  -f 06-kubernetes-producao/helm/values-estoque.yaml \
  --set secrets.values.APP_KEY="base64:$(openssl rand -base64 32)" \
  --set secrets.values.DB_PASSWORD="$(openssl rand -hex 16)" \
  --set secrets.values.ADMIN_PASSWORD=admin-estudo-123
open http://estoque-helm.localhost

helm list -A
helm history estoque -n estoque-helm
helm rollback estoque 1 -n estoque-helm
```

Projeto 7: instale a **api-atendimento-docimiciliar** com o mesmo chart (`values-atendimento.yaml` tem os comandos de build). Dois apps, um chart, dois arquivos de values.

Atenção com `helm upgrade` e segredos gerados com `$(openssl ...)`: cada upgrade gera valores novos. Em produção use `secrets.create=false` + `secrets.existingSecret` (Secret criado uma vez, ou via Sealed Secrets / External Secrets).

## Kustomize: mesmo YAML, ambientes diferentes

```bash
kubectl kustomize 06-kubernetes-producao/kustomize/fisio-gestor/overlays/dev    # só renderiza
kubectl apply -k 06-kubernetes-producao/kustomize/fisio-gestor/overlays/dev
kubectl diff  -k 06-kubernetes-producao/kustomize/fisio-gestor/overlays/prod
```

| | dev | prod |
|---|---|---|
| Namespace | fisio-dev | fisio-prod |
| Réplicas | 1 | 3, espalhadas por nó |
| Imagem | fisio-gestor:local | ghcr.io/…/fisio-gestor:1.0.0 |
| Host | fisio-dev.localhost | fisio.localhost |

Helm ou Kustomize? Helm quando você distribui um pacote parametrizável (o chart Laravel serve a vários apps). Kustomize quando é o mesmo app em ambientes diferentes, sem template. O Argo CD (módulo 07) entende os dois.

## Segurança (pasta `seguranca`)

```bash
kubectl apply -f 06-kubernetes-producao/seguranca/
kubectl auth can-i get secrets -n estoque --as=system:serviceaccount:estoque:dev-leitura
kubectl -n estoque run teste --rm -it --image=busybox -- nc -zv -w 2 mariadb 3306   # bloqueado pela NetworkPolicy
kubectl -n estoque run priv --image=busybox --privileged -- sleep 1d                 # rejeitado pelo Pod Security
```

## Observabilidade

Veja [observabilidade/README.md](observabilidade/README.md).

## Exercícios

1. Adicione ao chart um `CronJob` opcional para `schedule:run` (valor `scheduler.enabled`).
2. Faça o chart aceitar `ingress` além de `HTTPRoute` com uma flag. Vale a pena? (pense no aposentamento do Ingress NGINX)
3. Escreva um teste do Helm (`templates/tests/`) que faz `wget` no Service e rode `helm test estoque -n estoque-helm`.
4. Mude a NetworkPolicy do banco para também permitir um pod com label `acesso-banco=true` e teste com `kubectl run --labels`.
