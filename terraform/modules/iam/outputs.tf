output "app_runtime_role_arn" {
  description = "ARN of the application runtime IAM role"
  value       = aws_iam_role.app_runtime.arn
}

output "cicd_role_arn" {
  description = "ARN of the CI/CD deployment IAM role"
  value       = aws_iam_role.cicd.arn
}
