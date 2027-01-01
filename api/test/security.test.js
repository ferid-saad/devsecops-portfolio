// Étape 59 : entrées invalides, tentatives d'injection et requêtes malformées
const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { startTestApi, validContact } = require("./helpers");

let api;
before(async () => { api = await startTestApi(); });
after(() => api.close());

const refused = [
  ["un corps vide", {}],
  ["un tableau à la place d'un objet", [validContact]],
  ["un nom qui n'est pas du texte", { ...validContact, name: 42 }],
  ["une injection NoSQL dans l'e-mail", { ...validContact, email: { $gt: "" } }],
  ["une injection SQL dans l'e-mail", { ...validContact, email: "a@b.c' OR '1'='1" }],
  ["un message trop long", { ...validContact, message: "x".repeat(2001) }],
  ["un champ non prévu", { ...validContact, isAdmin: true }],
];

for (const [label, body] of refused) {
  test(`refuse ${label} (400, rien en base)`, async () => {
    const before = api.queries.length;
    const res = await api.postContact(body);
    assert.equal(res.status, 400);
    assert.equal((await res.json()).success, false);
    assert.equal(api.queries.length, before);
  });
}

test("une tentative __proto__ ne pollue pas les objets", async () => {
  await api.postContact(
    '{"__proto__":{"isAdmin":true},"name":"Ferid","email":"a@example.com","message":"Un message valide"}'
  );
  assert.equal({}.isAdmin, undefined);
});

test("une injection SQL dans le message reste une simple valeur", async () => {
  const message = "Bonjour'); DROP TABLE contacts; --";
  const res = await api.postContact({ ...validContact, message });
  const { text, values } = api.queries.at(-1);
  assert.equal(res.status, 201);
  assert.ok(!text.includes("DROP TABLE"));
  assert.equal(values[3], message);
});

test("refuse un JSON malformé (400)", async () => {
  const res = await api.postContact('{"name": "Ferid",');
  assert.equal(res.status, 400);
  assert.equal((await res.json()).error, "JSON invalide");
});

test("refuse un corps qui n'est pas du JSON (400)", async () => {
  const res = await api.postContact("name=Ferid", { "Content-Type": "text/plain" });
  assert.equal(res.status, 400);
});

test("refuse un corps de plus de 10 Ko (413)", async () => {
  const res = await api.postContact({ ...validContact, message: "x".repeat(11000) });
  assert.equal(res.status, 413);
});

test("bloque après la limite de requêtes (429)", async () => {
  const limited = await startTestApi({ contactLimit: 2 });
  try {
    const codes = [];
    for (let i = 0; i < 3; i++) codes.push((await limited.postContact(validContact)).status);
    assert.deepEqual(codes, [201, 201, 429]);
  } finally {
    await limited.close();
  }
});

test("une panne de la base ne révèle aucun détail au client (500)", async (t) => {
  t.mock.method(console, "error", () => {});
  const broken = await startTestApi({
    query: () => { throw new Error("connexion refusée à postgres:5432"); },
  });
  try {
    const res = await broken.postContact(validContact);
    assert.equal(res.status, 500);
    assert.ok(!(await res.text()).includes("postgres"));
  } finally {
    await broken.close();
  }
});
