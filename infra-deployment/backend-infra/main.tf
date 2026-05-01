module "rds" {
  source          = "./modules/rds"
  environment     = var.environment
  region          = var.region
  subnet_ids      = var.private_subnet_ids
  db_username     = var.db_username
  db_password     = var.db_password
}

module "ecr" {
  source      = "./modules/ecr"
  name_prefix = "inventory-backend"
}

# Example: you can add additional modules for ECS/ECR/IAM here.
