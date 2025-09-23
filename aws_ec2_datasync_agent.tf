# Data source for the latest DataSync agent AMI from SSM Parameter Store
data "aws_ssm_parameter" "datasync_agent_ami" {
  name = "/aws/service/datasync/ami"
}

# IAM role for DataSync agent EC2 instance
resource "aws_iam_role" "datasync_agent_role" {
  name = "datasync-agent-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "datasync-agent-role-${var.environment}"
    Environment = var.environment
  }
}

# IAM policy for DataSync agent
resource "aws_iam_role_policy" "datasync_agent_policy" {
  name = "datasync-agent-policy-${var.environment}"
  role = aws_iam_role.datasync_agent_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "datasync:*",
          "s3:GetBucketLocation",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ]
        Resource = "*"
      }
    ]
  })
}

# Instance profile for DataSync agent
resource "aws_iam_instance_profile" "datasync_agent_profile" {
  name = "datasync-agent-profile-${var.environment}"
  role = aws_iam_role.datasync_agent_role.name

  tags = {
    Name        = "datasync-agent-profile-${var.environment}"
    Environment = var.environment
  }
}

# EC2 Instance for DataSync Agent
resource "aws_instance" "datasync_agent" {
  ami                    = data.aws_ssm_parameter.datasync_agent_ami.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.datasync_agent.id]
  iam_instance_profile   = aws_iam_instance_profile.datasync_agent_profile.name

  # Add key pair if provided
  key_name = var.key_pair_name

  tags = {
    Name        = "datasync-agent-${var.environment}"
    Environment = var.environment
    Type        = "datasync-agent"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Elastic IP for the DataSync agent (optional, for stable IP)
resource "aws_eip" "datasync_agent" {
  count    = var.key_pair_name != null ? 1 : 0
  instance = aws_instance.datasync_agent.id
  domain   = "vpc"

  tags = {
    Name        = "datasync-agent-eip-${var.environment}"
    Environment = var.environment
  }

  depends_on = [aws_internet_gateway.datasync_igw]
}

# NAT Gateway for private subnet internet access (optional)
resource "aws_eip" "nat" {
  count  = var.key_pair_name != null ? 1 : 0
  domain = "vpc"

  tags = {
    Name        = "datasync-nat-eip-${var.environment}"
    Environment = var.environment
  }

  depends_on = [aws_internet_gateway.datasync_igw]
}

resource "aws_nat_gateway" "datasync" {
  count         = var.key_pair_name != null ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public.id

  tags = {
    Name        = "datasync-nat-gateway-${var.environment}"
    Environment = var.environment
  }

  depends_on = [aws_internet_gateway.datasync_igw]
}

# Update private route table to use NAT Gateway
resource "aws_route" "private_nat" {
  count                  = var.key_pair_name != null ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.datasync[0].id
}
