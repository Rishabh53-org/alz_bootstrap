locals {
  shared_workflow_files = {
    for destination_path, file_definition in var.workflow_template_files :
    destination_path => templatefile(
      "${path.module}/../../${file_definition.source}",
      file_definition.template_variables
    )
  }

  pipeline_files = merge([
    for repository_name, repository in var.repositories : {
      for destination_path, file_definition in repository.files :
      "${repository_name}::${destination_path}" => {
        repository = repository_name
        path       = destination_path
        content    = templatefile("${path.module}/../../${file_definition.source}", file_definition.template_variables)
      }
    }
  ]...)
}

resource "github_repository" "target" {
  for_each = var.repositories

  name                   = each.key
  description            = each.key
  visibility             = each.value.visibility
  auto_init              = true
  has_issues             = true
  delete_branch_on_merge = true
}

resource "github_repository_file" "pipeline_files" {
  for_each = local.pipeline_files

  repository          = github_repository.target[each.value.repository].name
  branch              = "main"
  file                = each.value.path
  content             = each.value.content
  commit_message      = "Add ${each.value.path} [skip ci]"
  overwrite_on_create = true
}

resource "github_repository_file" "shared_workflows" {
  for_each = local.shared_workflow_files

  repository          = var.workflow_template_repository
  branch              = "main"
  file                = each.key
  content             = each.value
  commit_message      = "Add reusable GitHub Actions workflow [skip ci]"
  overwrite_on_create = true
}
