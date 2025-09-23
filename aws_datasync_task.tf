# DataSync Task
resource "aws_datasync_task" "gcs_to_s3" {
  destination_location_arn = aws_datasync_location_s3.s3_destination.arn
  source_location_arn      = aws_datasync_location_object_storage.gcs_source.arn
  name                     = "gcs-to-s3-${var.environment}"

  options {
    bytes_per_second       = -1
    log_level              = "TRANSFER"
    overwrite_mode         = "ALWAYS"
    posix_permissions      = "PRESERVE"
    preserve_deleted_files = "PRESERVE"
    preserve_devices       = "NONE"
    task_queueing          = "ENABLED"
    transfer_mode          = "CHANGED"
    verify_mode            = "POINT_IN_TIME_CONSISTENT"
  }

  tags = {
    Name        = "GCS to S3 DataSync Task"
    Environment = var.environment
  }
}
