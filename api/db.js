const { Pool } = require("pg");

if (!process.env.DATABASE_URL) {
  throw new Error("La variable DATABASE_URL est absente");
}

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 5000,
});

pool.on("error", (err) => {
  console.error("Erreur inattendue du pool PostgreSQL :", err.message);
});

// Étape 55 : les tables sont créées par les migrations Prisma, plus par l'API.
// Au démarrage, on vérifie seulement que la table attendue existe.
async function checkDatabase() {
  const { rows } = await pool.query("SELECT to_regclass('contacts') AS nom");

  if (!rows[0].nom) {
    throw new Error(
      "table contacts absente, exécuter les migrations (npm run migrate)"
    );
  }

  console.log("Base de données prête");
}

module.exports = { pool, checkDatabase };
