#!/usr/bin/env bash
# Activité 9, étapes 243 à 247 : livraison progressive avec Argo Rollouts
# Prérequis : scripts/k8s/activite-8-monitoring.sh (Prometheus)
source "$(dirname "$0")/commun.sh"

ROLLOUTS=v1.11.0
API=ghcr.io/ferid-saad/devsecops-api
NOUVELLE=83e2b17
NS=portfolio-rollouts

changer_image() {
  kubectl patch rollout "$1" -n "$NS" --type json \
    -p "[{\"op\":\"replace\",\"path\":\"/spec/template/spec/containers/0/image\",\"value\":\"$API:$2\"}]"
}
champ() {
  kubectl get rollout "$1" -n "$NS" -o jsonpath="{.status.$2}"
}
# Affiche l'avancement jusqu'à la fin de la livraison, réussie ou annulée
suivre() {
  local phase etape derniere="" ligne
  for _ in $(seq 1 120); do
    phase="$(champ "$1" phase)"
    etape="$(champ "$1" currentStepIndex)"
    ligne="étape ${etape:--}/6 | nouvelle version : $(champ "$1" updatedReplicas)/10 Pods | $phase"
    if [[ "$ligne" != "$derniere" ]]; then
      printf '%s  %s\n' "$(date +%H:%M:%S)" "$ligne"
      derniere="$ligne"
    fi
    if [[ "$phase" == "$2" ]]; then return 0; fi
    sleep 3
  done
  return 1
}
phase_est() { [[ "$(champ "$1" phase)" == "$2" ]]; }
image_stable() {
  kubectl get pods -n "$NS" -l "app=$1" -o jsonpath='{range .items[*]}{.spec.containers[0].image}{"\n"}{end}' | sort | uniq -c
}

titre "Étape 243 : installation d'Argo Rollouts"
kubectl create namespace argo-rollouts --dry-run=client -o yaml | kubectl apply -f -
# Une seule installation suffit : on évite de retélécharger le manifeste
if ! kubectl get deploy argo-rollouts -n argo-rollouts > /dev/null 2>&1; then
  kubectl apply -n argo-rollouts --server-side --force-conflicts \
    -f "https://github.com/argoproj/argo-rollouts/releases/download/$ROLLOUTS/install.yaml" > /dev/null
fi
kubectl rollout status deploy/argo-rollouts -n argo-rollouts --timeout=10m
montrer kubectl get pods -n argo-rollouts

# On repart d'un espace propre à chaque exécution
kubectl delete namespace "$NS" --ignore-not-found --wait
kubectl apply -f k8s/rollouts/namespace.yaml
creer_secret
tr -d '\r' < k8s/10-postgres.yaml | sed "s/^  namespace: portfolio$/  namespace: $NS/" | kubectl apply -f -
kubectl rollout status deploy/postgres -n "$NS" --timeout=10m
kubectl apply -f k8s/rollouts/migration.yaml
kubectl wait --for=condition=Complete job/migration -n "$NS" --timeout=10m

titre "Étape 244 : Blue/Green"
# Seule la nouvelle version possède /metrics : l'ancienne répond 404
version_servie() {
  local reponse=""
  for _ in 1 2 3; do
    reponse="$(kubectl exec -n "$NS" deploy/trafic -- wget -qO- -T 5 "http://$1:4000/metrics" 2>&1)" || true
    case "$reponse" in
      *http_request_duration_seconds*) echo "$1 : nouvelle version"; return 0 ;;
      *404*) echo "$1 : ancienne version"; return 0 ;;
    esac
    sleep 3
  done
  echo "$1 : réponse inattendue : $reponse"
  return 1
}
# Équivalent de « kubectl argo rollouts promote »
promouvoir() {
  kubectl patch rollout "$1" -n "$NS" --subresource=status --type merge -p '{"status":{"pauseConditions":null}}'
}
kubectl apply -f k8s/rollouts/analyse.yaml -f k8s/rollouts/bluegreen.yaml
kubectl rollout status deploy/trafic -n "$NS" --timeout=5m
attendre phase_est api-bluegreen Healthy
changer_image api-bluegreen "$NOUVELLE"
attendre phase_est api-bluegreen Paused
echo "Avant la bascule, les deux versions tournent côte à côte :"
montrer version_servie api-active
montrer version_servie api-preview
montrer promouvoir api-bluegreen
attendre phase_est api-bluegreen Healthy
sleep 5
echo "Après la bascule :"
montrer version_servie api-active

titre "Étapes 245 et 246 : Canary 10 % -> 25 % -> 50 % -> 100 %"
kubectl apply -f k8s/rollouts/canary.yaml
attendre phase_est api-canary Healthy
changer_image api-canary "$NOUVELLE"
attendre phase_est api-canary Paused
echo "Livraison en cours, environ 3 minutes..."
montrer suivre api-canary Healthy
montrer image_stable api-canary
montrer kubectl get analysisrun -n "$NS"

titre "Étape 247 : retour arrière automatique sur erreurs"
# Version défectueuse simulée : /api/skills répond 500, mais /api/health reste correct
kubectl patch rollout api-canary -n "$NS" --type json --patch-file k8s/rollouts/version-defectueuse.json
attendre phase_est api-canary Paused
echo "Livraison de la version défectueuse, environ 2 minutes..."
montrer suivre api-canary Degraded
montrer champ api-canary message
montrer kubectl get analysisrun -n "$NS"
trafic_stable() {
  [[ "$(kubectl get pods -n "$NS" -l app=api-canary --field-selector=status.phase=Running -o jsonpath='{range .items[*]}{.spec.containers[0].command[0]}{end}')" == "" ]]
}
attendre trafic_stable
echo "Seule la version stable reçoit encore du trafic :"
montrer image_stable api-canary
