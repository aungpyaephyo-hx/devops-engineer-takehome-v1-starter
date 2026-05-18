# GitHub OIDC provider + deploy role for CI.
#
# Pre-wired:  the OIDC provider itself.
# # TODO (candidate):
#   1. Finish the trust policy `sub` claim — must be exactly
#      `repo:<github_org>/<github_repo>:${var.github_deploy_ref}`. NOT `repo:*`.
#      A wildcarded `sub` claim is the most-graded failure mode in this brief.
#   2. Attach a policy scoped to the actions your ci.yml actually does
#      (ECR push, ECS update-service, log read, etc.). NO `Action: "*"`,
#      NO `Resource: "*"`.

data "tls_certificate" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# Note: if you already have a GitHub OIDC provider in this AWS account (one per
# account is allowed), import it instead of creating a duplicate:
#   terraform import aws_iam_openid_connect_provider.github arn:aws:iam::<account>:oidc-provider/token.actions.githubusercontent.com
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.github.certificates[0].sha1_fingerprint]

  tags = { Name = "${var.name_prefix}-github-oidc" }
}

# The deploy role assumed by GitHub Actions via OIDC.
# YOU finish the trust policy's `sub` claim and the attached policy.
resource "aws_iam_role" "deploy" {
  name = "${var.name_prefix}-deploy"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            # TODO (candidate): pin the `sub` claim to your fork's main branch.
            # The correct shape is:
            #   "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:${var.github_deploy_ref}"
            # NOT "repo:*", NOT a StringLike with a wildcard, NOT missing entirely.
            # Uncomment and complete:
            #
            # "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:${var.github_deploy_ref}"
          }
        }
      }
    ]
  })

  tags = {
    Name            = "${var.name_prefix}-deploy"
    GithubRepo      = "${var.github_org}/${var.github_repo}"
    GithubDeployRef = var.github_deploy_ref
  }
}

# TODO (candidate): attach a deploy policy.
# The correct shape is an inline policy scoped to:
#   - ECR push to your repo: ecr:GetAuthorizationToken (account-level), and
#     ecr:BatchCheckLayerAvailability / ecr:PutImage / ecr:InitiateLayerUpload /
#     ecr:UploadLayerPart / ecr:CompleteLayerUpload SCOPED TO aws_ecr_repository.service.arn
#   - ECS service update: ecs:UpdateService / ecs:DescribeServices SCOPED TO your service ARN
#   - CloudWatch logs read for debugging: logs:GetLogEvents on the log group ARN
#
# NO `Action: "*"`, NO `Resource: "*"`. We will diff the rendered policy
# document against your `compute.tf` and `ecr.tf` to check scoping.
#
# Example shape (you finish it):
#
# resource "aws_iam_role_policy" "deploy" {
#   name = "${var.name_prefix}-deploy"
#   role = aws_iam_role.deploy.id
#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       { Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = "*" }, # account-level only — defended
#       { Effect = "Allow", Action = [...], Resource = aws_ecr_repository.service.arn },
#       # ...
#     ]
#   })
# }
