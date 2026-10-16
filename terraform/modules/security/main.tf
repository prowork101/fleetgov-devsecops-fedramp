
# ==============================================
# VARIABLES
# ==============================================

variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "app_port" {
  type = number
}

variable "allowed_cidrs" {
  type = list(string)
}

# ==============================================
# APPLICATION LOAD BALANCER SECURITY GROUP
# ==============================================

resource "aws_security_group" "alb" {
  name_prefix = "${var.name}-alb-"
  description = "FleetGov ALB HTTPS access"
  vpc_id      = var.vpc_id

  # HTTP - redirect to HTTPS
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidrs
    description = "HTTP redirect to HTTPS"
  }

  # HTTPS - encrypted application access
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidrs
    description = "HTTPS application traffic"
  }

  # ALB forwards requests to ECS containers
  egress {
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
    description     = "Application traffic to ECS"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ==============================================
# ECS FARGATE SECURITY GROUP
# ==============================================

resource "aws_security_group" "ecs" {
  name_prefix = "${var.name}-ecs-"
  description = "FleetGov ECS containers accept traffic from ALB"
  vpc_id      = var.vpc_id

  # Only the ALB can access the application
  ingress {
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
    description     = "Application traffic from ALB"
  }

  # HTTPS outbound access for application dependencies
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS outbound access"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ==============================================
# OUTPUTS
# ==============================================

output "alb_sg_id" {
  value = aws_security_group.alb.id
}

output "ecs_sg_id" {
  value = aws_security_group.ecs.id
}
