variable "env" {
  description = "Environment name"
  type        = string
}

variable "cicd_external_id" {
  description = "External ID used by CI/CD when assuming the deploy role"
  type        = string
  default     = "cicd"
}
