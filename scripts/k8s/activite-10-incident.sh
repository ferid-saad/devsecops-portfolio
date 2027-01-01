#!/usr/bin/env bash
# Activité 10, étapes 303 et 305 à 310 : pannes volontaires sur STAGING
# Prérequis : activite-8-monitoring.sh, puis economie.sh pause
source "$(dirname "$0")/commun.sh"
NS=gitops-staging

if [[ "$(kubectl get statefulset argocd-application-controller -n argocd -o jsonpath='{.spec.replicas}')" != 0 ]]; then
  echo "Argo CD est actif et réparerait la panne aussitôt. Lancer d'abord : economie.sh pause"
  exit 1
fi

# Remet STAGING en état, même si le script s'arrête au milieu
nettoyer() {
  kubectl patch deploy api -n "$NS" --type json \
    -p '[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]' > /dev/null 2>&1 || true
  kubectl scale deploy api -n "$NS" --replicas=2 > /dev/null 2>&1 || true
  kubectl delete -f k8s/incident/trafic.yaml --ignore-not-found > /dev/null 2>&1 || true
}
trap nettoyer EXIT

alerte_active() {
  [[ "$(valeur "count(ALERTS{alertname=\"$1\",alertstate=\"firing\",namespace=\"$NS\"})")" == 1 ]]
}
alerte_terminee() {
  [[ "$(valeur "count(ALERTS{alertname=\"$1\",namespace=\"$NS\"}) or vector(0)")" == 0 ]]
}
disponibilite() {
  valeur "100 * portfolio:api_disponibilite:ratio5m{namespace=\"$NS\"}"
}
slo_mesure() {
  [[ "$(valeur "sum(rate(http_request_duration_seconds_count{namespace=\"$NS\",route=\"/api/skills\"}[1m])) > bool 1")" == 1 ]]
}
appeler_api() {
  kubectl exec -n "$NS" deploy/trafic -- wget -qO- -T 5 http://api:4000/api/skills 2>&1 | cut -c1-120
}
api_ok() {
  kubectl exec -n "$NS" deploy/trafic -- wget -qO- -T 5 http://api:4000/api/skills
}
erreurs() {
  grep -m 3 'Error' < <(kubectl logs -n "$NS" -l app=api -c api --tail=200)
}
noter() {
  CHRONOLOGIE+="$(date +%H:%M:%S)  $1"$'\n'
  printf '%s  %s\n' "$(date +%H:%M:%S)" "$1"
}
CHRONOLOGIE=""

titre "Situation normale"
kubectl apply -f k8s/incident/trafic.yaml
kubectl rollout status deploy/trafic -n "$NS" --timeout=5m
attendre slo_mesure
montrer appeler_api
montrer disponibilite

titre "Étape 307 : panne applicative volontaire"
debut=$SECONDS
noter "Livraison de la version défectueuse"
kubectl patch deploy api -n "$NS" --type json --patch-file k8s/rollouts/version-defectueuse.json
kubectl rollout status deploy/api -n "$NS" --timeout=10m
montrer kubectl get pods -n "$NS" -l app=api
montrer appeler_api || true

titre "Étape 308 : détection par l'alerte ApiSloNonRespecte"
echo "Attente de l'alerte, environ 3 minutes..."
attendre alerte_active ApiSloNonRespecte
detection=$((SECONDS - debut))
noter "Alerte ApiSloNonRespecte active"
montrer disponibilite
montrer prometheus "ALERTS{namespace=\"$NS\"}"

titre "Étape 309 : recherche de la cause avec le runbook"
montrer erreurs
montrer kubectl rollout history deploy/api -n "$NS"

titre "Étape 310 : retour arrière"
montrer kubectl rollout undo deploy/api -n "$NS"
kubectl rollout status deploy/api -n "$NS" --timeout=10m
attendre api_ok
retablissement=$((SECONDS - debut))
noter "Service rétabli"
montrer appeler_api
echo "Attente de la fin de l'alerte, environ 5 minutes..."
attendre alerte_terminee ApiSloNonRespecte || attendre alerte_terminee ApiSloNonRespecte
noter "Alerte terminée"

titre "Chronologie de l'incident"
bilan() {
  printf '%s' "$CHRONOLOGIE"
  echo "Détection en $detection s, service rétabli en $retablissement s"
}
montrer bilan

titre "Étapes 303, 305 et 306 : indisponibilité totale de l'API"
kubectl scale deploy api -n "$NS" --replicas=0
echo "Attente de l'alerte, environ 2 minutes..."
attendre alerte_active ApiIndisponible
montrer prometheus "ALERTS{alertname=\"ApiIndisponible\",namespace=\"$NS\"}"
kubectl scale deploy api -n "$NS" --replicas=2
kubectl rollout status deploy/api -n "$NS" --timeout=10m
attendre alerte_terminee ApiIndisponible
montrer kubectl get pods -n "$NS" -l app=api
montrer appeler_api
