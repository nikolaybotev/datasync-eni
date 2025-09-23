# Terraform configuration for DataSync GCS to S3 migration

This Terraform project creates the following resources:

## GCP Resources
- **GCS Bucket**: Source bucket for DataSync
- **GCS Service Account**: Service account for HMAC authentication
- **HMAC Key**: Authentication key for storage.googleapis.com

## AWS Resources
- **VPC**: Custom VPC with public and private subnets
- **Security Group**: Security group with appropriate ingress/egress rules for DataSync agent
- **VPC Endpoints**: Interface endpoint for DataSync and Gateway endpoint for S3
- **EC2 Instance**: DataSync agent instance using the official AWS DataSync agent AMI
- **S3 Bucket**: Destination bucket for DataSync
- **DataSync Agent**: Agent for data transfer (can use existing IP or EC2 instance)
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
   - S3 service permissions
   - Optional: AWS key pair for SSH access to EC2 instance

3. **DataSync Agent Options**:
   - **Option A**: Use existing DataSync agent (provide IP address)
   - **Option B**: Let Terraform create EC2 instance with DataSync agent (recommended)

## Usage

1. **Configure Variables**:
   Create a `terraform.tfvars` file with your specific values:
   ```hcl
   # GCP Configuration
   gcp_project_id     = "your-gcp-project-id"
   gcp_region         = "us-central1"
   
   # AWS Configuration
   aws_region         = "us-east-1"
   
   # Bucket Names (must be globally unique)
   gcs_bucket_name    = "your-datasync-source-bucket"
   s3_bucket_name     = "your-datasync-destination-bucket"
   
   # DataSync Agent Configuration
   datasync_agent_ip  = null  # Leave null to use EC2 instance (recommended)
   
   # VPC Configuration
   vpc_cidr           = "10.0.0.0/16"
   public_subnet_cidr = "10.0.1.0/24"
   private_subnet_cidr = "10.0.2.0/24"
   
   # EC2 Configuration
   instance_type      = "t3.medium"
   key_pair_name      = "your-key-pair"  # Optional for SSH access
   
   # Environment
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
- The EC2 instance uses the official AWS DataSync agent AMI with pre-installed software
- VPC endpoints ensure secure communication between DataSync and AWS services
- If using an existing DataSync agent, set `datasync_agent_ip` to the agent's IP address

## Security Considerations

- HMAC keys are sensitive and should be stored securely
- IAM roles follow least privilege principle
- S3 bucket has versioning and encryption enabled
- GCS bucket has uniform bucket-level access enabled
- EC2 instance is deployed in private subnet with minimal security group rules
- VPC endpoints provide secure, private connectivity to AWS services
- SSH access is restricted to the security group (port 22)
- DataSync agent communication is restricted to VPC CIDR block
