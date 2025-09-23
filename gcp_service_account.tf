# GCS Service Account for HMAC access
resource "google_service_account" "datasync_gcs" {
  account_id   = "datasync-gcs-sa"
  display_name = "DataSync GCS Service Account"
  description  = "Service account for DataSync to access GCS bucket via HMAC"
}

# Grant the service account access to the bucket
resource "google_storage_bucket_iam_member" "datasync_gcs_bucket_access" {
  bucket = google_storage_bucket.datasync_source.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.datasync_gcs.email}"
}

# HMAC Key for the service account
resource "google_storage_hmac_key" "datasync_gcs" {
  service_account_email = google_service_account.datasync_gcs.email
}
