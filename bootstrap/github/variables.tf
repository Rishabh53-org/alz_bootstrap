variable "github_owner" {
  description = "GitHub organization that owns the repositories."
  type        = string
}

variable "repository_visibility" {
  description = "Visibility for the new alz-mg-policy repository."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public"], var.repository_visibility)
    error_message = "repository_visibility must be either private or public."
  }
}
