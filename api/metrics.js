// Étape 222 : métriques Prometheus (nombre de requêtes, erreurs et latence)
const client = require("prom-client");

function createMetrics() {
  // Un registre par application : les tests peuvent créer plusieurs API
  const registry = new client.Registry();
  client.collectDefaultMetrics({ register: registry });

  const duration = new client.Histogram({
    name: "http_request_duration_seconds",
    help: "Durée des requêtes HTTP en secondes",
    labelNames: ["method", "route", "status"],
    buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5],
    registers: [registry],
  });

  function middleware(req, res, next) {
    if (req.path === "/metrics") return next();

    const stop = duration.startTimer();
    res.on("finish", () => {
      stop({
        method: req.method,
        // Le modèle de la route, et non l'URL : le nombre de séries reste limité
        route: req.route?.path ?? "autre",
        status: res.statusCode,
      });
    });
    next();
  }

  async function handler(req, res) {
    res.set("Content-Type", registry.contentType);
    res.end(await registry.metrics());
  }

  return { middleware, handler };
}

module.exports = { createMetrics };
