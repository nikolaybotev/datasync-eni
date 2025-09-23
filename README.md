# Terraform configuration for DataSync GCS to S3 migration

This Terraform project creates the following resources:

## GCP Resources
- **GCS Bucket**: Source bucket for DataSync
- **GCS Service Account**: Service account for HMAC authentication
- **HMAC Key**: Authentication key for storage.googleapis.com

## AWS Resources
- **S3 Bucket**: Destination bucket for DataSync
- **DataSync Agent**: Agent for data transfer
- **DataSync Locations**: Source (GCS) and destination (S3) locations
- **DataSync Task**: BASIC mode task without schedule
- **Step Function**: Workflow to start DataSync task execution

## Prerequisites

1. **GCP Setup**:
   - GCP project with billing enabled
   - Google Cloud Storage API enabled
   - Service account with appropriate permissions

2. **AWS Setup**:
   - AWS account with appropriate permissions
   - DataSync agent deployed and accessible
   - S3 service permissions

3. **DataSync Agent**:
   - Deploy AWS DataSync agent on-premises or EC2
   - Note the agent's IP address for configuration

## Usage

1. **Configure Variables**:
   Create a `terraform.tfvars` file with your specific values:
   ```hcl
   gcp_project_id     = "your-gcp-project-id"
   gcp_region         = "us-central1"
   aws_region         = "us-east-1"
   gcs_bucket_name    = "your-datasync-source-bucket"
   s3_bucket_name     = "your-datasync-destination-bucket"
   datasync_agent_ip  = "10.0.1.100"  # IP of your DataSync agent
   environment        = "dev"
   ```

2. **Initialize and Apply**:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. **Start DataSync Task**:
   Use the Step Function to start the DataSync task:
   ```bash
   aws stepfunctions start-execution \
     --state-machine-arn $(terraform output -raw step_function_arn) \
     --name "datasync-execution-$(date +%s)"
   ```

## Important Notes

- The DataSync task is configured in BASIC mode without a schedule
- HMAC keys are marked as sensitive in outputs
- The Step Function includes retry logic and error handling
- All resources are tagged with environment for easy identification
- The GCS bucket has lifecycle rules to delete objects after 30 days

## Security Considerations

- HMAC keys are sensitive and should be stored securely
- IAM roles follow least privilege principle
- S3 bucket has versioning and encryption enabled
- GCS bucket has uniform bucket-level access enabled
