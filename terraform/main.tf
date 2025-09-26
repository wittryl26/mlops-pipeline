# Terraform main configuration for GKE, Cloud SQL, and GCS

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# GCS Buckets
resource "google_storage_bucket" "raw_data" {
  name     = "${var.project_id}-raw-data"
  location = var.region
}

resource "google_storage_bucket" "processed_data" {
  name     = "${var.project_id}-processed-data"
  location = var.region
}

# GKE Cluster
resource "google_container_cluster" "primary" {
  name     = "ml-gke-cluster"
  location = var.region
  initial_node_count = 1
  remove_default_node_pool = true
  min_master_version = "latest"
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "primary-node-pool"
  cluster    = google_container_cluster.primary.name
  location   = var.region
  node_count = 2
  node_config {
    machine_type = "e2-standard-4"
    disk_size_gb = 50  # Lowered from default 100GB to 50GB to fit quota
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}

# Cloud SQL (Postgres example)
resource "google_sql_database_instance" "main" {
  name             = "ml-cloudsql-instance"
  database_version = "POSTGRES_14"
  region           = var.region
  settings {
    tier = "db-custom-1-3840"
  }
}

resource "google_sql_user" "users" {
  name     = "mluser"
  instance = google_sql_database_instance.main.name
  password = var.db_password
}

# Vertex AI (example: enable API)
resource "google_project_service" "vertex_ai" {
  project = var.project_id
  service = "aiplatform.googleapis.com"
}
