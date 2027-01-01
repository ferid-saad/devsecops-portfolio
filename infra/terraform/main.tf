locals {
  prefix = "${var.project}-${var.environment}"
}

# Stockage de fichiers (pièces jointes du formulaire de contact)
resource "aws_s3_bucket" "attachments" {
  bucket = "${local.prefix}-pieces-jointes"
}

resource "aws_s3_bucket_versioning" "attachments" {
  bucket = aws_s3_bucket.attachments.id

  versioning_configuration {
    status = "Enabled"
  }
}

# File de notifications des messages de contact
resource "aws_sqs_queue" "notifications" {
  name                      = "${local.prefix}-notifications"
  message_retention_seconds = 86400 # 1 jour
}

# Suivi des événements
resource "aws_dynamodb_table" "events" {
  name         = "${local.prefix}-evenements"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}
