output "repository_urls" {
  description = "URLs of the created or managed repositories."
  value       = { for name, repository in github_repository.target : name => repository.html_url }
}

output "copied_files" {
  description = "Repository and destination path for each copied pipeline file."
  value       = { for key, file in github_repository_file.pipeline_files : key => file.file }
}
