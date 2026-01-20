############################################
# Compute module
#
# Runs the API and background worker as
# ECS services on Fargate.
#
# - One shared cluster (intentional)
# - Separate services for API and worker
# - No public access here (LB omitted on purpose)
############################################

############################################
# ECS cluster
############################################

resource "aws_ecs_cluster" "this" {
  name = "${var.env}-cluster"

  tags = {
    Env  = var.env
    Name = "${var.env}-ecs-cluster"
  }
}

############################################
# Task execution role (AWS-managed policy)
############################################

resource "aws_iam_role" "task_execution" {
  name = "${var.env}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

############################################
# Security group for tasks
############################################

resource "aws_security_group" "tasks" {
  name   = "${var.env}-ecs-tasks-sg"
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Env  = var.env
    Name = "${var.env}-ecs-tasks-sg"
  }
}

############################################
# API task definition
############################################

resource "aws_ecs_task_definition" "api" {
  family                   = "${var.env}-api"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  execution_role_arn = aws_iam_role.task_execution.arn
  task_role_arn      = var.app_runtime_role_arn

  container_definitions = jsonencode([
    {
      name      = "api"
      image     = "example/api:latest"
      essential = true
      portMappings = [
        {
          containerPort = 3000
          protocol      = "tcp"
        }
      ]
    }
  ])
}

############################################
# Worker task definition
############################################

resource "aws_ecs_task_definition" "worker" {
  family                   = "${var.env}-worker"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  execution_role_arn = aws_iam_role.task_execution.arn
  task_role_arn      = var.app_runtime_role_arn

  container_definitions = jsonencode([
    {
      name      = "worker"
      image     = "example/worker:latest"
      essential = true
    }
  ])
}

############################################
# API service
############################################

resource "aws_ecs_service" "api" {
  name            = "${var.env}-api"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.private_subnets
    security_groups = [aws_security_group.tasks.id]
  }
}

############################################
# Worker service
############################################

resource "aws_ecs_service" "worker" {
  name            = "${var.env}-worker"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.worker.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.private_subnets
    security_groups = [aws_security_group.tasks.id]
  }
}
