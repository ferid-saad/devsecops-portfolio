#!/usr/bin/env bash
# Fonctions communes aux scripts de démonstration Kubernetes
set -Eeuo pipefail

NS=portfolio
RESUME="${GITHUB_STEP_SUMMARY:-/dev/null}"

# Réessaie les commandes kubectl coupées par un problème de réseau ou un cluster surchargé
kubectl() {
  local entree="" erreurs code
  if [[ " $* " == *" -f - "* ]]; then entree="$(cat)"; fi
  erreurs="$(mktemp)"
  for _ in 1 2 3 4 5; do
    code=0
    command kubectl "$@" <<< "$entree" 2> "$erreurs" || code=$?
    if [[ "$code" == 0 ]] || ! grep -qE 'Unable to connect to the server|TLS handshake timeout|error dialing backend' "$erreurs"; then break; fi
    echo "Connexion interrompue, nouvel essai dans 10 secondes" >&2
    sleep 10
  done
  cat "$erreurs" >&2
  rm -f "$erreurs"
  return "$code"
}

titre() {
  printf '\n===== %s =====\n' "$1"
  printf '\n## %s\n' "$1" >> "$RESUME"
}

# Affiche une commande et son résultat, dans les logs et dans le résumé du workflow
montrer() {
  local sortie code=0
  sortie="$("$@" 2>&1)" || code=$?
  printf '$ %s\n%s\n' "$*" "$sortie"
  printf '```text\n$ %s\n%s\n```\n' "$*" "$sortie" >> "$RESUME"
  return "$code"
}

# Réussit seulement si la commande est refusée
refuser() {
  if montrer "$@"; then
    echo "ERREUR : cette commande aurait dû être refusée"
    return 1
  fi
  echo "Refus attendu : OK"
}

# Relance une commande jusqu'à ce qu'elle réussisse (5 minutes au plus)
attendre() {
  for _ in $(seq 1 60); do
    if "$@" > /dev/null 2>&1; then return 0; fi
    sleep 5
  done
  echo "Délai dépassé : $*"
  return 1
}

diagnostic() {
  echo "===== DIAGNOSTIC ====="
  kubectl get pods -A -o wide || true
  kubectl get events -n "$NS" --sort-by=.lastTimestamp | tail -25 || true
  for app in postgres api frontend; do
    echo "--- logs $app"
    kubectl logs -n "$NS" -l "app=$app" --all-containers --tail=30 || true
  done
}
trap diagnostic ERR

creer_secret() {
  local mdp
  # Sur un cluster permanent, on garde le Secret existant
  if kubectl get secret portfolio-db -n "$NS" > /dev/null 2>&1; then return 0; fi
  mdp="$(openssl rand -hex 16)"
  kubectl create secret generic portfolio-db -n "$NS" \
    --from-literal=POSTGRES_DB=portfolio \
    --from-literal=POSTGRES_USER=portfolio \
    --from-literal=POSTGRES_PASSWORD="$mdp" \
    --from-literal=DATABASE_URL="postgresql://portfolio:$mdp@postgres:5432/portfolio"
}

deployer() {
  kubectl apply -f k8s/00-namespace.yaml
  creer_secret
  kubectl apply -f k8s/
  for app in postgres api frontend; do
    kubectl rollout status "deploy/$app" -n "$NS" --timeout=15m
  done
}

lire_messages() {
  # shellcheck disable=SC2016
  kubectl exec -n "$NS" deploy/postgres -- sh -c \
    'psql -h 127.0.0.1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT id, name, subject FROM contacts;"'
}

# Interroge Prometheus depuis son Pod
prometheus() {
  kubectl exec -n monitoring prometheus-monitoring-kube-prometheus-prometheus-0 -c prometheus -- \
    promtool query instant http://localhost:9090 "$1"
}
# Garde seulement la valeur du premier résultat
valeur() {
  prometheus "$1" | sed -n 's/.*=> \([^ ]*\) @.*/\1/p' | sed -n 1p
}
