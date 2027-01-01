#!/usr/bin/env bash
# Étapes 124 à 128, 131 et 132 : Terraform avancé, OpenTofu et Terragrunt sur Floci
# Prérequis : Docker, AWS CLI, Terraform (>= 1.10), OpenTofu et Terragrunt
set -Eeuo pipefail
cd "$(dirname "$0")/.."
trap 'echo "ÉCHEC à la ligne $LINENO"' ERR

FLOCI=http://localhost:4566
BUCKET=portfolio-terraform-state
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
export TF_IN_AUTOMATION=1 TF_CLI_ARGS="-no-color"

# Dossier temporaire au chemin court, à côté du projet : le provider AWS pèse environ 800 Mo
CACHE="$(cd .. && { pwd -W 2> /dev/null || pwd; })/.tf-cache"
mkdir -p "$CACHE/plugins"
export TF_PLUGIN_CACHE_DIR="$CACHE/plugins" TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=1
export TG_DOWNLOAD_DIR="$CACHE/tg" TG_TF_PATH=terraform TG_NON_INTERACTIVE=true TG_NO_COLOR=true
trap 'rm -rf "$CACHE"' EXIT

titre() { printf '\n===== %s =====\n' "$1"; }
aws_floci() { aws --endpoint-url "$FLOCI" "$@"; }
floci_pret() { curl -sf -m 5 "$FLOCI/_floci/health" > /dev/null; }

for outil in docker aws terraform tofu terragrunt; do
  command -v "$outil" > /dev/null || { echo "Outil manquant : $outil"; exit 1; }
done

titre "Floci"
# Repart d'un Floci vide : un essai interrompu peut laisser un verrou
docker rm -f floci-terraform > /dev/null 2>&1 || true
if ! floci_pret; then
  docker run -d --name floci-terraform -p 4566:4566 floci/floci:2.8.0 > /dev/null
  for _ in $(seq 1 30); do floci_pret && break; sleep 2; done
fi
floci_pret && echo "Floci répond sur $FLOCI"

titre "Étape 127 : bucket du state distant"
if ! aws_floci s3api head-bucket --bucket "$BUCKET" > /dev/null 2>&1; then
  aws_floci s3 mb "s3://$BUCKET"
fi
aws_floci s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
echo "Versionnement activé : un ancien state peut être restauré"

cd infra/terraform-avance
choisir() {
  terraform init -input=false -reconfigure -backend-config="key=$1/terraform.tfstate" > /dev/null
}

titre "Étapes 124 et 125 : un module, trois environnements"
for env in dev staging prod; do
  echo "--- $env"
  choisir "$env"
  terraform apply -input=false -auto-approve -var-file="environnements/$env.tfvars" |
    grep -vE 'Still creating|Creating\.\.\.|^$' | sed -n '/Creation complete/p; /^Apply complete/,$p'
done

titre "Étapes 126 et 127 : un state par environnement dans S3"
aws_floci s3 ls --recursive "s3://$BUCKET"
choisir dev
terraform state list

titre "Étape 128 : verrouillage du state"
# Cette première exécution attend une confirmation pendant 40 secondes et garde le verrou
sleep 40 | terraform apply -var-file=environnements/dev.tfvars \
  -replace=module.portfolio.aws_sqs_queue.notifications > /dev/null 2>&1 &
premiere=$!
for _ in $(seq 1 30); do
  if aws_floci s3api head-object --bucket "$BUCKET" --key dev/terraform.tfstate.tflock > /dev/null 2>&1; then break; fi
  sleep 1
done
echo "Verrou posé par la première exécution :"
aws_floci s3 ls --recursive "s3://$BUCKET/dev/"
echo "Deuxième exécution :"
if terraform plan -input=false -var-file=environnements/dev.tfvars; then
  echo "ERREUR : la deuxième exécution aurait dû être bloquée"
  exit 1
fi
echo "Blocage attendu : OK"
wait "$premiere" || true
echo "Après la fin de la première exécution :"
terraform plan -input=false -var-file=environnements/dev.tfvars | grep -E '^(No changes|Plan:)'

titre "Destruction des trois environnements"
for env in dev staging prod; do
  choisir "$env"
  echo "$env : $(terraform destroy -input=false -auto-approve -var-file="environnements/$env.tfvars" | grep '^Destroy complete')"
done

titre "Étape 131 : la même infrastructure avec OpenTofu"
# Copie temporaire : les fichiers de verrouillage des deux outils ne se mélangent pas
copie="$CACHE/tofu"
mkdir -p "$copie"
cp -R ./*.tf modules environnements "$copie/"
(
  cd "$copie"
  tofu version | sed -n 1p
  tofu init -input=false -backend-config="key=tofu/dev/terraform.tfstate" > /dev/null
  tofu apply -input=false -auto-approve -var projet=tofu -var-file=environnements/dev.tfvars | sed -n '/^Apply complete/,$p'
  tofu destroy -input=false -auto-approve -var projet=tofu -var-file=environnements/dev.tfvars | grep '^Destroy complete'
)
rm -rf "$copie"

titre "Étape 132 : les trois environnements avec Terragrunt"
cd ../terragrunt
terragrunt --version
terragrunt run --all --parallelism 1 -- apply -input=false -auto-approve 2>&1 | grep -E 'Apply complete|Error|Succeeded|Failed'
aws_floci s3 ls --recursive "s3://$BUCKET/terragrunt/"
terragrunt run --all --parallelism 1 -- destroy -input=false -auto-approve 2>&1 | grep -E 'Destroy complete|Error|Succeeded|Failed'

titre "Terminé"
echo "Floci peut être arrêté avec : docker rm -f floci-terraform"
