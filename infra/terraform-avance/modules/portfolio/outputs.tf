output "ressources" {
  description = "Noms des ressources créées"
  value = {
    bucket = aws_s3_bucket.pieces_jointes.bucket
    file   = aws_sqs_queue.notifications.name
    table  = aws_dynamodb_table.evenements.name
  }
}
