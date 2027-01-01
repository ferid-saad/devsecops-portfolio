#!/usr/bin/env bash
# Activité 7, étapes 147 à 176 : configuration, HTTPS, disponibilité et sécurité
source "$(dirname "$0")/commun.sh"

CERT_MANAGER=v1.22.0
KYVERNO=v1.19.2
# --ssl-no-revoke : notre autorité locale ne publie pas de liste de révocation (Windows)
CIBLE=(--ssl-no-revoke --resolve portfolio.local:80:127.0.0.1 --resolve portfolio.local:443:127.0.0.1)

deployer

titre "Étapes 147 à 149 : ConfigMaps et Secret"
montrer kubectl get configmap,secret -n "$NS"

titre "Étapes 151 et 152 : Ingress portfolio.local"
attendre curl -fsS "${CIBLE[@]}" http://portfolio.local/projects
attendre curl -fsS "${CIBLE[@]}" http://portfolio.local/api/health
montrer kubectl get ingress -n "$NS"
montrer curl -sS -o /dev/null -w 'frontend : HTTP %{http_code}\n' "${CIBLE[@]}" http://portfolio.local/projects
montrer curl -sS "${CIBLE[@]}" http://portfolio.local/api/health

titre "Étape 150 : PostgreSQL garde ses données dans le PVC"
montrer curl -fsS "${CIBLE[@]}" -X POST http://portfolio.local/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":"Ferid Saad","email":"ferid@example.com","subject":"Persistance","message":"Ce message doit survivre au Pod"}'
montrer kubectl delete pod -n "$NS" -l app=postgres
kubectl rollout status deploy/postgres -n "$NS" --timeout=5m
montrer lire_messages
montrer kubectl get pvc -n "$NS"

titre "Étapes 153 à 155 : HTTPS avec cert-manager"
kubectl apply -f "https://github.com/cert-manager/cert-manager/releases/download/$CERT_MANAGER/cert-manager.yaml" > /dev/null
kubectl wait --for=condition=Available deploy --all -n cert-manager --timeout=5m
attendre kubectl apply -f k8s/tls/certificat.yaml
kubectl wait --for=condition=Ready certificate/portfolio-tls -n "$NS" --timeout=3m
kubectl apply -f k8s/tls/ingress-https.yaml
kubectl get secret portfolio-tls -n "$NS" -o jsonpath='{.data.ca\.crt}' | base64 -d > /tmp/ca.crt
attendre curl -fsS --cacert /tmp/ca.crt "${CIBLE[@]}" https://portfolio.local/projects
montrer kubectl get certificate -n "$NS"
montrer curl -sS -o /dev/null -w 'HTTPS %{http_code}, certificat vérifié (0 = valide) : %{ssl_verify_result}\n' \
  --cacert /tmp/ca.crt "${CIBLE[@]}" https://portfolio.local/projects

titre "Étapes 156 à 159 : sondes et ressources de l'API"
montrer kubectl get deploy api -n "$NS" -o jsonpath='{range .spec.template.spec.containers[*]}readiness : {.readinessProbe.httpGet.path}{"\n"}liveness : {.livenessProbe.httpGet.path}{"\n"}ressources : {.resources}{"\n"}{end}'

titre "Étape 160 : HorizontalPodAutoscaler"
mesure_hpa() {
  [[ "$(kubectl get hpa api -n "$NS" -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}')" =~ [0-9] ]]
}
attendre mesure_hpa
montrer kubectl get hpa -n "$NS"

titre "Étapes 161 à 164 : RBAC"
COMPTE="system:serviceaccount:$NS:portfolio-app"
montrer kubectl auth can-i get configmaps/api-config -n "$NS" --as "$COMPTE"
refuser kubectl auth can-i get secrets -n "$NS" --as "$COMPTE"
refuser kubectl auth can-i delete pods -n "$NS" --as "$COMPTE"

titre "Étapes 165 et 166 : Pod Security Standards"
montrer kubectl get namespace "$NS" --show-labels
refuser kubectl apply -f k8s/tests/pod-privilegie.yaml

titre "Étapes 167 à 169 : NetworkPolicies"
montrer kubectl get networkpolicy -n "$NS"
montrer kubectl exec -n "$NS" deploy/frontend -- wget -qO- -T 5 http://api:4000/api/health
kubectl delete pod intrus -n "$NS" --ignore-not-found
kubectl apply -f k8s/tests/pod-intrus.yaml
kubectl wait --for=jsonpath='{.status.phase}'=Failed pod/intrus -n "$NS" --timeout=2m
montrer kubectl logs -n "$NS" intrus
montrer kubectl get pod intrus -n "$NS"

titre "Étapes 171 à 176 : Kyverno"
kubectl apply --server-side --force-conflicts -f "https://github.com/kyverno/kyverno/releases/download/$KYVERNO/install.yaml" > /dev/null
kubectl wait --for=condition=Available deploy --all -n kyverno --timeout=5m
attendre kubectl apply -f k8s/kyverno/
kubectl create namespace demo-kyverno --dry-run=client -o yaml | kubectl apply -f -
policies_actives() {
  ! kubectl apply --dry-run=server -f k8s/tests/deployment-non-conforme.yaml
}
attendre policies_actives
montrer kubectl get validatingpolicies.policies.kyverno.io
refuser kubectl apply -f k8s/tests/deployment-non-conforme.yaml
montrer kubectl rollout restart deploy/frontend -n "$NS"
kubectl rollout status deploy/frontend -n "$NS" --timeout=5m

titre "État final"
montrer kubectl get deploy,pods,svc,ingress,hpa -n "$NS"
