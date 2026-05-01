resource "aws_ecr_repository" "this" {
  name                 = "${var.name_prefix}-${var.environment}"
  image_tag_mutability = "MUTABLE"
}

output "repository_url" {
  value = aws_ecr_repository.this.repository_url
}
