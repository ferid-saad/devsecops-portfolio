// Erreur "métier" prévue : porte un code HTTP et un message destiné au client
class AppError extends Error {
  constructor(statusCode, message, details) {
    super(message);
    this.name = "AppError";
    this.statusCode = statusCode;
    this.details = details;
  }
}

// Route inconnue
function notFoundHandler(req, res) {
  res.status(404).json({ success: false, error: "Route introuvable" });
}

// Gestionnaire central : Express le reconnaît à ses 4 paramètres
function errorHandler(err, req, res, next) {
  // Si la réponse est déjà partie, on laisse Express terminer
  if (res.headersSent) {
    return next(err);
  }

  // JSON malformé envoyé par le client
  if (err.type === "entity.parse.failed") {
    return res.status(400).json({ success: false, error: "JSON invalide" });
  }

  // Corps de requête trop volumineux
  if (err.type === "entity.too.large") {
    return res
      .status(413)
      .json({ success: false, error: "Corps de requête trop volumineux" });
  }

  // Erreurs prévues (validation, etc.)
  if (err instanceof AppError) {
    const body = { success: false, error: err.message };
    if (err.details) body.details = err.details;
    return res.status(err.statusCode).json(body);
  }

  // Erreur inattendue : détail dans les logs, message générique pour le client
  console.error(`${new Date().toISOString()} Erreur non gérée :`, err);
  res.status(500).json({ success: false, error: "Erreur interne du serveur" });
}

module.exports = { AppError, notFoundHandler, errorHandler };