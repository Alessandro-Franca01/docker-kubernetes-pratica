# Mesmo conceito, três ferramentas

| Conceito | Compose | Swarm | Kubernetes |
|---|---|---|---|
| Unidade que roda | container | task | Pod |
| Descrição do app | `services:` | `services:` + `deploy:` | Deployment / StatefulSet |
| Réplicas | `--scale` | `deploy.replicas` | `spec.replicas` / HPA |
| Descoberta interna | DNS da rede | DNS + VIP do serviço | Service (ClusterIP) + DNS |
| Entrada HTTP | `ports:` | routing mesh / Traefik | Gateway API (HTTPRoute) |
| Configuração | `environment`, `env_file` | `configs:` | ConfigMap |
| Segredo | `secrets:` (arquivo) | `secrets:` (Raft criptografado) | Secret (+ Sealed/External Secrets) |
| Dado persistente | volume | volume (local ao nó) | PVC + StorageClass |
| Tarefa única | `run --rm` / serviço que termina | `mode: replicated-job` | Job / CronJob |
| Saúde | `healthcheck` | `healthcheck` | readiness / liveness / startup probes |
| Atualização | recria | `update_config` + rollback | RollingUpdate + `rollout undo` |
| Restrições de nó | - | `placement.constraints` | nodeSelector / affinity / taints |
| Pacote reutilizável | `include:` / extends | - | Helm / Kustomize |
| Para quando | dev e 1 servidor | poucos servidores, equipe pequena | escala, ecossistema, multi-time |
