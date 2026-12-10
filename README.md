# GitHub repository and Entra identity bootstrap

This repository contains two separate Terraform stages. The first uses the
GitHub provider only; it does not connect to Azure or need an Azure
subscription.

## Stage 1: create or update a management repository

The workflow at
[`.github/workflows/create-management-repository.yml`](./.github/workflows/create-management-repository.yml)
uses Terraform in [`bootstrap/github`](./bootstrap/github) to create a
repository (default `alz-mg-policy`) and upload:

- Terraform CI and CD workflows from [`.github/workflow-templates`](./.github/workflow-templates)
- The Entra application, service principal, and GitHub federation Terraform
  from [`bootstrap/azure-identity`](./bootstrap/azure-identity)

It creates the `identity-bootstrap` and `production` GitHub Actions
environments. If the selected repository or files already exist, the workflow
imports them into its temporary Terraform state before planning. It does not
run the full ALZ accelerator or copy/deploy management-group policies.

### Configure and run Stage 1

1. Add the **PAT value** as the `ORG_BOOTSTRAP_PAT` Actions secret in this
   repository. The PAT's display name (for example, “Azure Landing Zone”) is
   only a label. The token must be authorized by the organization and able to
   create/manage repositories, files, and Actions environments.
2. Push this workflow and its Terraform files to the default `main` branch.
3. In GitHub, open **Actions → Create management repository with Terraform →
   Run workflow**. Choose a repository name and visibility. Keep
   `confirm_apply` off for a plan-only run; review the plan in the run logs.
4. Run it again with `confirm_apply` on to apply. The selected repository can
   be an existing `alz-mg-policy`; existing managed resources are imported
   before the plan. Future repository names can be supplied the same way.

The repository-creation Terraform has no Azure provider, backend, or Azure
subscription variables. Its runner state is temporary; the workflow reconstructs
state by importing existing managed resources on each run.

## Stage 2: create the Entra service principal and federation

The generated [CD workflow template](./.github/workflow-templates/cd-template.yaml)
runs the copied Terraform from `terraform/identity` in the target repository.
It creates an Entra application, service principal, and federated identity
credential whose subject is
`repo:<owner>/<repository>:environment:production`. It does not create Azure
resources, assign Azure roles, or require an Azure subscription.

The workflow signs in with a separate **bootstrap** app registration and
service principal using a client secret. The bootstrap identity needs Entra
directory permission to create applications, service principals, and
federated credentials (for example, an appropriately approved Application
Administrator role). It needs no Azure subscription role for this
identity-only stage.

After the repository exists:

1. Ask the Entra administrator for the bootstrap app's client ID, tenant ID,
   and client secret. In the target repository's `identity-bootstrap`
   environment, add `AZURE_BOOTSTRAP_CLIENT_ID` and `AZURE_TENANT_ID` as
   variables, and add `AZURE_BOOTSTRAP_CLIENT_SECRET` as an environment
   secret. Never put the secret in a variable, workflow file, or commit.
2. Protect the `identity-bootstrap` environment with the desired reviewers.
3. Run **Actions → Create Entra service principal and GitHub federation** in
   the target repository. First run with `enable_apply` off and review the
   plan. Then run with `enable_apply` on to create the Entra objects. Applying
   requires the repository variable `ENABLE_IDENTITY_APPLY=true`.
4. Record the workflow output `application_client_id`. An Entra/Azure
   administrator must separately grant the resulting service principal the
   least-privilege Azure roles required for future management-group
   deployments. The generated `production` federation is intended for those
   later deployment workflows.

The client secret is only for the bootstrap identity. The Entra application
created by this workflow gets a separate `production` federated credential;
that credential does not require storing a client secret for the new app.

The identity workflow uses local Terraform state and is intended as a
one-time POC operation. It does not require `BOOTSTRAP_SUBSCRIPTION_ID`,
remote Azure state, or an Azure subscription. Do not rerun it after successful
creation unless you first configure durable state or import the existing Entra
objects.

## Scope and next stage

The repository created here contains the identity Terraform needed for this
POC. It does not yet copy or run the ALZ management-group policy Terraform
from `alz-accelerator-test`. That policy deployment is a later stage: it
requires the management code, durable Terraform state, an Azure subscription,
and appropriate management-group permissions. The copied ALZ accelerator
source in this repository is not invoked by either workflow.
