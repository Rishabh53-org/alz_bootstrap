output "application_client_id" {
  description = "Client ID for the repository's Entra application."
  value       = azuread_application.repository.client_id
}

output "service_principal_object_id" {
  description = "Object ID of the service principal; an Azure administrator can use it when granting Azure roles."
  value       = azuread_service_principal.repository.object_id
}

output "federated_credential_subject" {
  description = "GitHub OIDC subject configured for this application."
  value       = azuread_application_federated_identity_credential.github_actions.subject
}

output "alz_plan_federated_credential_subject" {
  description = "GitHub OIDC subject for the ALZ plan environment."
  value       = azuread_application_federated_identity_credential.alz_plan.subject
}

output "alz_apply_federated_credential_subject" {
  description = "GitHub OIDC subject for the ALZ apply environment."
  value       = azuread_application_federated_identity_credential.alz_apply.subject
}
