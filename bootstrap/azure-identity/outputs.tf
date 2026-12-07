output "application_client_id" {
  description = "Client ID to set as the AZURE_CLIENT_ID GitHub repository variable."
  value       = azuread_application.alz_mg_policy.client_id
}

output "service_principal_object_id" {
  description = "Object ID of the service principal; an Azure administrator can use it when granting Azure roles."
  value       = azuread_service_principal.alz_mg_policy.object_id
}

output "federated_credential_subject" {
  description = "GitHub OIDC subject configured for this application."
  value       = azuread_application_federated_identity_credential.github_actions.subject
}
