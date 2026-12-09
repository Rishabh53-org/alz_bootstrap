variable "github_owner" {
  description = "GitHub organization that owns the repositories."
  type        = string
}

variable "repository_name" {
  description = "Name of the management repository to create or update."
  type        = string
  default     = "alz-mg-policy"

  validation {
    condition     = length(var.repository_name) >= 1 && length(var.repository_name) <= 100 && can(regex("^[A-Za-z0-9._-]+$", var.repository_name))
    error_message = "repository_name must be 1-100 characters and contain only letters, numbers, periods, underscores, or hyphens."
  }
}

variable "repository_visibility" {
  description = "Visibility for a newly created management repository."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public"], var.repository_visibility)
    error_message = "repository_visibility must be either private or public."
  }
}
