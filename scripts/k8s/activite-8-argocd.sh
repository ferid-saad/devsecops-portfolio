#!/usr/bin/env bash
# Activité 8, étapes 205 à 215 : GitOps avec Argo CD
source "$(dirname "$0")/commun.sh"

ARGOCD=v3.6.7
GITOPS=https://raw.githubusercontent.com/ferid-saad/devsecops-portfolio-gitops/main
ENVS=(dev staging production)

titre "Étape 205 : installation d'Argo CD"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/$ARGOCD/manifests/install.yaml" > /dev/null
# HTTP derrière l'Ingress local
kubectl patch configmap argocd-cmd-params-cm -n argocd --type merge -p '{"data":{"server.insecure":"true"}}'
kubectl rollout restart deploy/argocd-server -n argocd
for d in argocd-server argocd-repo-server argocd-applicationset-controller argocd-redis; do
  kubectl rollout status "deploy/$d" -n argocd --timeout=15m
done
kubectl rollout status statefulset/argocd-application-controller -n argocd --timeout=15m
kubectl apply -f k8s/argocd/ingress.yaml
montrer kubectl get pods -n argocd

# Les Secrets ne sont pas dans Git : ils sont créés avant la première synchronisation
for env in "${ENVS[@]}"; do
  NS="gitops-$env"
  kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
  creer_secret
done

titre "Étapes 206, 207, 211, 212 et 215 : trois environnements générés par l'ApplicationSet"
kubectl apply -f "$GITOPS/argocd/applicationset.yaml"
en_ordre() {
  [[ "$(kubectl get application "portfolio-$1" -n argocd -o jsonpath='{.status.sync.status}/{.status.health.status}')" == "Synced/Healthy" ]]
}
for env in "${ENVS[@]}"; do
  echo "Attente de portfolio-$env..."
  attendre en_ordre "$env" || attendre en_ordre "$env"
done
montrer kubectl get applications -n argocd
for env in "${ENVS[@]}"; do
  montrer kubectl get deploy -n "gitops-$env"
done

titre "Étape 209 : self-healing"
NS=gitops-dev
montrer kubectl scale deploy/frontend -n "$NS" --replicas=4
revenu() {
  [[ "$(kubectl get deploy frontend -n "$NS" -o jsonpath='{.spec.replicas}')" == "$1" ]]
}
attendre revenu 1
echo "Argo CD a rétabli la valeur de Git"
montrer kubectl get deploy frontend -n "$NS"

titre "Étape 214 : même image dans les trois environnements"
for env in "${ENVS[@]}"; do
  montrer kubectl get pods -n "gitops-$env" -l app=api -o jsonpath='{.items[0].status.containerStatuses[0].imageID}'
done
