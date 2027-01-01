#!/usr/bin/env bash
# Activité 10, étape 295 : métriques DORA calculées depuis l'historique Git
# Usage : bash scripts/dora.sh ../devsecops-portfolio-gitops
set -euo pipefail
GITOPS="${1:-../devsecops-portfolio-gitops}"

livraisons="$(git -C "$GITOPS" log --reverse --grep='^deploy(' --format='%ct %s')"
total="$(grep -c . <<< "$livraisons" || true)"
production="$(grep -c 'deploy(production)' <<< "$livraisons" || true)"
annulees="$(git -C "$GITOPS" log --grep='^Revert "deploy(' --format='%h' | grep -c . || true)"

echo "| Livraison | Date | Délai depuis le commit |"
echo "|---|---|---|"
while read -r date titre; do
  [[ -n "$date" ]] || continue
  version="${titre##* }"
  commit="$(git log -1 --format=%ct "$version" 2> /dev/null || echo "$date")"
  echo "| $titre | $(date -d "@$date" '+%d/%m/%Y %H:%M') | $(((date - commit) / 60)) min |"
done <<< "$livraisons"
echo
echo "Livraisons : $total, dont $production en production"
echo "Livraisons annulées : $annulees"
