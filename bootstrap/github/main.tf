resource "github_repository" "alz_mg_policy" {
  name                   = "alz-mg-policy"
  description            = "Azure Landing Zones management-group policy Terraform and workflows."
  visibility             = var.repository_visibility
  auto_init              = true
  has_issues             = true
  delete_branch_on_merge = true
}

resource "github_repository_environment" "production" {
  repository          = github_repository.alz_mg_policy.name
  environment         = "production"
  can_admins_bypass   = false
  prevent_self_review = true
}

resource "github_repository_file" "ci_workflow" {
  repository          = github_repository.alz_mg_policy.name
  branch              = "main"
  file                = ".github/workflows/ci.yml"
  content             = file("${path.module}/../../.github/workflow-templates/ci-template.yaml")
  commit_message      = "Add Terraform CI workflow"
  overwrite_on_create = true
}

resource "github_repository_file" "cd_workflow" {
  repository          = github_repository.alz_mg_policy.name
  branch              = "main"
  file                = ".github/workflows/cd.yml"
  content             = file("${path.module}/../../.github/workflow-templates/cd-template.yaml")
  commit_message      = "Add Terraform CD workflow"
  overwrite_on_create = true
}
