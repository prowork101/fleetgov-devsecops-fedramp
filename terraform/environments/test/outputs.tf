output "vpc_id" {
  value = module.network.vpc_id
}

output "ecr_repository_url" {
  value = module.compute.ecr_repository_url
}

output "ecs_cluster_name" {
  value = module.compute.ecs_cluster_name
}

output "ecs_service_name" {
  value = module.compute.ecs_service_name
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "task_family" {
  value = module.compute.task_family
}