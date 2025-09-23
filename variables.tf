# GCP Configuration
variable "gcp_project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

# AWS Configuration
variable "aws_region" {
  description = "The AWS region"
  type        = string
  default     = "us-east-1"
}

# Bucket Configuration
variable "gcs_bucket_name" {
  description = "Name of the GCS bucket for DataSync source"
  type        = string
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for DataSync destination"
  type        = string
}

# DataSync Configuration
variable "datasync_agent_ip" {
  description = "IP address of the DataSync agent"
  type        = string
}

# Environment
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}
