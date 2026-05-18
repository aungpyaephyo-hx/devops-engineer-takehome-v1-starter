# ====================================================================
# SKELETON — YOU WRITE THIS FILE
# ====================================================================
#
# Pre-wired (in this file): only the ECS cluster.
# YOU write everything else:
#
#   - aws_ecs_task_definition.service
#       * container definition with: image = "<ecr-repo>:<tag>" referenced by digest
#         after CI pushes; portMappings; logConfiguration → aws_cloudwatch_log_group.service
#       * secrets block resolving DATABASE_PASSWORD from
#         aws_secretsmanager_secret.db_password.arn
#       * environment with DATABASE_URL pieces, LOG_LEVEL, PORT, BUILD_SHA
#       * task_role_arn = aws_iam_role.task.arn
#       * execution_role_arn = aws_iam_role.task_execution.arn
#
#   - aws_iam_role.task — what the SERVICE itself can do (your business logic
#     permissions; for this take-home, probably nothing or near-nothing).
#       * inline policy, NOT `*` on Action/Resource.
#
#   - aws_iam_role.task_execution — what the ECS AGENT can do (pull from ECR,
#     write logs, resolve the secret).
#       * Managed policy: AmazonECSTaskExecutionRolePolicy
#       * Inline policy adding: kms:Decrypt on aws_kms_key.rds.arn
#         (so it can decrypt the SecretsManager secret), and
#         secretsmanager:GetSecretValue on aws_secretsmanager_secret.db_password.arn
#
#   - aws_ecs_service.service
#       * desired_count = 1 for the take-home (2 for HA in production)
#       * network_configuration with private subnets, assign_public_ip = false
#       * load_balancer with target_group_arn = aws_lb_target_group.service.arn
#       * depends_on the listener so it doesn't start before the LB is ready
#
#   - aws_lb.main (internet-facing ALB)
#       * subnets = aws_subnet.public[*].id
#       * security_groups = [aws_security_group.alb.id]
#       * drop_invalid_header_fields = true
#       * access_logs to an S3 bucket you create (or skip the access-logs S3
#         bucket and document it as a production gap)
#
#   - aws_lb_target_group.service
#       * target_type = "ip" (required for Fargate)
#       * port = 8080, protocol = HTTP
#       * health_check on /healthz
#
#   - aws_lb_listener.https — HTTPS on 443, default action = forward to target group
#     * For the take-home you can use `aws_acm_certificate` with DNS validation,
#       OR use a placeholder data source if you don't have a hosted zone; either
#       way DEFEND the choice in JUDGEMENT.md.
#
#   - aws_lb_listener.http_redirect — HTTP on 80, default action = redirect to HTTPS.
#
#   - aws_security_group.task — egress only; ingress from the ALB SG on port 8080.
#
#   - aws_security_group_rule.db_ingress_from_task — opens RDS port 5432 from
#     aws_security_group.task to aws_security_group.db. Lives here (not in
#     database.tf) to avoid the circular SG dependency.
#
# Things we WILL diff against the rubric:
#   - No `*` on any IAM Action or Resource.
#   - No hardcoded password anywhere — the password resolves via Secrets Manager.
#   - No `cidr_blocks = ["0.0.0.0/0"]` on the task or db SGs.
#   - Image referenced by IMMUTABLE tag or digest, not `:latest`.
#
# Start small: get an empty service + ALB target group working, see it
# CrashLoopBackOff because there's no image yet, then push from CI.

resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = { Name = "${var.name_prefix}-cluster" }
}

resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name       = aws_ecs_cluster.main.name
  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }
}

# --- YOUR WORK STARTS HERE ---
#
# resource "aws_iam_role" "task" { ... }
# resource "aws_iam_role" "task_execution" { ... }
# resource "aws_ecs_task_definition" "service" { ... }
# resource "aws_security_group" "task" { ... }
# resource "aws_security_group_rule" "db_ingress_from_task" { ... }
# resource "aws_lb" "main" { ... }
# resource "aws_lb_target_group" "service" { ... }
# resource "aws_acm_certificate" "alb" { ... }   # or a data source
# resource "aws_lb_listener" "https" { ... }
# resource "aws_lb_listener" "http_redirect" { ... }
# resource "aws_ecs_service" "service" { ... }
