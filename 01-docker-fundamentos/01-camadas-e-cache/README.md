# 01 · Camadas e cache

```bash
cd 01-docker-fundamentos/01-camadas-e-cache/app

# 1. Build das duas versões e compare tamanho
docker build -f Dockerfile.ruim -t contador:ruim .
docker build -t contador:bom .
docker image ls contador

# 2. Veja as camadas de cada uma
docker history contador:bom

# 3. Mude uma linha do server.js e rebuild: observe quais passos dizem CACHED
docker build -t contador:bom .

# 4. Rode, teste e confira o healthcheck
docker run -d --name contador -p 3000:3000 contador:bom
curl localhost:3000
docker ps            # coluna STATUS mostra (healthy)
docker inspect --format '{{json .State.Health}}' contador

# 5. Pare e veja quanto tempo leva (o server.js trata SIGTERM, então é imediato)
time docker stop contador && docker rm contador
```

Desafio: comente o bloco `process.on('SIGTERM', ...)` do server.js, rebuild e meça o `docker stop` de novo. Por que passa a levar 10 segundos? Depois rode com `docker run --init` e compare. (dica: PID 1 não tem tratamento padrão de sinais; o Kubernetes faz a mesma coisa com `terminationGracePeriodSeconds`)
