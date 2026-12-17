# Swarm · serviços na mão

Com o lab no ar e `export DOCKER_HOST=tcp://localhost:2375`:

```bash
# Criar e escalar
docker service create --name web --replicas 3 --publish 80:80 traefik/whoami
docker service ps web                       # em quais nós cada réplica caiu
curl localhost                              # repita: routing mesh balanceia entre nós
docker service scale web=6

# Rolling update controlado
docker service update --update-parallelism 1 --update-delay 5s --image traefik/whoami:v1.10 web
docker service ps web                       # Running (novo) / Shutdown (antigo)
docker service rollback web

# Manutenção de nó
docker node update --availability drain worker2   # réplicas migram para os outros
docker node update --availability active worker2
docker service update --force web                 # rebalanceia

# Restringir onde roda
docker node update --label-add zona=a worker1
docker service update --constraint-add 'node.labels.zona==a' web

# Modo global: 1 réplica por nó (agentes de log, monitoramento)
docker service create --name agente --mode global alpine sleep 1d

# Inspecionar e limpar
docker service inspect --pretty web
docker service logs -f web
docker service rm web agente
```

Perguntas para responder sozinho:

- Diferença entre `--publish 80:80` (ingress, qualquer nó responde) e `mode=host` (só o nó com a réplica)?
- O que é o VIP de um serviço e quando usar `--endpoint-mode dnsrr`?
- Quantos managers você teria em produção e por quê número ímpar?
