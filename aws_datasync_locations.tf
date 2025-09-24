# DataSync GCS Location
resource "aws_datasync_location_object_storage" "gcs_source" {
  agent_arns      = [aws_datasync_agent.main.arn]
  bucket_name     = google_storage_bucket.datasync_source.name
  server_hostname = "storage.googleapis.com"
  server_port     = 443
  server_protocol = "HTTPS"

  access_key = google_storage_hmac_key.datasync_gcs.access_id
  secret_key = google_storage_hmac_key.datasync_gcs.secret

  tags = {
    Name        = "GCS Source Location"
    Environment = var.environment
  }
}

# DataSync S3 Location
resource "aws_datasync_location_s3" "s3_destination" {
  s3_bucket_arn = aws_s3_bucket.datasync_destination.arn
  subdirectory  = "/"

  s3_config {
    bucket_access_role_arn = aws_iam_role.datasync_s3_role.arn
  }

  tags = {
    Name        = "S3 Destination Location"
    Environment = var.environment
  }
}

# IAM Role for DataSync S3 access
resource "aws_iam_role" "datasync_s3_role" {
  name = "datasync-s3-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "datasync.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "DataSync S3 Role"
    Environment = var.environment
  }
}

# IAM Policy for DataSync S3 access
resource "aws_iam_role_policy" "datasync_s3_policy" {
  name = "datasync-s3-policy-${var.environment}"
  role = aws_iam_role.datasync_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:GetObject",
          "s3:GetObjectTagging",
          "s3:PutObject",
          "s3:PutObjectTagging",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ]
        Resource = [
          aws_s3_bucket.datasync_destination.arn,
          "${aws_s3_bucket.datasync_destination.arn}/*"
        ]
      }
    ]
  })
}
