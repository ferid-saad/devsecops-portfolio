#!/usr/bin/env bash
# Activité 10, étapes 297 et 299 : ressources demandées et consommées sur STAGING
source "$(dirname "$0")/commun.sh"
NS=gitops-staging

arrondir() { awk -v n="${1:-0}" -v f="$2" 'BEGIN { printf "%.0f", n * f }'; }

# Consommation : maximum observé depuis 24 heures
comparer() {
  local app filtre cpu_demande cpu_max ram_demandee ram_max
  echo "| Conteneur | CPU demandé | CPU max | RAM demandée | RAM max |"
  echo "|---|---|---|---|---|"
  for app in api frontend postgres; do
    filtre="namespace=\"$NS\",container=\"$app\""
    cpu_demande="$(valeur "max(kube_pod_container_resource_requests{$filtre,resource=\"cpu\"})")"
    ram_demandee="$(valeur "max(kube_pod_container_resource_requests{$filtre,resource=\"memory\"})")"
    cpu_max="$(valeur "max(max_over_time(rate(container_cpu_usage_seconds_total{$filtre}[5m])[1d:1m]))")"
    ram_max="$(valeur "max(max_over_time(container_memory_working_set_bytes{$filtre}[1d]))")"
    echo "| $app | $(arrondir "$cpu_demande" 1000)m | $(arrondir "$cpu_max" 1000)m | $(arrondir "$ram_demandee" 0.00000095367)Mi | $(arrondir "$ram_max" 0.00000095367)Mi |"
  done
}

titre "Étapes 297 et 299 : demandé et consommé"
montrer comparer
montrer kubectl top pods -n "$NS"
