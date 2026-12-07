resource "azuread_application" "alz_mg_policy" {
  display_name     = "alz-mg-policy"
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "alz_mg_policy" {
  client_id = azuread_application.alz_mg_policy.client_id
}

resource "azuread_application_federated_identity_credential" "github_actions" {
  application_id = azuread_application.alz_mg_policy.id
  display_name   = "github-actions-production"
  description    = "GitHub Actions OIDC for the alz-mg-policy production environment."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_owner}/${var.github_repository}:environment:${var.github_environment}"
}
