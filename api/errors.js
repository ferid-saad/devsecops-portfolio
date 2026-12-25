
// Erreur métier prévue : porte un code HTTP et un message destiné au client
class AppError extends Error {
  constructor(statusCode, message, details = []) {
    super(message);
    this.name = "AppError";
    this.statusCode = statusCode;
    this.details = details;
    Error.captureStackTrace?.(this, AppError);
  }
}

// Route inconnue
function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    error: "Route introuvable",
    details: [],
  });
}

// Gestionnaire central des erreurs
// Express reconnaît ce middleware grâce à ses quatre paramètres
function errorHandler(err, req, res, next) {
  // Si la réponse est déjà envoyée, laisser Express terminer
  if (res.headersSent) {
    return next(err);
  }

  // JSON malformé envoyé par le client
  if (err.type === "entity.parse.failed") {
    return res.status(400).json({
      success: false,
      error: "JSON invalide",
      details: [],
    });
  }

  // Corps de requête trop volumineux
  if (err.type === "entity.too.large") {
    return res.status(413).json({
      success: false,
      error: "Corps de requête trop volumineux",
      details: [],
    });
  }

  // Erreurs métier prévues (validation, etc.)
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      success: false,
      error: err.message,
      details: err.details || [],
    });
  }

  // Erreur inattendue : détails uniquement dans les logs du serveur
  console.error(
    `${new Date().toISOString()} Erreur non gérée :`,
    err
  );

  // Message générique envoyé au client
  return res.status(500).json({
    success: false,
    error: "Erreur interne du serveur",
    details: [],
  });
}

module.exports = {
  AppError,
  notFoundHandler,
  errorHandler,
};