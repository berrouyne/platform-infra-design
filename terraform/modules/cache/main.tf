############################################
# Cache module
#
# Redis (ElastiCache) for caching and
# ephemeral data. Deployed in private
# subnets only.
############################################

############################################
# Security group
############################################

resource "aws_security_group" "redis" {
  name        = "${var.env}-redis-sg"
  description = "Redis access from application only"
  vpc_id      = var.vpc_id

  ingress {
    description = "Redis from private subnets"
    from_port   = 6379
    to_port     = 6379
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
    Name = "${var.env}-redis-sg"
  }
}

############################################
# Subnet group
############################################

resource "aws_elasticache_subnet_group" "this" {
  name       = "${var.env}-redis-subnet-group"
  subnet_ids = var.private_subnets

  tags = {
    Env  = var.env
    Name = "${var.env}-redis-subnets"
  }
}

############################################
# Redis cluster
############################################

resource "aws_elasticache_cluster" "this" {
  cluster_id           = "${var.env}-redis"
  engine               = "redis"
  engine_version       = "7.0"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  port                 = 6379

  subnet_group_name    = aws_elasticache_subnet_group.this.name
  security_group_ids   = [aws_security_group.redis.id]

  tags = {
    Env  = var.env
    Name = "${var.env}-redis"
  }
}
