#!/usr/bin/env bash
# Activité 8, étapes 219 à 225 et 234 à 242 : supervision et test de charge
source "$(dirname "$0")/commun.sh"

CHART_VERSION=97.3.1
K6_IMAGE=grafana/k6:2.4.0
NS=monitoring

titre "Étapes 219 et 220 : Prometheus et Grafana"
kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
if ! kubectl get secret grafana-admin -n "$NS" > /dev/null 2>&1; then
  kubectl create secret generic grafana-admin -n "$NS" \
    --from-literal=admin-user=admin --from-literal=admin-password="$(openssl rand -hex 12)"
fi
helm upgrade --install monitoring oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  --version "$CHART_VERSION" -n "$NS" -f k8s/monitoring/values.yaml --wait --timeout 20m > /dev/null
kubectl apply -f k8s/monitoring/servicemonitor.yaml -f k8s/monitoring/regles.yaml -f k8s/monitoring/dashboard.yaml
montrer kubectl get pods -n "$NS"

# Interroge l'API de Prometheus depuis son Pod
requete() {
  local pod
  pod="$(kubectl get pod -n "$NS" -l app.kubernetes.io/name=prometheus -o jsonpath='{.items[0].metadata.name}')"
  kubectl exec -n "$NS" "$pod" -c prometheus -- \
    promtool query instant http://localhost:9090 "$1"
}

titre "Étapes 222 et 223 : métriques de l'API lues par Prometheus"
metriques_presentes() {
  [[ "$(requete 'sum(up{job="api"})')" == *"=>"* ]]
}
attendre metriques_presentes
montrer requete 'up{job="api"}'

titre "Étapes 240 à 242 : test de charge k6 sur STAGING"
charge() {
  docker run --rm -i --network k3d-portfolio \
    -e BASE_URL=http://k3d-portfolio-serverlb -e API_HOST=gitops-staging.portfolio.local \
    "$K6_IMAGE" run --quiet - < tests/k6/api.js
}
montrer charge

titre "Étape 224 : métriques HTTP après le test"
montrer requete 'sum by (namespace) (rate(http_request_duration_seconds_count[2m]))'
montrer requete 'histogram_quantile(0.95, sum by (namespace, le) (rate(http_request_duration_seconds_bucket[2m])))'

titre "Étape 225 : suppression d'un Pod API"
montrer kubectl get pods -n gitops-staging -l app=api
montrer kubectl delete pod -n gitops-staging "$(kubectl get pods -n gitops-staging -l app=api -o jsonpath='{.items[0].metadata.name}')"
kubectl rollout status deploy/api -n gitops-staging --timeout=5m
montrer kubectl get pods -n gitops-staging -l app=api

titre "Étapes 234 à 236 : SLO et alertes"
montrer requete 'portfolio:api_disponibilite:ratio5m'
montrer kubectl get prometheusrule portfolio-slo -n "$NS"
