output "rds_endpoint" {
  description = "RDS cluster/instance endpoint"
  value       = module.rds.endpoint
  sensitive   = false
}

output "ecr_repository_url" {
  description = "ECR repository URL for backend image"
  value       = module.ecr.repository_url
}
