const { createApp } = require("./app");
const { pool, checkDatabase } = require("./db");

const PORT = process.env.PORT || 4000;

// Démarrage du serveur
async function startServer() {
  try {
    await checkDatabase();

    createApp({ pool }).listen(PORT, "0.0.0.0", () => {
      console.log(`API démarrée sur le port ${PORT}`);
    });
  } catch (error) {
    console.error("Impossible de démarrer l'API :", error.message);
    process.exit(1);
  }
}

startServer();
