output "repository_url" {
  value = google_sourcerepo_repository.repo.url
}

output "artifact_registry_url" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.backend_repo.repository_id}"
}

output "db_connection_name" {
  value = google_sql_database_instance.postgres.connection_name
}

output "backend_url" {
  value = google_cloud_run_v2_service.backend.uri
}
