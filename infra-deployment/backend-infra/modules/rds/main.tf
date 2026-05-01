resource "aws_db_subnet_group" "this" {
  name       = "rds-subnet-${var.environment}"
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "this" {
  identifier              = "inventory-db-${var.environment}"
  allocated_storage       = 20
  engine                  = "postgres"
  engine_version          = "13"
  instance_class          = "db.t3.micro"
  name                    = "inventorydb"
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.this.name
  skip_final_snapshot     = true
  publicly_accessible     = false
}

output "endpoint" {
  value = aws_db_instance.this.endpoint
}
