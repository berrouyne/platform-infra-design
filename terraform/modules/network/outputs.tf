############################################
# Network module outputs
#
# Exposes only what other modules need.
############################################

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs (for load balancers)"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs (for application and data)"
  value       = aws_subnet.private[*].id
}
