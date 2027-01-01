const { createApp } = require("../app");

// Démarre l'API sur un port libre avec une fausse base qui mémorise les requêtes SQL
async function startTestApi({ contactLimit = 1000, query } = {}) {
  const queries = [];
  const pool = {
    query: async (text, values) => {
      queries.push({ text, values });
      if (query) return query(text, values);
      return { rows: [], rowCount: 1 };
    },
  };

  const server = createApp({ pool, contactLimit }).listen(0, "127.0.0.1");
  await new Promise((resolve) => server.once("listening", resolve));

  const url = `http://127.0.0.1:${server.address().port}`;
  const postContact = (body, headers = { "Content-Type": "application/json" }) =>
    fetch(`${url}/api/contact`, {
      method: "POST",
      headers,
      body: typeof body === "string" ? body : JSON.stringify(body),
    });

  return {
    url,
    queries,
    postContact,
    close: () => new Promise((resolve) => server.close(resolve)),
  };
}

const validContact = {
  name: "Ferid Saad",
  email: "ferid@example.com",
  subject: "Test API",
  message: "Ceci est un message de test valide.",
};

module.exports = { startTestApi, validContact };
