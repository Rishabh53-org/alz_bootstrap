# Entra identity Terraform

This configuration creates one Entra application, its service principal, and
a GitHub Actions federated identity credential for the repository's
`production` environment. It creates no Azure resources or Azure role
assignments.

The target repository's CD workflow authenticates with an administrator-
provisioned bootstrap identity using its client ID, tenant ID, and client
secret, then runs this configuration. Store the secret as the
`AZURE_BOOTSTRAP_CLIENT_SECRET` GitHub environment secret; do not commit it.
The bootstrap identity needs sufficient Entra directory permissions to create
the application, service principal, and federation. It does not need an
Azure subscription for this identity-only operation.

The configuration is intended for a one-time POC run and uses local Terraform
state. Configure durable state or import the existing objects before managing
them in subsequent runs.
