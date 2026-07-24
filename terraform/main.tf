# Provisions the container registry that the CI/CD pipeline pushes to and that
# Kubernetes pulls from. Kept deliberately small — one well-formed, tagged
# resource with a cost-control lifecycle policy — to demonstrate IaC structure
# without requiring a full cloud environment to be stood up.

locals {
  name = "${var.project}-${var.environment}"

  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_ecr_repository" "app" {
  name                 = local.name
  image_tag_mutability = "IMMUTABLE"

  # Scan images for known vulnerabilities on push.
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = local.tags
}

# Keep registry costs bounded: retain only the most recent images.
resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last ${var.retained_image_count} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.retained_image_count
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
