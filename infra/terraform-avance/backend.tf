# Étapes 127 et 128 : state distant dans un bucket S3 de Floci, avec verrouillage.
# Un backend n'accepte pas de variable : la clé (un state par environnement) est donnée à l'init.
terraform {
  backend "s3" {
    bucket       = "portfolio-terraform-state"
    region       = "us-east-1"
    use_lockfile = true # crée <clé>.tflock pendant chaque opération

    endpoints                   = { s3 = "http://localhost:4566" }
    access_key                  = "test" # identifiants fictifs, acceptés par Floci
    secret_key                  = "test"
    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
  }
}
