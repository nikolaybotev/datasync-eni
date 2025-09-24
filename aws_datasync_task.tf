# CloudWatch Log Group for DataSync Task
resource "aws_cloudwatch_log_group" "datasync_task_logs" {
  name              = "/aws/datasync/task/gcs-to-s3-${var.environment}"
  retention_in_days = 7

  tags = {
    Name        = "DataSync Task Logs"
    Environment = var.environment
  }
}

# DataSync Task
resource "aws_datasync_task" "gcs_to_s3" {
  destination_location_arn = aws_datasync_location_s3.s3_destination.arn
  source_location_arn      = aws_datasync_location_object_storage.gcs_source.arn
  name                     = "gcs-to-s3-${var.environment}"
  cloudwatch_log_group_arn = aws_cloudwatch_log_group.datasync_task_logs.arn

  options {
    bytes_per_second       = -1
    log_level              = "TRANSFER"
    overwrite_mode         = "ALWAYS"
    posix_permissions      = "NONE"
    preserve_deleted_files = "PRESERVE"
    preserve_devices       = "NONE"
    uid                    = "NONE"
    gid                    = "NONE"
    task_queueing          = "ENABLED"
    transfer_mode          = "CHANGED"
    verify_mode            = "ONLY_FILES_TRANSFERRED"
    atime                  = "BEST_EFFORT"
    mtime                  = "PRESERVE"
    object_tags            = "NONE"
  }

  tags = {
    Name        = "GCS to S3 DataSync Task"
    Environment = var.environment
  }
}
