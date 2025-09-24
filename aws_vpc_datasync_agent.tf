# Data source to get available AZs
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC
resource "aws_vpc" "datasync_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "datasync-vpc-${var.environment}"
    Environment = var.environment
  }
}

# Internet Gateway
resource "aws_internet_gateway" "datasync_igw" {
  vpc_id = aws_vpc.datasync_vpc.id

  tags = {
    Name        = "datasync-igw-${var.environment}"
    Environment = var.environment
  }
}

# Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.datasync_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone != null ? var.availability_zone : data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name        = "datasync-public-subnet-${var.environment}"
    Environment = var.environment
    Type        = "public"
  }
}

# Private Subnet
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.datasync_vpc.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone != null ? var.availability_zone : data.aws_availability_zones.available.names[0]

  tags = {
    Name        = "datasync-private-subnet-${var.environment}"
    Environment = var.environment
    Type        = "private"
  }
}

# Route Table for Public Subnet
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.datasync_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.datasync_igw.id
  }

  tags = {
    Name        = "datasync-public-rt-${var.environment}"
    Environment = var.environment
  }
}

# Route Table Association for Public Subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Route Table for Private Subnet
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.datasync_vpc.id

  tags = {
    Name        = "datasync-private-rt-${var.environment}"
    Environment = var.environment
  }
}

# Route Table Association for Private Subnet
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Security Group for DataSync Agent
resource "aws_security_group" "datasync_agent" {
  name_prefix = "datasync-agent-${var.environment}-"
  vpc_id      = aws_vpc.datasync_vpc.id
  description = "Security group for DataSync agent EC2 instance"

  # SSH access from anywhere (for management)
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # DataSync agent communication
  ingress {
    description = "DataSync agent communication"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "DataSync agent communication"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    description = "DataSync agent internal ports"
    from_port   = 1024
    to_port     = 1064
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Allow all outbound traffic
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "datasync-agent-sg-${var.environment}"
    Environment = var.environment
  }
}

# VPC Endpoint for DataSync
resource "aws_vpc_endpoint" "datasync" {
  vpc_id            = aws_vpc.datasync_vpc.id
  service_name      = "com.amazonaws.${var.aws_region}.datasync"
  vpc_endpoint_type = "Interface"

  subnet_ids         = [aws_subnet.private.id]
  security_group_ids = [aws_security_group.datasync_agent.id]

  private_dns_enabled = true

  tags = {
    Name        = "datasync-endpoint-${var.environment}"
    Environment = var.environment
  }
}

# # VPC Endpoint for S3 (for DataSync to access S3)
# resource "aws_vpc_endpoint" "s3" {
#   vpc_id            = aws_vpc.datasync_vpc.id
#   service_name      = "com.amazonaws.${var.aws_region}.s3"
#   vpc_endpoint_type = "Gateway"

#   route_table_ids = [aws_route_table.private.id]

#   tags = {
#     Name        = "s3-endpoint-${var.environment}"
#     Environment = var.environment
#   }
# }
