terraform {
  required_version = ">= 1.10" # verrouillage S3 natif

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Chaque service utilisé doit avoir son endpoint, sinon la requête part vers le vrai AWS
provider "aws" {
  region     = "us-east-1"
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
}
