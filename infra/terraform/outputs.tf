output "bucket_name" {
  description = "Nom du bucket S3"
  value       = aws_s3_bucket.attachments.bucket
}

output "queue_url" {
  description = "URL de la file SQS"
  value       = aws_sqs_queue.notifications.url
}

output "table_name" {
  description = "Nom de la table DynamoDB"
  value       = aws_dynamodb_table.events.name
}
