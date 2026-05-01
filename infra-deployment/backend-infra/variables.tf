variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment name (dev|staging|prod)"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "VPC ID to deploy resources into"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for RDS/ECS"
  type        = list(string)
}

variable "db_username" {
  description = "Database admin username"
  type        = string
  default     = "inventory_admin"
}

variable "db_password" {
  description = "Database password (sensitive)"
  type        = string
  sensitive   = true
}
