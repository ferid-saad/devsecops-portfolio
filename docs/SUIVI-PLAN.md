# Suivi du plan DevSecOps Portfolio (étapes 1 à 311)

État au 01/01/2027, d'après le contenu du dépôt.
**Fait** : présent dans le dépôt. **À valider** : code prêt, à exécuter sur ta machine et à capturer. **Théorie** : expliqué dans le README, non réalisé. **À faire** : rien dans le dépôt.

## Activités 1 à 3

| Étapes | Sujet | État |
|---|---|---|
| 1 à 14 | SSH, Docker, Jenkins, mini CV, Nginx, Compose | Fait, mais les explications et captures (`images/`) sont à ajouter au README |
| 15 à 17 | Vagrant | À faire : virtualisation imbriquée bloquée dans la VM |
| 18 à 42 | Next.js, Jenkins, Ansible, API, Docker Compose | Fait |

## Activité 4 (parties 11 à 16)

| Étapes | Sujet | État | Capture à prendre |
|---|---|---|---|
| 43 | Déploiement Ansible | Fait | |
| 44 et 45 | Vagrant + Ansible, destruction et recréation | Théorie | |
| 46 à 54 | API sécurisée, PostgreSQL | Fait | |
| 55 et 56 | Prisma, `.env.example` | Fait (validé dans GitHub Actions) | `etape-55-migration.png` |
| 57 à 59 | Tests frontend, API et sécurité | Fait | `etape-57-tests-frontend.png`, `etape-59-tests-securite.png` |
| 60 | Test d'intégration | Fait (validé dans GitHub Actions) | `etape-60-integration.png` |
| 61 à 63 | Jenkins : tests, images, tag Git SHA | À valider | `etape-61-stages.png`, `etape-63-images-sha.png` |
| 64, 65, 66, 68 | Gitleaks, Semgrep, npm audit, Trivy | À valider | (pipeline complet, étape 69) |
| 67 | Dependency-Check | Théorie (stage écrit, désactivé) | |
| 69 | Pipeline réussi et pipeline échoué | À valider | `etape-69-succes.png`, `etape-69-echec.png` |

## Activité 5 (parties 17 à 21)

| Étapes | Sujet | État |
|---|---|---|
| 70 à 74 | GitHub Actions, scans, Trivy, CodeQL | Fait |
| 75 | Dependabot | À faire |
| 76 à 79, 82 | Permissions, SHA, comparaison, stratégie Git, commits | Fait |
| 80 | Protection de `main` | Fait |
| 81 | Pull Request bloquée | À faire |
| 83 et 84 | Versions, semantic-release | Théorie |
| 86 | Images multi-stage | Fait |
| 85, 87 à 89 | Mesures, Buildx, multi-architecture | Théorie |
| 90 à 92 | Harbor, publication, robot account | Fait |
| 93 à 95 | Scan Harbor, rétention, comparaison GHCR | Théorie |
| 96 et 97 | SBOM en artefact | Fait avec Trivy (le plan demande Syft) |
| 99 et 100 | Signature et vérification Cosign | Fait |
| 98, 101 à 105 | SBOM de release, provenance, SLSA | Théorie |

## Activités 6 à 10

| Activité | Étapes | Sujet | État |
|---|---|---|---|
| 6 | 106 à 109, 117 à 123 | Floci, S3, premier projet Terraform | Fait |
| 6 | 124 à 129, 131, 132 | Terraform avancé : modules, environnements, state distant, verrou, Trivy IaC, OpenTofu, Terragrunt | Fait |
| 6 | 130 | Pipeline échoué sur une mauvaise configuration | À valider |
| 6 | 110 à 116, 133 à 135 | Autres services, Pulumi, Terraform + Ansible | Théorie |
| 6 | 136 à 143 | Déploiement sur K3s (VM, puis k3d) | Fait |
| 7 | 147 à 169, 171 à 176 | Configuration, HTTPS, sondes, HPA, RBAC, réseau, Kyverno | Fait |
| 7 | 144 à 146, 170, 177 à 189 | Ansible, Cilium, Gatekeeper, Vault, Falco | Théorie |
| 8 | 190 à 202 | Helm, Kustomize, images du registre | Fait |
| 8 | 203 et 204 | Vérification des signatures par Kyverno | Théorie |
| 8 | 205 à 215 | Argo CD, trois environnements, promotion | Fait |
| 8 | 216, 217 | Pipeline jusqu'au dépôt GitOps | Partiel : promotion par script, dans GitHub Actions et non Jenkins |
| 8 | 218 à 225, 234 à 237, 240 à 242 | Migrations, supervision, SLO, k6 | Fait |
| 8 | 226 à 233, 238, 239 | Traces, logs, OWASP ZAP | Théorie |
| 9 | 243 à 247 | Argo Rollouts : Blue/Green, Canary, retour arrière automatique | Fait |
| 9 | 266 | OIDC | Partiel : signature Cosign, sans fournisseur cloud |
| 9 | 248 à 265, 267, 268 | OpenFeature, CloudNativePG, Velero, Keycloak, Istio, runners | Théorie |
| 10 | 293 à 295, 297, 299, 303, 305, 307 à 311 | Couches, DORA, FinOps, pannes, incident et post-mortem | Fait |
| 10 | 300, 301 | Optimisation des ressources | À valider |
| 10 | 306 | Détection des pannes | Partiel : sans Loki ni Tempo |
| 10 | 288, 289 | Backstage et catalogue | À faire |
| 10 | 290 à 292, 296 | Software Template, Golden Path, IDP, tableau de bord DORA | À faire |
| 10 | 269 à 287, 298, 302, 304 | GitLab CI, Flux, multi-cluster, Crossplane, kro, OpenCost, Chaos Mesh | Théorie |
