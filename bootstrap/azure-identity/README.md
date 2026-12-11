# Entra identity Terraform

This configuration creates one Entra application, its service principal, and
GitHub Actions federated identity credentials for the repository's
`production`, `plan`, and `apply` environments. The plan/apply subjects match
the standard GitHub OIDC environment claims used by the copied ALZ reusable
workflows. It creates no Azure resources or Azure role assignments.

The target repository's CD workflow authenticates with an administrator-
provisioned bootstrap identity using its client ID, tenant ID, and client
secret, then runs this configuration. Store the secret as the
`AZURE_BOOTSTRAP_CLIENT_SECRET` GitHub environment secret; do not commit it.
The bootstrap identity needs sufficient Entra directory permissions to create
the application, service principal, and federations. It does not need an Azure
subscription for this identity-only operation. After creation, an administrator
must separately grant the new service principal the Azure permissions required
for ALZ deployment and configure remote Terraform state.

The configuration is intended for a one-time POC run and uses local Terraform
state. Configure durable state or import the existing objects before managing
them in subsequent runs.
