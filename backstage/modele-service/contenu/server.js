const http = require('node:http');

let requetes = 0;

const server = http.createServer((req, res) => {
  requetes += 1;
  if (req.url === '/health') {
    res.setHeader('Content-Type', 'application/json');
    return res.end('{"status":"ok"}');
  }
  if (req.url === '/metrics') {
    res.setHeader('Content-Type', 'text/plain; version=0.0.4');
    return res.end(`# TYPE http_requests_total counter\nhttp_requests_total ${requetes}\n`);
  }
  res.statusCode = 404;
  return res.end();
});

if (require.main === module) server.listen(4000);

module.exports = server;
