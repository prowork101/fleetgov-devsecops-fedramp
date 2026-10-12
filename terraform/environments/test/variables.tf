variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "allowed_cidrs" {
  type = list(string)
}

variable "app_port" {
  type    = number
  default = 8000
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "create_service" {
  type    = bool
  default = false
}

variable "desired_count" {
  type    = number
  default = 0
}

variable "enable_guardduty" {
  type    = bool
  default = false
}