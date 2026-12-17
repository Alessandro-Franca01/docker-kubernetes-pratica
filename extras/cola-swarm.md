# Cola · Docker Swarm

| Tarefa | Comando |
|---|---|
| Iniciar cluster | `docker swarm init --advertise-addr <ip>` |
| Token para entrar | `docker swarm join-token worker` (ou `manager`) |
| Nós | `docker node ls` |
| Drenar nó | `docker node update --availability drain <nó>` |
| Label em nó | `docker node update --label-add db=true <nó>` |
| Criar serviço | `docker service create --name web --replicas 3 -p 80:80 img` |
| Escalar | `docker service scale web=5` |
| Atualizar imagem | `docker service update --image img:2 web` |
| Rollback | `docker service rollback web` |
| Onde estão as réplicas | `docker service ps web` |
| Logs do serviço | `docker service logs -f web` |
| Deploy de stack | `docker stack deploy -c stack.yml nome` |
| Serviços da stack | `docker stack services nome` |
| Tarefas da stack | `docker stack ps nome --no-trunc` |
| Remover stack | `docker stack rm nome` |
| Criar segredo | `printf 'valor' \| docker secret create nome -` |
| Criar config | `docker config create nome arquivo` |
| Rede overlay | `docker network create -d overlay --attachable proxy` |

Portas que precisam estar abertas entre os nós: 2377/tcp (gestão), 7946/tcp+udp (descoberta), 4789/udp (overlay VXLAN).
