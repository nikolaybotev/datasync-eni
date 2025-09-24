# GCS Resources
output "gcs_bucket_name" {
  description = "Name of the GCS bucket"
  value       = google_storage_bucket.datasync_source.name
}

output "gcs_bucket_url" {
  description = "URL of the GCS bucket"
  value       = google_storage_bucket.datasync_source.url
}

output "gcs_service_account_email" {
  description = "Email of the GCS service account"
  value       = google_service_account.datasync_gcs.email
}

output "gcs_hmac_access_key" {
  description = "HMAC access key for GCS"
  value       = google_storage_hmac_key.datasync_gcs.access_id
  sensitive   = true
}

output "gcs_hmac_secret_key" {
  description = "HMAC secret key for GCS"
  value       = google_storage_hmac_key.datasync_gcs.secret
  sensitive   = true
}

# S3 Resources
output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.datasync_destination.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.datasync_destination.arn
}

# VPC Resources
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.datasync_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private.id
}

output "security_group_id" {
  description = "ID of the DataSync agent security group"
  value       = aws_security_group.datasync_agent.id
}

# EC2 Resources
output "datasync_agent_instance_id" {
  description = "ID of the DataSync agent EC2 instance"
  value       = aws_instance.datasync_agent.id
}

output "datasync_agent_private_ip" {
  description = "Private IP address of the DataSync agent EC2 instance"
  value       = aws_instance.datasync_agent.private_ip
}

# DataSync Resources
output "datasync_agent_arn" {
  description = "ARN of the DataSync agent"
  value       = aws_datasync_agent.main.arn
}

output "datasync_gcs_location_arn" {
  description = "ARN of the GCS DataSync location"
  value       = aws_datasync_location_object_storage.gcs_source.arn
}

output "datasync_s3_location_arn" {
  description = "ARN of the S3 DataSync location"
  value       = aws_datasync_location_s3.s3_destination.arn
}

output "datasync_task_arn" {
  description = "ARN of the DataSync task"
  value       = aws_datasync_task.gcs_to_s3.arn
}

output "datasync_task_log_group_arn" {
  description = "ARN of the CloudWatch log group for DataSync task"
  value       = aws_cloudwatch_log_group.datasync_task_logs.arn
}

# Step Function Resources
output "step_function_arn" {
  description = "ARN of the Step Function"
  value       = aws_sfn_state_machine.datasync_workflow.arn
}

output "step_function_name" {
  description = "Name of the Step Function"
  value       = aws_sfn_state_machine.datasync_workflow.name
}
