variable "projet" {
  description = "Préfixe du nom des ressources"
  type        = string
}

variable "environnement" {
  description = "Environnement déployé"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environnement)
    error_message = "L'environnement doit être dev, staging ou prod."
  }
}

variable "versionnement" {
  description = "Conserver les anciennes versions des fichiers"
  type        = bool
  default     = true
}

variable "retention_jours" {
  description = "Durée de conservation des notifications, en jours"
  type        = number
  default     = 1

  validation {
    condition     = var.retention_jours >= 1 && var.retention_jours <= 14
    error_message = "SQS conserve les messages entre 1 et 14 jours."
  }
}
