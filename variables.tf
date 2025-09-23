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
  description = "IP address of the DataSync agent (optional if using EC2 instance)"
  type        = string
  default     = null
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Availability zone for subnets"
  type        = string
  default     = null
}

# EC2 Configuration
variable "instance_type" {
  description = "EC2 instance type for DataSync agent"
  type        = string
  default     = "t3.medium"
}

variable "key_pair_name" {
  description = "Name of the AWS key pair for EC2 instance"
  type        = string
  default     = null
}

# Environment
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}
