# Diagnóstico rápido

| Sintoma | Causa provável | Como confirmar |
|---|---|---|
| `ImagePullBackOff` no kind | imagem local não carregada no nó | `kind load docker-image …`; `imagePullPolicy: IfNotPresent` |
| `CrashLoopBackOff` | app sai logo ao subir (env faltando, erro de boot) | `kubectl logs <p> --previous` |
| Pod `Pending` | sem recurso no nó, PVC sem volume, nodeSelector impossível | `kubectl describe pod` → Events |
| `0/1 Ready` eterno | readinessProbe falhando | `describe` mostra a probe; teste com `exec … wget` |
| 502/404 no Traefik | HTTPRoute sem `parentRefs` certo ou Service sem endpoints | `kubectl get httproute -A`; `kubectl get endpointslices` |
| Laravel 500 com `APP_KEY` | segredo não montado ou `*_FILE` errado | `kubectl exec … -- printenv \| grep FILE`; `ls /run/secrets` |
| Laravel lê config velha | `config:cache` feito com env antiga | reinicie o pod (o entrypoint recacheia) |
| Swarm: serviço `0/1` | constraint impossível ou imagem inacessível no nó | `docker service ps --no-trunc <svc>` |
| Swarm: nó não entra | portas 2377/7946/4789 bloqueadas | `docker node ls`; firewall |
| `docker stop` demora 10 s | PID 1 sem tratamento de SIGTERM | `--init` ou trate o sinal no app |
| Build lento | cache invalidado cedo (COPY . antes de instalar deps) | `docker build --progress=plain` |
