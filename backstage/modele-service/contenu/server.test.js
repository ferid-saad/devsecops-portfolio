const assert = require('node:assert');
const test = require('node:test');
const server = require('./server');

test('le service répond et expose ses métriques', async (t) => {
  await new Promise((pret) => server.listen(0, pret));
  t.after(() => server.close());
  const base = `http://127.0.0.1:${server.address().port}`;

  assert.deepEqual(await (await fetch(`${base}/health`)).json(), { status: 'ok' });
  assert.match(await (await fetch(`${base}/metrics`)).text(), /http_requests_total \d+/);
  assert.equal((await fetch(`${base}/inconnu`)).status, 404);
});
