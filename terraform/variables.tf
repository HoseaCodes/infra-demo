variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name, used as a prefix for resource names."
  type        = string
  default     = "infra-demo"
}

variable "environment" {
  description = "Deployment environment (e.g. dev, stage, prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be one of: dev, stage, prod."
  }
}

variable "retained_image_count" {
  description = "Number of most-recent images to retain in the registry."
  type        = number
  default     = 10
}
