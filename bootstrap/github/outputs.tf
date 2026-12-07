output "alz_mg_policy_repository_url" {
  description = "URL of the created alz-mg-policy repository."
  value       = github_repository.alz_mg_policy.html_url
}

output "alz_mg_policy_production_environment" {
  description = "Name of the GitHub environment created for Azure deployment."
  value       = github_repository_environment.production.environment
}
