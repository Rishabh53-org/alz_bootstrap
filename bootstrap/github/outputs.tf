output "repository_url" {
  description = "URL of the created or managed repository."
  value       = github_repository.target.html_url
}

output "repository_environments" {
  description = "GitHub Actions environments created for the repository."
  value       = [for environment in github_repository_environment.target : environment.environment]
}
