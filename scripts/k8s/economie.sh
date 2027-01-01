#!/usr/bin/env bash
# Libère de la mémoire sur un petit PC, sans rien supprimer
#   economie.sh pause   : garde le portfolio, STAGING, Prometheus et Argo Rollouts
#   economie.sh reprise : relance Argo CD, qui rétablit DEV et PRODUCTION, et Grafana
source "$(dirname "$0")/commun.sh"
trap - ERR

mettre_a() {
  attendre kubectl scale "$3" -n "$2" --replicas="$1" && echo "$2 $3 : $1"
}

case "${1:-}" in
  pause)
    # Argo CD d'abord, sinon il relance aussitôt les environnements GitOps
    mettre_a 0 argocd statefulset/argocd-application-controller
    for ns in argocd cert-manager portfolio-helm portfolio-dev gitops-dev gitops-production; do
      for d in $(kubectl get deploy -n "$ns" -o name); do mettre_a 0 "$ns" "$d"; done
    done
    mettre_a 0 monitoring deployment/monitoring-grafana
    ;;
  reprise)
    for ns in cert-manager argocd; do
      for d in $(kubectl get deploy -n "$ns" -o name); do mettre_a 1 "$ns" "$d"; done
    done
    mettre_a 1 argocd statefulset/argocd-application-controller
    mettre_a 1 monitoring deployment/monitoring-grafana
    ;;
  *)
    echo "Usage : economie.sh pause|reprise"
    exit 1
    ;;
esac
