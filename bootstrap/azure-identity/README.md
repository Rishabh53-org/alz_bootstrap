# Entra identity Terraform

This configuration creates one Entra application, its service principal, and
a GitHub Actions federated identity credential for the repository's
`production` environment. It creates no Azure resources or Azure role
assignments.

The target repository's CD workflow authenticates with an administrator-
provisioned bootstrap identity, then runs this configuration. That bootstrap
identity must already have an OIDC federated credential for the
`identity-bootstrap` GitHub environment and sufficient Entra directory
permissions to create the application, service principal, and federation.

The configuration is intended for a one-time POC run and uses local Terraform
state. Configure durable state or import the existing objects before managing
them in subsequent runs.
