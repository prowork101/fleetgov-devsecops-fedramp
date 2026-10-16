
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

variable "ecs_egress_cidrs" {
  description = "Approved IPv4 CIDR destinations for ECS HTTPS outbound traffic"
  type        = list(string)
  default     = []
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

  # HTTPS access to approved destinations only
  dynamic "egress" {
    for_each = var.ecs_egress_cidrs

    content {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [egress.value]
      description = "Approved ECS HTTPS destination"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ==============================================
# ALB TO ECS OUTBOUND RULE
# ==============================================

resource "aws_security_group_rule" "alb_to_ecs" {
  type                     = "egress"
  security_group_id        = aws_security_group.alb.id
  source_security_group_id = aws_security_group.ecs.id

  from_port   = var.app_port
  to_port     = var.app_port
  protocol    = "tcp"

  description = "ALB outbound traffic to ECS application"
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
