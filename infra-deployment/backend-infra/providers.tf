terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }

  # Example remote state backend — update values for your org/account
  backend "s3" {
    bucket         = "<REPLACE_WITH_YOUR_TFSTATE_BUCKET>"
    key            = "inventory-management/infra-deployment/backend/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "<REPLACE_WITH_YOUR_DYNAMODB_LOCK_TABLE>"
  }
}

provider "aws" {
  region = var.region
}
