
# ==============================================
# VARIABLES
# ==============================================

variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "alb_sg_id" {
  type = string
}

variable "ecs_sg_id" {
  type = string
}

variable "app_port" {
  type = number
}

variable "cpu" {
  type = number
}

variable "memory" {
  type = number
}

variable "desired_count" {
  type = number
}

variable "image_tag" {
  type = string
}

variable "create_service" {
  type = bool
}

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for the public ALB"
  type        = string
}

# ==============================================
# AMAZON ECR
# ==============================================

resource "aws_ecr_repository" "app" {
  name                 = var.name
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

# ==============================================
# AMAZON CLOUDWATCH
# ==============================================

resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/${var.name}"
  retention_in_days = 30
}

# ==============================================
# IAM EXECUTION ROLE
# ==============================================

resource "aws_iam_role" "execution" {
  name = "${var.name}-execution"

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
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ==============================================
# IAM TASK ROLE
# ==============================================

resource "aws_iam_role" "task" {
  name = "${var.name}-task"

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
}

# ==============================================
# AMAZON ECS CLUSTER
# ==============================================

resource "aws_ecs_cluster" "main" {
  name = var.name

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

# ==============================================
# APPLICATION LOAD BALANCER
# ==============================================
# trivy:ignore:AWS-0053
# Approved architecture exception:
# Public-facing ALB required for FleetGov HTTPS access.
# Exposure restricted through ALB security group rules.


resource "aws_lb" "app" {
  name = substr("${var.name}-alb", 0, 32)

  # trivy:ignore:AVD-AWS-0053
  # Approved exception: Public ALB required for HTTPS access.
  internal = false

  load_balancer_type = "application"

  security_groups = [var.alb_sg_id]
  subnets         = var.subnet_ids

  drop_invalid_header_fields = true
  enable_deletion_protection = false
}


# ==============================================
# SUBNET DATA SOURCE
# ==============================================

data "aws_subnet" "first" {
  id = var.subnet_ids[0]
}

# ==============================================
# LOAD BALANCER TARGET GROUP
# ==============================================

resource "aws_lb_target_group" "app" {
  name        = substr("${var.name}-tg", 0, 32)
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = data.aws_subnet.first.vpc_id
  target_type = "ip"

  health_check {
    path    = "/health"
    matcher = "200"
  }
}

# ==============================================
# HTTPS LISTENER - PORT 443
# ==============================================

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.app.arn
  port              = 443
  protocol          = "HTTPS"

  certificate_arn = var.acm_certificate_arn
  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# ==============================================
# HTTP LISTENER - REDIRECT TO HTTPS
# ==============================================

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# ==============================================
# AWS REGION
# ==============================================

data "aws_region" "current" {}

# ==============================================
# ECS FARGATE TASK DEFINITION
# ==============================================

resource "aws_ecs_task_definition" "app" {
  family                   = var.name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = var.cpu
  memory = var.memory

  execution_role_arn = aws_iam_role.execution.arn
  task_role_arn      = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "fleetgov"
      image     = "${aws_ecr_repository.app.repository_url}:${var.image_tag}"
      essential = true

      portMappings = [
        {
          containerPort = var.app_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "fleetgov"
        }
      }
    }
  ])
}

# ==============================================
# ECS FARGATE SERVICE
# ==============================================

resource "aws_ecs_service" "app" {
  count = var.create_service ? 1 : 0

  name            = var.name
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn

  desired_count = var.desired_count
  launch_type   = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.ecs_sg_id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "fleetgov"
    container_port   = var.app_port
  }

  depends_on = [
    aws_lb_listener.https
  ]
}

# ==============================================
# OUTPUTS
# ==============================================

output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  value = var.create_service ? aws_ecs_service.app[0].name : null
}

output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "task_family" {
  value = aws_ecs_task_definition.app.family
}
