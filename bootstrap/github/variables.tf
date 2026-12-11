variable "github_owner" {
  description = "GitHub organization that owns the repositories."
  type        = string
}

variable "repositories" {
  description = "Repositories to create or update, with destination paths mapped to source YAML files."
  type = map(object({
    visibility = optional(string, "private")
    files = map(object({
      source             = string
      template_variables = optional(map(string), {})
    }))
  }))

  validation {
    condition     = length(var.repositories) > 0
    error_message = "Define at least one repository in repositories.tfvars.json."
  }

  validation {
    condition     = alltrue([for name in keys(var.repositories) : length(name) <= 100 && can(regex("^[A-Za-z0-9._-]+$", name))])
    error_message = "Repository names must be 1-100 characters and contain only letters, numbers, periods, underscores, or hyphens."
  }

  validation {
    condition     = alltrue([for repository in values(var.repositories) : length(repository.files) > 0])
    error_message = "Each configured repository must contain at least one file."
  }

  validation {
    condition     = alltrue([for repository in values(var.repositories) : contains(["private", "public", "internal"], repository.visibility)])
    error_message = "Repository visibility must be private, public, or internal."
  }
}

variable "workflow_template_repository" {
  description = "Repository that hosts the shared GitHub Actions reusable workflows."
  type        = string
}

variable "workflow_template_files" {
  description = "Reusable GitHub Actions workflow files to publish to the shared template repository."
  type = map(object({
    source             = string
    template_variables = optional(map(string), {})
  }))

  validation {
    condition     = length(var.workflow_template_files) > 0
    error_message = "Configure at least one reusable workflow file."
  }
}
