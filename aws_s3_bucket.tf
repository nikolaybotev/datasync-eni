# S3 Bucket
resource "aws_s3_bucket" "datasync_destination" {
  bucket = var.s3_bucket_name

  tags = {
    Name        = "DataSync Destination Bucket"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "datasync_destination" {
  bucket = aws_s3_bucket.datasync_destination.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "datasync_destination" {
  bucket = aws_s3_bucket.datasync_destination.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
