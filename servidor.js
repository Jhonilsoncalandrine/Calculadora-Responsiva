const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');

const PORT = 3000;
const DIR = __dirname;

const server = http.createServer((req, res) => {
  let filePath = path.join(DIR, req.url === '/' ? 'index.html' : req.url);
  
  const ext = path.extname(filePath);
  const contentTypes = {
    '.html': 'text/html; charset=utf-8',
    '.css': 'text/css',
    '.js': 'application/javascript',
    '.json': 'application/json'
  };
  
  fs.readFile(filePath, (err, content) => {
    if (err) {
      res.writeHead(404, { 'Content-Type': 'text/plain' });
      res.end('404 - Arquivo não encontrado\n');
      return;
    }
    
    res.writeHead(200, { 'Content-Type': contentTypes[ext] || 'text/plain' });
    res.end(content);
  });
});

server.listen(PORT, () => {
  const ip = Object.values(os.networkInterfaces())
    .flat()
    .filter(addr => addr.family === 'IPv4' && !addr.internal)
    .map(addr => addr.address)[0];
  
  console.log('\n✓ Servidor iniciado com sucesso!');
  console.log(`✓ URL Local: http://localhost:${PORT}`);
  if (ip) {
    console.log(`✓ Celular (mesma rede): http://${ip}:${PORT}`);
  }
  console.log('\nPressione CTRL+C para parar\n');
});
