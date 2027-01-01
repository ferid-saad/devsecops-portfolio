#!/usr/bin/env bash
# Activité 6, étapes 136 à 143 : premier déploiement sur K3s
source "$(dirname "$0")/commun.sh"

titre "Étapes 136 et 137 : cluster K3s"
montrer kubectl get nodes -o wide
montrer kubectl get pods -A

deployer

titre "Étape 138 : namespace dédié"
montrer kubectl get namespace "$NS"

titre "Étapes 139 à 142 : Deployments et Services"
montrer kubectl get deploy,pods,svc,pvc -n "$NS"

titre "Étape 143 : communication frontend -> API par le Service"
# Sans readinessProbe (ajoutée à l'étape 157), le Pod est déclaré prêt avant l'API
attendre kubectl exec -n "$NS" deploy/frontend -- wget -qO- http://api:4000/api/health
montrer kubectl exec -n "$NS" deploy/frontend -- wget -qO- http://api:4000/api/health

kubectl port-forward -n "$NS" svc/frontend 3200:80 > /dev/null &
trap 'kill %1 2>/dev/null || true' EXIT
attendre curl -fsS http://127.0.0.1:3200/projects

titre "Message envoyé au frontend puis relu dans PostgreSQL"
montrer curl -fsS -X POST http://127.0.0.1:3200/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":"Ferid Saad","email":"ferid@example.com","subject":"Test K3s","message":"Message envoyé depuis K3s"}'
montrer lire_messages
