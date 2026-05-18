# Pre-wired: CloudWatch log group for the service.
# The CloudWatch alarm + SNS topic are OUT OF SCOPE at the 12h tier —
# call out as a known gap for production in RUNBOOK.md.

resource "aws_kms_key" "logs" {
  description             = "${var.name_prefix} CloudWatch Logs encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  # CloudWatch Logs needs explicit permission to use a KMS key.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableRootAccount"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogs"
        Effect = "Allow"
        Principal = {
          Service = "logs.${var.region}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*",
        ]
        Resource = "*"
        Condition = {
          ArnLike = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:*"
          }
        }
      },
    ]
  })

  tags = { Name = "${var.name_prefix}-logs-kms" }
}

resource "aws_kms_alias" "logs" {
  name          = "alias/${var.name_prefix}-logs"
  target_key_id = aws_kms_key.logs.key_id
}

resource "aws_cloudwatch_log_group" "service" {
  name              = "/ecs/${var.name_prefix}/service"
  retention_in_days = var.log_retention_days
  kms_key_id        = aws_kms_key.logs.arn

  tags = { Name = "${var.name_prefix}-service-logs" }
}

data "aws_caller_identity" "current" {}
