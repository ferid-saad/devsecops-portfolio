# ${{ values.nom }}

${{ values.description }}

```bash
node --test           # tests
node server.js        # http://localhost:4000/health et /metrics
```

Chaque push sur `main` lance les tests, le scan Trivy, puis publie l'image sur GHCR. Dans `k8s/`, remplacer
`VERSION` par le tag publié avant le déploiement.
