resource "azuread_application" "repository" {
  display_name     = var.github_repository
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "repository" {
  client_id = azuread_application.repository.client_id
}

resource "azuread_application_federated_identity_credential" "github_actions" {
  application_id = azuread_application.repository.id
  display_name   = "github-actions-${var.github_environment}"
  description    = "GitHub Actions OIDC for ${var.github_repository} environment ${var.github_environment}."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_owner}/${var.github_repository}:environment:${var.github_environment}"
}

resource "azuread_application_federated_identity_credential" "alz_plan" {
  application_id = azuread_application.repository.id
  display_name   = "github-actions-plan"
  description    = "GitHub Actions OIDC for the ${var.github_repository} plan environment."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_owner}/${var.github_repository}:environment:plan"
}

resource "azuread_application_federated_identity_credential" "alz_apply" {
  application_id = azuread_application.repository.id
  display_name   = "github-actions-apply"
  description    = "GitHub Actions OIDC for the ${var.github_repository} apply environment."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_owner}/${var.github_repository}:environment:apply"
}
