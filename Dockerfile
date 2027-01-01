
# ==========================================
# Multi-stage Dockerfile pour Next.js 15
# Portfolio DevSecOps - Ferid Saad
# Sécurité : non-root user, image Alpine légère
# Optimisation : multi-stage build
# ==========================================

# ==========================================
# Étape 1 : Installation des dépendances
# ==========================================
FROM node:24-alpine AS deps

WORKDIR /app

# Mise à jour des paquets Alpine
RUN apk upgrade --no-cache && \
    apk add --no-cache libc6-compat

# Installation des dépendances Node.js
COPY package.json package-lock.json* ./
RUN npm ci


# ==========================================
# Étape 2 : Build de l'application Next.js
# ==========================================
FROM node:24-alpine AS builder

WORKDIR /app

# Mise à jour des paquets Alpine
RUN apk upgrade --no-cache

# Récupération des dépendances
COPY --from=deps /app/node_modules ./node_modules

# Copie du code source
COPY . .

# Configuration du build
ENV NEXT_TELEMETRY_DISABLED=1
ENV NODE_ENV=production

# Compilation Next.js
RUN npm run build


# ==========================================
# Étape 3 : Image de production finale
# ==========================================
FROM node:24-alpine AS runner

WORKDIR /app

# Mise à jour Alpine et suppression de npm/npx
# npm n'est pas nécessaire à l'exécution de Next.js
RUN apk upgrade --no-cache && \
    rm -rf /usr/local/lib/node_modules/npm && \
    rm -f /usr/local/bin/npm /usr/local/bin/npx

# Variables d'environnement
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=8080
ENV HOSTNAME="0.0.0.0"

# Création du groupe et utilisateur non-root
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

# Copie des fichiers publics
COPY --from=builder /app/public ./public

# Copie des artefacts standalone
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Exécution avec un utilisateur non privilégié
USER nextjs

# Port de l'application
EXPOSE 8080

# Vérification de disponibilité
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/projects > /dev/null || exit 1

# Démarrage de Next.js
CMD ["node", "server.js"]
