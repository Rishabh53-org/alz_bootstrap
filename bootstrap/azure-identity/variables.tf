variable "tenant_id" {
  description = "Microsoft Entra tenant ID that will own the application."
  type        = string
}

variable "github_owner" {
  description = "GitHub organization that owns the deployment repository."
  type        = string
  default     = "Rishabh53-org"
}

variable "github_repository" {
  description = "GitHub repository that will use this federated identity."
  type        = string
  default     = "alz-mg-policy"
}

variable "github_environment" {
  description = "GitHub Actions environment named in the workflow's OIDC subject."
  type        = string
  default     = "production"
}
