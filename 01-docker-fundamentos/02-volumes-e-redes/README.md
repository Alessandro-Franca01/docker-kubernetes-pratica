# 02 · Volumes e redes

## Volumes: o dado sobrevive ao container

```bash
docker volume create dados-pg
docker run -d --name pg -e POSTGRES_PASSWORD=estudo -v dados-pg:/var/lib/postgresql/data postgres:17-alpine
docker exec -it pg psql -U postgres -c "create table nota(t text); insert into nota values ('sobrevivi');"
docker rm -f pg
docker run -d --name pg -e POSTGRES_PASSWORD=estudo -v dados-pg:/var/lib/postgresql/data postgres:17-alpine
sleep 3; docker exec -it pg psql -U postgres -c "select * from nota;"
docker rm -f pg && docker volume rm dados-pg
```

Bind mount (pasta do host, bom para desenvolvimento):

```bash
docker run --rm -v "$PWD":/src -w /src alpine ls -la
```

## Redes: DNS interno só na rede criada por você

```bash
docker network create estudo
docker run -d --name api --network estudo traefik/whoami
docker run --rm --network estudo alpine wget -qO- http://api      # resolve pelo nome
docker run --rm alpine wget -qO- -T 2 http://api                   # rede default: falha
docker network inspect estudo
docker rm -f api && docker network rm estudo
```

Desafio: suba dois containers `traefik/whoami` com `--network-alias web` na mesma rede e faça vários `wget http://web`. O que acontece com o balanceamento? (DNS round robin)
