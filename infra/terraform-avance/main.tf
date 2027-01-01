# Étapes 124 et 125 : le même module pour chaque environnement, avec des valeurs différentes
module "portfolio" {
  source = "./modules/portfolio"

  projet          = var.projet
  environnement   = var.environnement
  versionnement   = var.versionnement
  retention_jours = var.retention_jours
}
