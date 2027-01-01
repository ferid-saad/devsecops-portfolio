// Étape 222 : tests des métriques Prometheus
const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { startTestApi } = require("./helpers");

let api;
before(async () => { api = await startTestApi(); });
after(() => api.close());

test("GET /metrics compte les requêtes par route et par code", async () => {
  await fetch(`${api.url}/api/health`);
  await fetch(`${api.url}/api/projects/inexistant`);
  await fetch(`${api.url}/api/inconnue`);

  const res = await fetch(`${api.url}/metrics`);
  const text = await res.text();

  assert.equal(res.status, 200);
  assert.match(text, /http_request_duration_seconds_count\{method="GET",route="\/api\/health",status="200"\} 1/);
  assert.match(text, /route="\/api\/projects\/:id",status="404"\} 1/);
  assert.match(text, /route="autre",status="404"\} 1/);
  assert.match(text, /process_cpu_seconds_total/);
  assert.doesNotMatch(text, /inexistant/);
});
