resource "aws_s3_bucket" "raw_orders" {
  bucket = "order-processor-raw-orders"
}

resource "aws_sqs_queue" "dlq" {
  name = "order-processor-dlq"
}

resource "aws_sqs_queue" "events" {
  name                       = "order-processor-events"
  visibility_timeout_seconds = 5

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
}

resource "aws_dynamodb_table" "orders" {
  name         = "Orders"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "OrderId"

  attribute {
    name = "OrderId"
    type = "S"
  }
}
