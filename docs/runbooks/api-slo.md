# Runbook : disponibilité de l'API

Concerne les alertes `ApiSloNonRespecte` et `ApiIndisponible`.

**SLO :** au moins 99 % des requêtes de l'API ne se terminent pas par une erreur 5xx.

Remplacer `<ns>` par le namespace indiqué dans l'alerte, par exemple `gitops-production`.

## 1. Mesurer l'impact

```bash
kubectl get pods -n <ns>
kubectl get applications -n argocd
```

## 2. Trouver la cause

```bash
kubectl logs -n <ns> deploy/api --tail=50
kubectl describe pod -n <ns> -l app=api
kubectl logs -n <ns> deploy/postgres --tail=30
```

| Observation | Cause probable | Action |
|---|---|---|
| `ImagePullBackOff` | Tag d'image incorrect | Revenir au tag précédent dans le dépôt GitOps |
| `CrashLoopBackOff` après une livraison | Nouvelle version défectueuse | Revenir à la version précédente |
| `Init:Error` | Migration Prisma ou base injoignable | Vérifier PostgreSQL |
| `OOMKilled` | Mémoire insuffisante | Augmenter `limits.memory` |

## 3. Rétablir le service

Argo CD annule toute modification faite directement dans le cluster : le retour en arrière se fait dans Git.

```bash
git revert --no-edit HEAD
git push
```

## 4. Vérifier

L'application est `Synced` et `Healthy` dans Argo CD, et l'alerte disparaît de Prometheus.

## 5. Après l'incident

Rédiger un post-mortem : chronologie, cause, impact, actions pour éviter que le problème revienne.
