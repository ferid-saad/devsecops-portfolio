# Suivi du plan DevSecOps Portfolio (étapes 1 à 311)

État au 29/12/2026, d'après le contenu du dépôt.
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
| 55 et 56 | Prisma, `.env.example` | À valider | `etape-55-migration.png` |
| 57 à 59 | Tests frontend, API et sécurité | À valider | `etape-57-tests-frontend.png`, `etape-59-tests-securite.png` |
| 60 | Test d'intégration | À valider | `etape-60-integration.png` |
| 61 à 63 | Jenkins : tests, images, tag Git SHA | À valider | `etape-61-stages.png`, `etape-63-images-sha.png` |
| 64, 65, 66, 68 | Gitleaks, Semgrep, npm audit, Trivy | À valider | (pipeline complet, étape 69) |
| 67 | Dependency-Check | Théorie (stage écrit, désactivé) | |
| 69 | Pipeline réussi et pipeline échoué | À valider | `etape-69-succes.png`, `etape-69-echec.png` |

## Activité 5 (parties 17 à 21)

| Étapes | Sujet | État |
|---|---|---|
| 70, 72, 73 | GitHub Actions : tests, images, Trivy | Fait (tests du frontend ajoutés, à valider) |
| 71 | Secrets, SAST et dépendances dans GitHub Actions | À faire (audit npm manuel et inventaire faits) |
| 74 et 75 | CodeQL, Dependabot | À faire |
| 76 | Permissions du GITHUB_TOKEN | Fait (`contents: read`) |
| 77 et 78 | Actions épinglées par SHA, comparaison avec Jenkins | À faire |
| 79 à 84 | Git workflow, protection de `main`, semantic-release | À faire |
| 85 et 87 | Mesures avant/après optimisation | À faire |
| 86 | Images multi-stage | Fait pour le frontend, à valider pour l'API |
| 88 et 89 | Buildx, multi-architecture | À faire |
| 90 à 92 | Harbor, publication, robot account | Fait |
| 93 à 95 | Scan Harbor, rétention, comparaison GHCR | À faire |
| 96 et 97 | SBOM en artefact | Fait avec Trivy (le plan demande Syft) |
| 98 à 105 | SBOM de release, Cosign, provenance, SLSA | À faire (Cosign n'a servi qu'à vérifier l'installateur Harbor) |

## Activités 6 à 10

| Activité | Étapes | Sujet | État |
|---|---|---|---|
| 6 | 106 à 143 | Floci, Terraform, K3s | À faire |
| 7 | 144 à 189 | Kubernetes : Ansible, HTTPS, RBAC, réseau, Kyverno, Vault, Falco | À faire |
| 8 | 190 à 242 | Helm, Kustomize, Argo CD, monitoring, traces, logs, ZAP, k6 | À faire |
| 9 | 243 à 268 | Argo Rollouts, CloudNativePG, Velero, Keycloak, Istio, runners | À faire |
| 10 | 269 à 311 | GitLab CI, Flux, Crossplane, kro, Backstage, DORA, FinOps, Chaos Mesh | À faire |

Les branches `activite-6` à `activite-10` pointent pour l'instant sur le même commit que `activite-4`.
