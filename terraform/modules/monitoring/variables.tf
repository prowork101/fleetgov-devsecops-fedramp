variable "enable_guardduty" {
  description = "Enable AWS GuardDuty threat detection"
  type        = bool
  default     = false
}

variable "name" {
  description = "Resource naming prefix for monitoring resources"
  type        = string
}