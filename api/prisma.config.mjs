import { defineConfig } from "prisma/config";

// Étape 55 : configuration de Prisma Migrate (l'URL vient de l'environnement)
export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: { path: "prisma/migrations" },
  datasource: { url: process.env.DATABASE_URL },
});
