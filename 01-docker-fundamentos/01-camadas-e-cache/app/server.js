// Servidor mínimo: mostra o hostname do container e um contador em memória.
import http from 'node:http';
import os from 'node:os';

let visitas = 0;
const porta = process.env.PORT || 3000;

const server = http.createServer((req, res) => {
  if (req.url === '/health') return res.end('ok');
  visitas++;
  res.setHeader('content-type', 'application/json');
  res.end(JSON.stringify({ host: os.hostname(), visitas, versao: process.env.APP_VERSION || 'v1' }));
}).listen(porta, () => console.log(`ouvindo na porta ${porta}`));

// Como PID 1 o Node ignora SIGTERM se não houver handler: sem isto o `docker stop`
// espera 10 s e mata com SIGKILL. Com isto, o encerramento é imediato e limpo.
process.on('SIGTERM', () => {
  console.log('SIGTERM recebido, encerrando');
  server.close(() => process.exit(0));
});
