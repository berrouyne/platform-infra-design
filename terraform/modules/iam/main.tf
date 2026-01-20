############################################
# IAM module
#
# Defines the core IAM roles used by:
# - Application runtime (API + worker)
# - CI/CD system
#
# Policies are intentionally minimal and
# high-level. Fine-grained permissions are
# described in IAM_DESIGN.md.
############################################

############################################
# Application runtime role
############################################

resource "aws_iam_role" "app_runtime" {
  name = "${var.env}-app-runtime-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Env  = var.env
    Role = "app-runtime"
  }
}

############################################
# CI/CD deployment role
############################################

resource "aws_iam_role" "cicd" {
  name = "${var.env}-cicd-deploy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "*"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.cicd_external_id
          }
        }
      }
    ]
  })

  tags = {
    Env  = var.env
    Role = "cicd"
  }
}
