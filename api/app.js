const express = require("express");
const cors = require("cors");

const profile = require("./data/profile");
const projects = require("./data/projects");
const skills = require("./data/skills");
const helmet = require("helmet");
const { rateLimit } = require("express-rate-limit");

const { contactSchema } = require("./validation/contact");
const { AppError, notFoundHandler, errorHandler } = require("./errors");
const { createMetrics } = require("./metrics");

// L'application est créée par une fonction : les tests peuvent lui passer
// une fausse base de données et l'ouvrir sur un port libre.
function createApp({ pool, contactLimit = 5 }) {
  const app = express();
  app.use(helmet());

  // Étape 222 : /metrics est hors de /api, donc non exposé par l'Ingress
  const metrics = createMetrics();
  app.use(metrics.middleware);
  app.get("/metrics", metrics.handler);

  // L'API est derrière le serveur Next.js (et, en production, un reverse proxy) :
  // on fait confiance à 1 niveau de proxy pour lire l'adresse IP du visiteur
  app.set("trust proxy", 1);

  // Étape 51 : limite d'envoi sur la route de contact
  const contactLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // fenêtre de 15 minutes
    limit: contactLimit, // 5 requêtes maximum par défaut, par adresse IP et par fenêtre
    standardHeaders: "draft-7",
    legacyHeaders: false,
    handler: (req, res, next) =>
      next(
        new AppError(
          429,
          "Trop de messages envoyés, veuillez réessayer plus tard"
        )
      ),
  });

  // Middlewares généraux
  app.use(cors());
  app.use(express.json({ limit: "10kb" }));

  // Journalisation des requêtes
  app.use((req, res, next) => {
    console.log(`${new Date().toISOString()} ${req.method} ${req.url}`);
    next();
  });

  // Route principale
  app.get("/", (req, res) => {
    res.json({
      name: "DevSecOps Portfolio API",
      status: "running",
    });
  });

  // Étape 30 : Health check
  app.get("/api/health", (req, res) => {
    res.json({
      status: "ok",
      message: "L'API fonctionne",
      uptime: Math.round(process.uptime()),
      timestamp: new Date().toISOString(),
    });
  });

  // Étape 31 : Profil
  app.get("/api/profile", (req, res) => {
    res.json(profile);
  });

  // Étape 32 : Liste des projets
  app.get("/api/projects", (req, res) => {
    res.json(projects);
  });

  // Bonus : un projet par son ID
  app.get("/api/projects/:id", (req, res) => {
    const project = projects.find((p) => p.id === req.params.id);

    if (!project) {
      throw new AppError(404, "Projet introuvable");
    }

    res.json(project);
  });

  // Étape 33 : Compétences
  app.get("/api/skills", (req, res) => {
    res.json(skills);
  });

  // Étapes 46 + 48 + 49 : Contact avec validation Zod
  app.post("/api/contact", contactLimiter, async (req, res) => {
    const result = contactSchema.safeParse(req.body);

    if (!result.success) {
      throw new AppError(
        400,
        "Données invalides",
        result.error.issues.map((issue) => ({
          field: issue.path.join(".") || "body",
          message: issue.message,
        }))
      );
    }

    const { name, email, subject, message } = result.data;

    await pool.query(
      `INSERT INTO contacts (name, email, subject, message)
       VALUES ($1, $2, $3, $4)`,
      [name, email, subject ?? null, message]
    );

    console.log("Nouveau message de contact enregistré");

    res.status(201).json({
      success: true,
      message: "Message reçu, merci de votre contact",
      receivedAt: new Date().toISOString(),
    });
  });

  // Gestion centralisée des routes inconnues et des erreurs
  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}

module.exports = { createApp };
