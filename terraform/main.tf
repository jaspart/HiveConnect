terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable necessary APIs
resource "google_project_service" "services" {
  for_each = toset([
    "run.googleapis.com",
    "sqladmin.googleapis.com",
    "artifactregistry.googleapis.com",
    "identitytoolkit.googleapis.com",
    "sourcerepo.googleapis.com",
    "iam.googleapis.com"
  ])
  service = each.key
  disable_on_destroy = false
}

# Cloud Source Repository
resource "google_sourcerepo_repository" "repo" {
  name       = "hiveconnect-repo"
  depends_on = [google_project_service.services]
}

# Artifact Registry for Docker images
resource "google_artifact_registry_repository" "backend_repo" {
  location      = var.region
  repository_id = "backend-images"
  format        = "DOCKER"
  depends_on    = [google_project_service.services]
}

# Cloud SQL (PostgreSQL)
resource "google_sql_database_instance" "postgres" {
  name             = "hiveconnect-db"
  database_version = "POSTGRES_15"
  region           = var.region
  settings {
    tier = "db-f1-micro" # Development tier
  }
  deletion_protection = false
  depends_on          = [google_project_service.services]
}

resource "google_sql_database" "database" {
  name     = "hiveconnect"
  instance = google_sql_database_instance.postgres.name
}

resource "google_sql_user" "db_user" {
  name     = "hiveuser"
  instance = google_sql_database_instance.postgres.name
  password = var.db_password
}

# Cloud Run Service
resource "google_cloud_run_v2_service" "backend" {
  name     = "hiveconnect-backend"
  location = var.region
  client   = "terraform"

  template {
    containers {
      image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.backend_repo.repository_id}/backend:latest"
      
      env {
        name  = "DATABASE_URL"
        value = "postgresql://${google_sql_user.db_user.name}:${var.db_password}@localhost/hiveconnect?host=/cloudsql/${google_sql_database_instance.postgres.connection_name}"
      }
      
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
    }
    
    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = [google_sql_database_instance.postgres.connection_name]
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  depends_on = [google_project_service.services]
}

# Allow public access to Cloud Run (Unauthenticated)
resource "google_cloud_run_v2_service_iam_member" "public_access" {
  name     = google_cloud_run_v2_service.backend.name
  location = google_cloud_run_v2_service.backend.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Identity Platform Config
resource "google_identity_platform_config" "config" {
  project    = var.project_id
  depends_on = [google_project_service.services]
}
