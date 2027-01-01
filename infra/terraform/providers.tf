terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Étape 119 : le provider AWS officiel, dirigé vers Floci au lieu du vrai cloud.
# Chaque service utilisé doit avoir son endpoint, sinon la requête part vers AWS.
provider "aws" {
  region     = var.aws_region
  access_key = "test" # identifiants fictifs, acceptés par Floci
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    dynamodb = var.floci_endpoint
    s3       = var.floci_endpoint
    sqs      = var.floci_endpoint
    sts      = var.floci_endpoint
  }

  default_tags {
    tags = {
      Projet        = var.project
      Environnement = var.environment
      GerePar       = "terraform"
    }
  }
}
