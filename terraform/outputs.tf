output "repository_url" {
  description = "URL of the container registry to push images to and pull from in k8s."
  value       = aws_ecr_repository.app.repository_url
}

output "repository_name" {
  description = "Name of the ECR repository."
  value       = aws_ecr_repository.app.name
}
