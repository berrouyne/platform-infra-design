variable "env" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnets" {
  description = "Private subnet IDs"
  type        = list(string)
}

variable "app_runtime_role_arn" {
  description = "IAM role ARN assumed by application tasks"
  type        = string
}

variable "cicd_role_arn" {
  description = "IAM role ARN used by CI/CD (not used directly here)"
  type        = string
}
