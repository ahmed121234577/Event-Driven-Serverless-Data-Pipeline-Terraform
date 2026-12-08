output "raw_orders_bucket_name" {
  value       = aws_s3_bucket.raw_orders.bucket
  description = "S3 bucket storing raw order JSON payloads"
}

output "dlq_url" {
  value       = aws_sqs_queue.dlq.url
  description = "Dead-letter queue URL for failed order messages"
}

output "dlq_arn" {
  value       = aws_sqs_queue.dlq.arn
  description = "Dead-letter queue ARN"
}

output "events_queue_url" {
  value       = aws_sqs_queue.events.url
  description = "Main SQS queue URL for order events"
}

output "orders_table_name" {
  value       = aws_dynamodb_table.orders.name
  description = "DynamoDB table storing processed orders"
}
