# GitHub Actions workflow bootstrap

The manually dispatched workflow creates or updates one or more GitHub
repositories and copies the files configured in
[`bootstrap/github/repositories.tfvars.json`](./bootstrap/github/repositories.tfvars.json).
Repository names, copied file names and source paths, and reusable workflow
settings are all configured there. The workflow does not copy Terraform source
files or deploy Azure resources.

## What gets copied

The example configures the `alz-mg-policy` repository with:

- `.github/workflows/ci.yaml` and `.github/workflows/cd.yaml` from the ALZ
  GitHub Actions caller workflows under
  `alz-accelerator-test/output/bootstrap/v7.3.2/alz/github/actions/terraform/main/workflows`.
- `.github/workflows/ci-template.yaml` and
  `.github/workflows/cd-template.yaml` in the shared repository named by
  `workflow_template_repository`, from the corresponding ALZ reusable
  workflows under `.../actions/terraform/templates/workflows`.

The caller workflows use the reusable workflows in the shared repository.
That shared repository must already exist and be accessible to GitHub Actions.
The PAT must have permission to write files to it and to every target
repository.

Add a key under `repositories` in the tfvars JSON to create another repo.
Within each repo, `files` maps the destination path to a source file path and,
when needed, `template_variables` supplies values for the source file's
Terraform `templatefile` placeholders.

These are real GitHub Actions workflows; the caller files are placed in
`.github/workflows/`. No Terraform source is copied, so the workflows cannot
successfully validate or deploy until Terraform configuration is added to the
target repository at the configured root module path.

## Run from GitHub

1. Update `workflow_template_repository`, source/template paths, and
   `template_variables` in
   [`repositories.tfvars.json`](./bootstrap/github/repositories.tfvars.json).
   Add any additional target repositories and file mappings there.
2. Add the PAT value as the `ORG_BOOTSTRAP_PAT` Actions secret. Its displayed
   name is only a label. The token must be organization-approved and able to
   create repositories and write contents to both the shared workflow repo
   and target repos.
3. Commit and push the config, Terraform root, workflow source files, and
   reusable workflow source files to `main`.
4. Open **Actions → Create repositories and copy GitHub Actions workflows → Run
   workflow**. Leave `confirm_apply` off to review the plan, then rerun with
   `confirm_apply` enabled to create/update the repos and files.

Existing target repositories must use `main` as their default branch. The
workflow imports existing repositories and configured files into temporary
Terraform state before planning, so repeated runs can update them. State is
not persisted between runs.
