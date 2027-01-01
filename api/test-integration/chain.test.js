// Étape 60 : test d'intégration de la chaîne frontend -> API -> PostgreSQL
const { test, after } = require("node:test");
const assert = require("node:assert/strict");
const { Pool } = require("pg");

const FRONTEND_URL = process.env.FRONTEND_URL || "http://localhost:3000";
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const email = `integration-${Date.now()}@example.com`;

const send = (body) =>
  fetch(`${FRONTEND_URL}/api/contact`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

after(async () => {
  await pool.query("DELETE FROM contacts WHERE email = $1", [email]);
  await pool.end();
});

test("un message envoyé au frontend arrive dans PostgreSQL", async () => {
  const message = "Message d'intégration'); DROP TABLE contacts; --";
  const res = await send({ name: "Test Intégration", email, subject: "Chaîne", message });
  assert.equal(res.status, 201);

  const { rows } = await pool.query(
    "SELECT name, subject, message FROM contacts WHERE email = $1",
    [email]
  );
  assert.deepEqual(rows, [{ name: "Test Intégration", subject: "Chaîne", message }]);
});

test("un message invalide est refusé et n'est pas enregistré", async () => {
  const res = await send({ name: "A", email, message: "court" });
  assert.equal(res.status, 400);

  const { rows } = await pool.query(
    "SELECT count(*)::int AS total FROM contacts WHERE email = $1 AND name = 'A'",
    [email]
  );
  assert.equal(rows[0].total, 0);
});
