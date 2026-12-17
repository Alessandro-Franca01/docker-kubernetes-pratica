#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose ${LAB_EXTRA:-} up -d
echo ">> esperando os daemons..."
for n in manager1 worker1 worker2; do
  until docker compose exec -T $n docker info >/dev/null 2>&1; do sleep 1; done
done

docker compose exec -T manager1 docker swarm init --advertise-addr eth0 >/dev/null 2>&1 || true
TOKEN=$(docker compose exec -T manager1 docker swarm join-token -q worker)
MANAGER_IP=$(docker compose exec -T manager1 sh -c "ip -4 -o addr show eth0 | awk '{print \$4}' | cut -d/ -f1")
for n in worker1 worker2; do
  docker compose exec -T $n docker swarm join --token "$TOKEN" "$MANAGER_IP:2377" >/dev/null 2>&1 || true
done

# Label usado no projeto para fixar o banco num nó
docker compose exec -T manager1 docker node update --label-add db=true worker1 >/dev/null
docker compose exec -T manager1 docker node ls
echo
echo "Pronto. Agora rode:  export DOCKER_HOST=tcp://localhost:2375"
