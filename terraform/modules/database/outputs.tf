output "db_endpoint" {
  description = "PostgreSQL endpoint"
  value       = aws_db_instance.this.address
}
