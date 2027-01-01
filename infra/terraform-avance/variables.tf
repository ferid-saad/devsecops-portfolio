variable "floci_endpoint" {
  description = "Adresse de l'émulateur AWS Floci"
  type        = string
  default     = "http://localhost:4566"
}

variable "projet" {
  description = "Préfixe du nom des ressources"
  type        = string
  default     = "portfolio"
}

variable "environnement" {
  description = "Environnement : dev, staging ou prod"
  type        = string
}

variable "versionnement" {
  description = "Conserver les anciennes versions des fichiers"
  type        = bool
}

variable "retention_jours" {
  description = "Durée de conservation des notifications, en jours"
  type        = number
}
