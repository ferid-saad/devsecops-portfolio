#!/usr/bin/env bash
# Activité 8, étapes 190 à 199 : Helm puis Kustomize
source "$(dirname "$0")/commun.sh"

CHART=charts/portfolio

# --- Helm, dans son propre namespace ---
NS=portfolio-helm
helm uninstall portfolio -n "$NS" --ignore-not-found --wait
kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
creer_secret

titre "Étapes 190 et 191 : Helm et vérification du chart"
montrer helm version --short
montrer helm lint "$CHART"

titre "Étape 193 : helm install"
montrer helm install portfolio "$CHART" -n "$NS" --wait --timeout 15m
attendre curl -fsS --resolve helm.portfolio.local:80:127.0.0.1 http://helm.portfolio.local/api/health
montrer curl -sS --resolve helm.portfolio.local:80:127.0.0.1 http://helm.portfolio.local/api/health
montrer kubectl get pods -n "$NS"

titre "Étape 194 : helm upgrade (3 frontend, 2 API)"
montrer helm upgrade portfolio "$CHART" -n "$NS" -f "$CHART/values-scale.yaml" --wait --timeout 15m
montrer kubectl get pods -n "$NS"

titre "Étape 195 : helm rollback"
montrer helm rollback portfolio 1 -n "$NS" --wait --timeout 15m
montrer helm history portfolio -n "$NS"
montrer kubectl get deploy -n "$NS"

# --- Kustomize ---
titre "Étapes 196 à 198 : différences entre les environnements"
apercu() {
  kubectl kustomize "kustomize/overlays/$1" | grep -E '^  replicas:|API_URL|host:|^  namespace:' | sort | uniq -c
}
for env in dev staging prod; do
  montrer apercu "$env"
done

titre "Étape 199 : déploiement de DEV avec Kustomize"
NS=portfolio-dev
kubectl apply -f kustomize/overlays/dev/namespace.yaml
creer_secret
montrer kubectl apply -k kustomize/overlays/dev
for app in postgres api frontend; do
  kubectl rollout status "deploy/$app" -n "$NS" --timeout=15m
done
attendre curl -fsS --resolve dev.portfolio.local:80:127.0.0.1 http://dev.portfolio.local/api/health
montrer curl -sS --resolve dev.portfolio.local:80:127.0.0.1 http://dev.portfolio.local/api/health
montrer kubectl get deploy,pods,ingress -n "$NS"
