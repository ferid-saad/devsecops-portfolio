variable "floci_endpoint" {
  description = "Adresse de l'émulateur AWS Floci"
  type        = string
  default     = "http://192.168.50.88:4566"
}

variable "aws_region" {
  description = "Région AWS simulée"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Préfixe du nom des ressources"
  type        = string
  default     = "devsecops-portfolio"
}

variable "environment" {
  description = "Environnement déployé"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "L'environnement doit être dev, staging ou prod."
  }
}
