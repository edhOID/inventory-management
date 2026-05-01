variable "region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "subnet_ids" {
  type = list(string)
}

variable "db_username" {
  type    = string
  default = "inventory_admin"
}

variable "db_password" {
  type      = string
  sensitive = true
}
