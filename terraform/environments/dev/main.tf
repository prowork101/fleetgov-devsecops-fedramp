locals {
  name = "fleetgov-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name     = local.name
  vpc_cidr = var.vpc_cidr
  azs      = var.azs
}

module "security" {
  source = "../../modules/security"

  name          = local.name
  vpc_id        = module.network.vpc_id
  app_port      = 8000
  allowed_cidrs = var.allowed_cidrs
}

module "compute" {
  source = "../../modules/compute"

  name           = local.name
  subnet_ids     = module.network.public_subnet_ids
  alb_sg_id      = module.security.alb_sg_id
  ecs_sg_id      = module.security.ecs_sg_id
  app_port       = 8000
  cpu            = 256
  memory         = 512
  desired_count  = var.desired_count
  image_tag      = var.image_tag
  create_service = var.create_service
  acm_certificate_arn = var.acm_certificate_arn
}

module "monitoring" {
  source = "../../modules/monitoring"

  name = local.name
}