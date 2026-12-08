# ALZ GitHub bootstrap POC

This repository is the existing `github-templates` repository. The manually
triggered GitHub Actions workflow bootstraps `alz-mg-policy` and copies its
Terraform CI/CD workflows. A separate Terraform configuration under
`bootstrap/github` is also available for local GitHub bootstrap.

## Bootstrap from GitHub Actions

The manually triggered workflow at
`.github/workflows/bootstrap-alz-repository.yml` creates the private
`alz-mg-policy` repository (if it does not exist), copies the CI/CD workflow
templates from this repository into `.github/workflows/`, and creates the
`production` environment. The existing `github-templates` repository is the
source; the workflow does not try to create itself.

1. Commit and push this repository, including `.github/workflows/` and
   `.github/workflow-templates/`, to the `main` branch of
   `Rishabh53-org/github-templates`.
2. In that repository, go to **Settings → Secrets and variables → Actions →
   New repository secret**. Name the secret `ORG_BOOTSTRAP_PAT` and paste the
   actual token value for your PAT named “Azure Landing Zone”. The PAT's name
   is only a label; GitHub Actions needs the token value as a repository
   secret. Never put the value in a workflow file or log.
3. Ensure the PAT is authorized for the organization and can create
   repositories, write repository contents including workflow files, and
   create repository environments. Organization policy may require approving
   the PAT. A fine-grained PAT must be granted access to the organization and
   required permissions for repository administration, contents, and
   workflows.
4. Open **Actions → Bootstrap ALZ GitHub repository**, select **Run
   workflow** on `main`, and start the run.
5. Check the run summary and open `Rishabh53-org/alz-mg-policy`. The workflow
   stops if an existing repository's default branch is not `main`. Re-running
   it updates the two managed workflow files, so review any existing files at
   those paths before rerunning.

The GitHub Actions workflow uses the PAT secret directly; it does not use
Terraform state. The Terraform configuration under `bootstrap/github` remains
available for a separate, local Terraform-based bootstrap.

   The copied CI workflow skips Terraform validation until `.tf` files are added.
   The copied CD workflow requires Azure OIDC credentials and remote state, so it
   cannot successfully plan or apply until Azure access is configured.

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
