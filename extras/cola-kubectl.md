# Cola · kubectl, Helm e kind

| Tarefa | Comando |
|---|---|
| Contexto atual | `kubectl config current-context` |
| Namespace padrão | `kubectl config set-context --current --namespace=estoque` |
| Tudo do namespace | `kubectl get all -n estoque` |
| Pods com nó e IP | `kubectl get pods -o wide` |
| Acompanhar | `kubectl get pods -w` |
| Por que não sobe? | `kubectl describe pod <p>` (veja Events) |
| Eventos recentes | `kubectl get events --sort-by=.lastTimestamp` |
| Logs (todas réplicas) | `kubectl logs -l app=x --prefix -f` |
| Logs do container anterior | `kubectl logs <p> -c app --previous` |
| Shell | `kubectl exec -it deploy/app -c app -- sh` |
| Pod descartável | `kubectl run tmp --rm -it --image=busybox -- sh` |
| Port-forward | `kubectl port-forward svc/x 8080:80` |
| YAML de partida | `kubectl create deploy x --image=img --dry-run=client -o yaml` |
| Documentação de campo | `kubectl explain deploy.spec.template.spec.containers.resources` |
| Diferença antes de aplicar | `kubectl diff -f arquivo.yaml` |
| Rollout | `kubectl rollout status\|history\|undo\|restart deploy/x` |
| Consumo | `kubectl top pods --containers` |
| Permissão | `kubectl auth can-i <verbo> <recurso> --as=<user>` |
| Decodificar segredo | `kubectl get secret s -o jsonpath='{.data.KEY}' \| base64 -d` |
| kind: carregar imagem | `kind load docker-image img:tag --name estudo` |
| kind: apagar cluster | `kind delete cluster --name estudo` |
| Helm: instalar/atualizar | `helm upgrade --install r chart -n ns -f values.yaml` |
| Helm: ver o que vai gerar | `helm template r chart -f values.yaml` |
| Helm: histórico/rollback | `helm history r -n ns` / `helm rollback r 1 -n ns` |
| Kustomize: renderizar | `kubectl kustomize overlays/dev` |
