# DataSync Agent
resource "aws_datasync_agent" "main" {
  ip_address = var.datasync_agent_ip != null ? var.datasync_agent_ip : aws_instance.datasync_agent.private_ip
  name       = "datasync-agent-${var.environment}"
}
