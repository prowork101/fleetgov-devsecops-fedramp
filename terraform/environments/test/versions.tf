provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "FleetGov"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}