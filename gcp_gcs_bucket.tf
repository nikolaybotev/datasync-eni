# GCS Bucket
resource "google_storage_bucket" "datasync_source" {
  name          = var.gcs_bucket_name
  location      = var.gcp_region
  force_destroy = true

  uniform_bucket_level_access = true

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }
}
