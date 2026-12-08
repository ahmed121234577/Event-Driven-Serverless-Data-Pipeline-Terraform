# Event-Driven Order Processor — Terraform Infrastructure

Declarative Terraform configuration provisioning the S3, SQS (with Dead-Letter Queue and redrive policy), and DynamoDB resources for the order-processor pipeline against a local `aws-emulator` endpoint.

## Architecture

`producer.py` -> uploads order JSON to **S3** (`order-processor-raw-orders`) and publishes an event to **SQS** (`order-processor-events`).
`consumer.py` -> reads from **SQS**, fetches the order from **S3**, validates `amount_usd > 0`, and writes idempotently to **DynamoDB** (`Orders`).
Failed messages retry up to `maxReceiveCount` (`VisibilityTimeout = 5s`) and move to **SQS DLQ** (`order-processor-dlq`).

## Resources Provisioned

* `aws_s3_bucket.raw_orders` — Bucket for raw order JSON payloads (`order-processor-raw-orders`).
* `aws_sqs_queue.dlq` — Dead-letter queue for messages exceeding `maxReceiveCount` (`order-processor-dlq`).
* `aws_sqs_queue.events` — Main SQS event queue with `visibility_timeout_seconds = 5` and a JSON `redrive_policy` pointing to `aws_sqs_queue.dlq.arn`.
* `aws_dynamodb_table.orders` — Pay-per-request DynamoDB table (`Orders`) with hash key `OrderId` (`S`).

## Project Structure

```text
order-processor-terraform/
├── provider.tf    # AWS provider configured for local emulator endpoints
├── main.tf        # S3 bucket, SQS DLQ + main queue, and DynamoDB table
├── outputs.tf     # Exported bucket name, queue URLs/ARNs, and table name
├── .gitignore     # Excludes .terraform/, state files, and lock/cache artifacts
└── README.md
```

## Local Setup & Execution

1. Start `aws-emulator` and load your emulator environment variables:

```bash
source ~/emulator-env.sh
```

2. Initialize, preview, and apply the Terraform configuration:

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

3. View exported resource attributes:

```bash
terraform output
```

## Git Commit & Push

```bash
git add README.md
git commit -m "docs: add README for Terraform order processor infrastructure"
git push
```
