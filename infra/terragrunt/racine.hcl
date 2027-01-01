# Étape 132 : la partie commune est écrite une seule fois.
# Chaque environnement ajoute seulement ses propres valeurs.
locals {
  environnement = basename(get_original_terragrunt_dir())
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../terraform-avance"

  extra_arguments "state" {
    commands  = ["init"]
    arguments = ["-backend-config=key=terragrunt/${local.environnement}/terraform.tfstate"]
  }
}

inputs = {
  projet        = "terragrunt"
  environnement = local.environnement
}
