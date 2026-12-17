# Cola · Docker e Compose

| Tarefa | Comando |
|---|---|
| Listar containers (todos) | `docker ps -a` |
| Logs ao vivo | `docker logs -f --tail 100 <c>` |
| Entrar no container | `docker exec -it <c> sh` |
| Ver uso de recursos | `docker stats` |
| Inspecionar campo | `docker inspect -f '{{.State.Health.Status}}' <c>` |
| Camadas da imagem | `docker history <img>` |
| Build com alvo e args | `docker build --target app --build-arg X=1 -t nome:tag .` |
| Build multi-arquitetura | `docker buildx build --platform linux/amd64,linux/arm64 --push -t … .` |
| Limpar tudo que não está em uso | `docker system prune -a --volumes` (cuidado) |
| Espaço em disco | `docker system df` |
| Copiar arquivo | `docker cp <c>:/caminho ./local` |
| Compose: subir rebuildando | `docker compose up -d --build` |
| Compose: logs de um serviço | `docker compose logs -f app` |
| Compose: comando avulso | `docker compose run --rm app php artisan tinker` |
| Compose: config final resolvida | `docker compose config` |
| Compose: escalar | `docker compose up -d --scale worker=3` |
| Compose: derrubar com volumes | `docker compose down -v` |
