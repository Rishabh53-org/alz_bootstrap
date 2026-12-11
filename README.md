# GitHub repository and pipeline YAML bootstrap

The manually dispatched workflow creates or updates one or more GitHub
repositories and copies only the YAML files configured in
[`bootstrap/github/repositories.tfvars.json`](./bootstrap/github/repositories.tfvars.json).
It does not copy Terraform source files into the new repositories and does not
deploy Azure resources.

## Configure repositories and files

Edit `bootstrap/github/repositories.tfvars.json`:

- Each key under `repositories` is a GitHub repository name.
- `visibility` sets that repository's visibility.
- Each entry under `files` maps the destination path in the new repo to a
  source file in this repo.
- `template_variables` supplies values for `${...}` placeholders in source
  files processed by Terraform `templatefile`.

The example is set up to copy the Azure DevOps `ci.yaml` and `cd.yaml` callers
from `alz-accelerator-test/output/bootstrap/v7.3.2/alz/azuredevops/pipelines/terraform/main`.
It writes them to `pipelines/ci.yaml` and `pipelines/cd.yaml` in
`alz-mg-policy`. Add more repository entries to create several repos in one
run; choose destination file names and paths in each entry.

The copied Azure DevOps pipeline files reference reusable pipeline templates
using `project_or_organization_name`, `repository_name_templates`,
`ci_template_path`, and `cd_template_path`. Set these to the actual Azure
DevOps project, template repository, and template paths. This workflow copies
only the files listed in `files`; it does not copy the referenced reusable
templates or any Terraform source. The target repositories need their own
Terraform configuration before those pipelines can successfully validate or
deploy Terraform.

The source files and `repositories.tfvars.json` must be committed to this
repository before running the workflow. The tfvars file contains configuration
only; do not put credentials in it.

## Run from GitHub

1. Add the PAT **value** as the `ORG_BOOTSTRAP_PAT` Actions secret. Its
   displayed name is only a label. The token must have organization approval
   and permissions to create repositories and write repository contents.
2. Push the updated workflow, Terraform root, source YAML files, and
   `repositories.tfvars.json` to `main`.
3. Go to **Actions → Create repositories and copy pipeline YAML → Run
   workflow**. Leave `confirm_apply` off to review the plan.
4. Run it again with `confirm_apply` enabled to create/update all configured
   repositories and copy the YAML files.

Existing target repositories must use `main` as their default branch. The
workflow imports existing repositories and configured files into temporary
Terraform state before planning, so repeated runs can update those files.
Terraform state is not persisted between runs.
