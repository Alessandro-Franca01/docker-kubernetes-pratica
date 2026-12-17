# Módulo 05 · Kubernetes intermediário

Objetivo: tirar o `port-forward` de cena e rodar uma aplicação completa com estado: Gateway API, StatefulSet, PVC, Job, Secret, HPA e PDB.

> Por que Gateway API e não Ingress? O projeto Ingress NGINX foi aposentado em março de 2026 e a comunidade recomenda migrar para o Gateway API. Aqui usamos o Traefik como implementação, o mesmo proxy do módulo de Swarm.

## 1. Gateway API + Traefik

```bash
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
helm repo add traefik https://traefik.github.io/charts && helm repo update
helm upgrade --install traefik traefik/traefik -n traefik --create-namespace \
  -f 05-kubernetes-intermediario/traefik/values.yaml
kubectl get gatewayclass,gateway -A          # traefik-gateway: PROGRAMMED=True
```

Rotas para os sites do módulo 04 e um canary 90/10 do contador:

```bash
kubectl apply -f 05-kubernetes-intermediario/canary-contador-v2.yaml
kubectl apply -f 05-kubernetes-intermediario/rotas-sites.yaml
curl http://darcilene.localhost
curl http://fisio.localhost/pacientes
for i in $(seq 20); do curl -s http://contador.localhost | grep -o '"versao":"v[12]"'; done | sort | uniq -c
```

```
PC :80 ─► kind control-plane :30080 (NodePort) ─► Traefik ─► HTTPRoute (host) ─► Service ─► Pods
```

## 2. metrics-server (para `kubectl top` e HPA)

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
# no kind o kubelet usa certificado autoassinado:
kubectl -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
kubectl top nodes
```

## Projeto 6 · simples-estoque completo no Kubernetes (pasta `estoque`)

```bash
kind load docker-image estoque-app:local estoque-web:local --name estudo

kubectl apply -f 05-kubernetes-intermediario/estoque/00-namespace.yaml
kubectl -n estoque create secret generic estoque-secrets \
  --from-literal=APP_KEY="base64:$(openssl rand -base64 32)" \
  --from-literal=DB_PASSWORD="$(openssl rand -hex 16)" \
  --from-literal=ADMIN_PASSWORD="admin-estudo-123"

kubectl apply -f 05-kubernetes-intermediario/estoque/
kubectl -n estoque wait --for=condition=complete job/migrate --timeout=5m
kubectl -n estoque get pods,pvc,svc,httproute
open http://estoque.localhost
```

| Peça | Objeto | Por quê |
|---|---|---|
| Banco | StatefulSet + Service headless + volumeClaimTemplates | identidade fixa (`mariadb-0`) e disco próprio que sobrevive ao pod |
| Migração | Job com initContainer que espera o banco | roda uma vez, com retentativas (`backoffLimit`) |
| App | Deployment com 2 containers no mesmo Pod | nginx e php-fpm compartilham rede (`127.0.0.1:9000`) |
| Segredos | Secret montado como arquivos + `*_FILE` | o mesmo entrypoint do Compose e do Swarm |
| Escala | HPA por CPU (2 a 6 réplicas) | precisa de `resources.requests` definidos |
| Manutenção | PodDisruptionBudget | `kubectl drain` nunca derruba todas as réplicas |

## Exercícios

1. Apague o pod `mariadb-0`. Ele volta com o mesmo nome e os mesmos dados? Agora apague o PVC (com o pod parado) e compare.
2. Gere carga e veja o HPA escalar:
   `kubectl run carga --rm -it --image=busybox -- sh -c "while true; do wget -qO- http://estoque.estoque/login >/dev/null; done"` e em outro terminal `kubectl -n estoque get hpa -w`.
3. `kubectl drain estudo-worker --ignore-daemonsets --delete-emptydir-data` e observe o PDB segurando o app.
4. Troque a senha do banco no Secret. O que precisa reiniciar? (`kubectl rollout restart`) Por que o MariaDB não aceita a nova senha? (ela só é lida na primeira inicialização)
5. Crie um `CronJob` que roda `php artisan schedule:run` a cada minuto.
