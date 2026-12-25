
const express = require("express");
const cors = require("cors");

const profile = require("./data/profile");
const projects = require("./data/projects");
const skills = require("./data/skills");
const helmet = require("helmet");

const { contactSchema } = require("./validation/contact");
const { AppError, notFoundHandler, errorHandler } = require("./errors");

const app = express();
const PORT = process.env.PORT || 4000;
app.use(helmet());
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
app.post("/api/contact", (req, res) => {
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

  // Ne pas journaliser les données personnelles
  console.log("Nouveau message de contact reçu");

  res.status(201).json({
    success: true,
    message: "Message reçu, merci de votre contact",
    receivedAt: new Date().toISOString(),
  });
});

// Gestion centralisée des routes inconnues et des erreurs
app.use(notFoundHandler);
app.use(errorHandler);

// Démarrage du serveur
app.listen(PORT, "0.0.0.0", () => {
  console.log(`API démarrée sur le port ${PORT}`);
});