locals {
  bootstrap_files = {
    ".github/workflows/ci.yml"                    = file("${path.module}/../../.github/workflow-templates/ci-template.yaml")
    ".github/workflows/cd.yml"                    = file("${path.module}/../../.github/workflow-templates/cd-template.yaml")
    "terraform/identity/main.tf"                  = file("${path.module}/../azure-identity/main.tf")
    "terraform/identity/outputs.tf"               = file("${path.module}/../azure-identity/outputs.tf")
    "terraform/identity/terraform.tfvars.example" = file("${path.module}/../azure-identity/terraform.tfvars.example")
    "terraform/identity/variables.tf"             = file("${path.module}/../azure-identity/variables.tf")
    "terraform/identity/versions.tf"              = file("${path.module}/../azure-identity/versions.tf")
    "terraform/identity/README.md"                = file("${path.module}/../azure-identity/README.md")
  }
}

resource "github_repository" "target" {
  name                   = var.repository_name
  description            = "Azure Landing Zones management Terraform and GitHub Actions."
  visibility             = var.repository_visibility
  auto_init              = true
  has_issues             = true
  delete_branch_on_merge = true
}

resource "github_branch_default" "target" {
  repository = github_repository.target.name
  branch     = "main"
}

resource "github_repository_environment" "target" {
  for_each = toset(["identity-bootstrap", "production"])

  repository        = github_repository.target.name
  environment       = each.value
  can_admins_bypass = false
}

resource "github_repository_file" "bootstrap_files" {
  for_each = local.bootstrap_files

  depends_on = [github_branch_default.target]

  repository          = github_repository.target.name
  branch              = "main"
  file                = each.key
  content             = each.value
  commit_message      = "Add ALZ identity bootstrap files"
  overwrite_on_create = true
}
