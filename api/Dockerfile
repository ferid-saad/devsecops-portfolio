FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=4000

RUN apk upgrade --no-cache

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && \
    rm -rf /usr/local/lib/node_modules/npm && \
    rm -f /usr/local/bin/npm /usr/local/bin/npx

COPY . .

USER node
EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:4000/api/health || exit 1

CMD ["node", "server.js"]