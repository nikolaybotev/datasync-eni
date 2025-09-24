# DataSync Agent
data "aws_network_interface" "datasync_agent" {
  id = tolist(aws_vpc_endpoint.datasync.network_interface_ids)[0]
}

resource "aws_datasync_agent" "main" {
  name       = "datasync-agent-${var.environment}"

  ip_address            = aws_instance.datasync_agent.public_ip
  security_group_arns   = [aws_security_group.datasync_agent.arn]
  subnet_arns           = [aws_subnet.private.arn]
  vpc_endpoint_id       = aws_vpc_endpoint.datasync.id
  private_link_endpoint = data.aws_network_interface.datasync_agent.private_ip

  tags = {
    Name        = "datasync-agent-${var.environment}"
    Environment = var.environment
  }
}
