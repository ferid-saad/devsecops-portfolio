// Étape 58 : tests des routes de l'API Express
const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { startTestApi, validContact } = require("./helpers");

let api;
before(async () => { api = await startTestApi(); });
after(() => api.close());

test("GET /api/health répond 200 avec status ok", async () => {
  const res = await fetch(`${api.url}/api/health`);
  assert.equal(res.status, 200);
  assert.equal((await res.json()).status, "ok");
});

for (const route of ["projects", "skills"]) {
  test(`GET /api/${route} renvoie une liste non vide`, async () => {
    const res = await fetch(`${api.url}/api/${route}`);
    const data = await res.json();
    assert.equal(res.status, 200);
    assert.ok(Array.isArray(data) && data.length > 0);
  });
}

test("GET /api/projects/:id inconnu répond 404", async () => {
  const res = await fetch(`${api.url}/api/projects/inexistant`);
  assert.equal(res.status, 404);
});

test("une route inconnue répond 404 en JSON", async () => {
  const res = await fetch(`${api.url}/api/inconnue`);
  assert.equal(res.status, 404);
  assert.equal((await res.json()).success, false);
});

test("les en-têtes Helmet sont présents et X-Powered-By absent", async () => {
  const res = await fetch(`${api.url}/api/health`);
  assert.equal(res.headers.get("x-content-type-options"), "nosniff");
  assert.equal(res.headers.get("x-powered-by"), null);
});

test("POST /api/contact valide répond 201 et enregistre le message", async () => {
  const res = await api.postContact(validContact);
  assert.equal(res.status, 201);
  assert.deepEqual(api.queries.at(-1).values, [
    validContact.name,
    validContact.email,
    validContact.subject,
    validContact.message,
  ]);
});
