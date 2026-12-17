# Módulo 04 · Kubernetes: fundamentos

Objetivo: montar um cluster local e dominar os objetos do dia a dia (Pod, Deployment, Service, ConfigMap, Secret, probes, recursos) com seus próprios sites.

## Cluster local com kind

```bash
kind create cluster --name estudo --config 04-kubernetes-fundamentos/kind-config.yaml
kubectl get nodes -o wide            # 1 control-plane + 2 workers
kubectl cluster-info
```

As imagens locais não estão num registry, então carregue-as nos nós:

```bash
kind load docker-image contador:bom site-darcilene:local fisio-gestor:local --name estudo
```

## Parte 1 · contador (pasta `01-contador`)

```bash
kubectl apply -f 04-kubernetes-fundamentos/01-contador/
kubectl -n estudo get all
kubectl -n estudo get pods -o wide -w            # veja os pods espalhados nos workers

kubectl -n estudo port-forward svc/contador 3000:80
curl localhost:3000                               # host muda: o Service balanceia

# Self-healing
kubectl -n estudo delete pod -l app=contador --wait=false
kubectl -n estudo get pods -w

# Escala e rolling update
kubectl -n estudo scale deploy/contador --replicas=5
kubectl -n estudo set env deploy/contador APP_VERSION=v2   # muda o template = novo rollout
kubectl -n estudo rollout status deploy/contador
kubectl -n estudo rollout history deploy/contador
kubectl -n estudo rollout undo deploy/contador

# Depuração
kubectl -n estudo describe pod -l app=contador | less
kubectl -n estudo logs -l app=contador --prefix -f
kubectl -n estudo exec -it deploy/contador -- sh
kubectl -n estudo run tmp --rm -it --image=busybox -- wget -qO- http://contador   # DNS interno
kubectl -n estudo get events --sort-by=.lastTimestamp
```

## Projeto 5 · seus sites no cluster (pasta `projeto-sites`)

```bash
kubectl apply -f 04-kubernetes-fundamentos/projeto-sites/
kubectl -n sites get pods
kubectl -n sites port-forward svc/site-darcilene 8080:80   # http://localhost:8080
kubectl -n sites port-forward svc/fisio-gestor 8020:80     # http://localhost:8020
```

No módulo 05 o `port-forward` sai de cena e entra o Gateway (Traefik) com domínios.

## Exercícios

1. Quebre a readinessProbe do contador (path errado) e faça rollout. O que acontece com o tráfego? E o rollout trava?
2. Remova o `resources.limits` e rode `kubectl top pod` (precisa do metrics-server, módulo 05).
3. Coloque o `fisio-gestor` só em um worker usando `nodeSelector`, depois troque por `podAntiAffinity` para nunca ter duas réplicas no mesmo nó.
4. Gere o YAML sem escrever: `kubectl create deploy x --image=nginx --dry-run=client -o yaml`. Use isso como ponto de partida sempre.
5. Leia `kubectl explain deployment.spec.strategy --recursive`.
