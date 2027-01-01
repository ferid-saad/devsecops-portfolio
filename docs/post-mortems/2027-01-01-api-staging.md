# Post-mortem : API en erreur sur STAGING (01/01/2027)

Panne volontaire, réalisée avec `scripts/k8s/activite-10-incident.sh`.

## Incident

Après une livraison, `/api/skills` répond 500. La page `/api/health` répond toujours 200 : Kubernetes considère
donc les Pods comme sains et termine la livraison.

## Chronologie

| Heure | Événement |
|---|---|
| 22:54:20 | Livraison de la version défectueuse |
| 22:57:36 | Alerte `ApiSloNonRespecte` active |
| 22:57:37 | Cause trouvée dans les logs |
| 22:58:04 | Service rétabli par retour arrière |
| 23:03:36 | Fin de l'alerte |

## Impact

- Environnement STAGING uniquement : DEV et PRODUCTION n'étaient pas concernés.
- Disponibilité mesurée à 24,7 % sur 5 minutes, pour un objectif de 99 %.
- Service rétabli en 224 secondes, dont 196 avant l'alerte.

## Cause

La nouvelle version lève une exception sur `/api/skills`. Les logs l'indiquent :
`Erreur non gérée : Error: panne simulée`.

Les sondes ne l'ont pas détectée, car elles vérifient seulement `/api/health`.

## Détection

L'alerte `ApiSloNonRespecte` s'est déclenchée comme prévu. Sa règle attend 2 minutes sous l'objectif, pour éviter
les fausses alertes. Ce délai explique l'essentiel du temps de détection.

## Résolution

`kubectl rollout undo` a remis la version précédente en 28 secondes. Argo CD était en pause pendant le test. En
temps normal, il annulerait cette commande : le retour arrière se fait avec `git revert` dans le dépôt GitOps.

## Actions préventives

| Action | État |
|---|---|
| Livrer en Canary avec analyse automatique des erreurs | Démontré à l'activité 9 |
| Tester `/api/skills` dans le pipeline, pas seulement `/api/health` | Fait (`api/test`) |
| Ajouter une alerte plus rapide quand plus de 50 % des requêtes échouent | À faire |
| Envoyer les alertes par e-mail ou messagerie avec Alertmanager | À faire |
