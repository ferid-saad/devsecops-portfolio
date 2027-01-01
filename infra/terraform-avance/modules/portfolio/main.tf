locals {
  prefixe = "${var.projet}-${var.environnement}"
  tags = {
    Projet        = var.projet
    Environnement = var.environnement
    GerePar       = "terraform"
  }
}

# Pièces jointes du formulaire de contact
resource "aws_s3_bucket" "pieces_jointes" {
  bucket = "${local.prefixe}-pieces-jointes"
  tags   = local.tags
}

resource "aws_s3_bucket_versioning" "pieces_jointes" {
  bucket = aws_s3_bucket.pieces_jointes.id

  versioning_configuration {
    status = var.versionnement ? "Enabled" : "Suspended"
  }
}

# Clé gérée par AWS : une clé KMS personnelle est payante et inutile pour ce laboratoire
#trivy:ignore:AWS-0132
resource "aws_s3_bucket_server_side_encryption_configuration" "pieces_jointes" {
  bucket = aws_s3_bucket.pieces_jointes.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Aucun fichier ne peut devenir public
resource "aws_s3_bucket_public_access_block" "pieces_jointes" {
  bucket = aws_s3_bucket.pieces_jointes.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Notifications des messages de contact
resource "aws_sqs_queue" "notifications" {
  name                      = "${local.prefixe}-notifications"
  message_retention_seconds = var.retention_jours * 86400
  sqs_managed_sse_enabled   = true
  tags                      = local.tags
}

# Suivi des événements
resource "aws_dynamodb_table" "evenements" {
  name         = "${local.prefixe}-evenements"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"
  tags         = local.tags

  attribute {
    name = "id"
    type = "S"
  }
}
