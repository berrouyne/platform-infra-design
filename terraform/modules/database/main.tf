############################################
# Database module
#
# Managed PostgreSQL (RDS) deployed in
# private subnets. Not publicly accessible.
#
# Credentials are NOT defined here and are
# expected to come from a secrets manager.
############################################

############################################
# Security group
############################################

resource "aws_security_group" "db" {
  name        = "${var.env}-db-sg"
  description = "Postgres access from application only"
  vpc_id      = var.vpc_id

  ingress {
    description = "Postgres from private subnets"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.private_subnet_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Env  = var.env
    Name = "${var.env}-db-sg"
  }
}

############################################
# Subnet group
############################################

resource "aws_db_subnet_group" "this" {
  name       = "${var.env}-db-subnet-group"
  subnet_ids = var.private_subnets

  tags = {
    Env  = var.env
    Name = "${var.env}-db-subnets"
  }
}

############################################
# RDS PostgreSQL instance
############################################

resource "aws_db_instance" "this" {
  identifier = "${var.env}-postgres"

  engine         = "postgres"
  engine_version = "15"
  instance_class = "db.t3.micro"

  allocated_storage = 20

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]

  publicly_accessible = false
  skip_final_snapshot = true

  # Credentials are placeholders on purpose.
  # In a real setup, these would come from
  # AWS Secrets Manager or SSM.
  username = "app"
  password = "changeme"

  tags = {
    Env  = var.env
    Name = "${var.env}-postgres"
  }
}
