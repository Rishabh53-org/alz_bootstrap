# ALZ GitHub bootstrap POC

This repository is the existing `github-templates` repository. The Terraform
configuration under `bootstrap/github` creates the `alz-mg-policy` repository
in a GitHub organization, uploads the CI/CD workflows from this repository,
and creates its `production` environment.

## GitHub bootstrap

1. Install Terraform 1.5 or later.
2. Set `GITHUB_TOKEN` in your local shell to the organization-authorized PAT.
   Do not add the PAT to Terraform files, `terraform.tfvars`, or Git.
3. Copy `bootstrap/github/terraform.tfvars.example` to
   `bootstrap/github/terraform.tfvars` and set `github_owner`.
4. From `bootstrap/github`, run:

   ```text
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   ```

5. Review the plan. If it only contains the intended GitHub resources, run
   `terraform apply`.

The PAT must be allowed by the organization and have sufficient rights to
create repositories, write repository contents/workflows, and manage
repository environments. Do not commit Terraform state; the local state file
is ignored. Configure an approved remote backend before using this beyond a
disposable POC.

The `github-templates` repository is not recreated because it already exists.
The new `alz-mg-policy` repository is private by default; change
`repository_visibility` only if public visibility is intentional.

## Azure federated identity

The separate configuration under `bootstrap/azure-identity` creates an Entra
application, its service principal, and a GitHub Actions federated credential.
It requires Entra permissions and an authenticated Azure CLI session; having
no subscription access does not necessarily prevent creating the Entra
objects, but it does prevent granting or verifying Azure resource access.

Set the tenant and repository inputs in a local `terraform.tfvars`, authenticate
with `az login --tenant <tenant-id>`, then run these commands from that
directory:

```text
terraform init
terraform validate
terraform plan
terraform apply
```

Apply only with approved Entra permissions. The outputs provide the client ID
for the GitHub repository variables. Do not assign broad Azure roles
automatically: an Azure administrator must grant the least-privilege roles
required by the actual ALZ Terraform resources at their target management-group
scope.

## Azure and workflow prerequisites

The workflows are scaffolding, not proof of Azure readiness. Before running
the CD workflow, add the ALZ Terraform configuration and a durable remote
state backend to `alz-mg-policy`. Configure repository variables
`AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID`, then create
an Entra application/service principal with a federated credential matching
the repository and workflow's GitHub environment. The workflow uses
`production`; its federated subject must match that environment exactly.

An authorized Azure administrator must create the identity, configure OIDC,
and grant the least-privilege roles required at the target management-group
scope. Without those permissions and values, Azure login and deployment
cannot be completed or verified. Before triggering CD, protect `main`, set
required reviewers on the `production` GitHub environment, configure remote
state, and set `TF_REMOTE_STATE_READY=true`. Applying additionally requires an
explicit `enable_apply` input and a repository variable
`ENABLE_TERRAFORM_APPLY=true`. The workflow plans and optionally applies in the
same run; do not enable apply until its Azure scope and safeguards have been
reviewed.
