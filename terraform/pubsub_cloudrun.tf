# Terraform config for Pub/Sub topic, subscription, and Cloud Run service

resource "google_pubsub_topic" "ml_pipeline_trigger" {
  name = "ml-pipeline-trigger"
}

resource "google_pubsub_subscription" "ml_pipeline_sub" {
  name  = "ml-pipeline-sub"
  topic = google_pubsub_topic.ml_pipeline_trigger.name
}

resource "google_cloud_run_service" "ml_pipeline" {
  name     = "ml-pipeline-service"
  location = var.region
  template {
    spec {
      containers {
        image = "gcr.io/${var.project_id}/ml-pipeline:latest"
        env {
          name  = "PUBSUB_TOPIC"
          value = google_pubsub_topic.ml_pipeline_trigger.name
        }
      }
    }
  }
  traffic {
    percent         = 100
    latest_revision = true
  }
}

resource "google_cloud_run_service_iam_member" "invoker" {
  service  = google_cloud_run_service.ml_pipeline.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Output the Cloud Run URL
output "cloud_run_url" {
  value = google_cloud_run_service.ml_pipeline.status[0].url
}
