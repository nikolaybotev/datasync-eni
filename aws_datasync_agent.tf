# DataSync Agent
resource "aws_datasync_agent" "main" {
  ip_address = var.datasync_agent_ip
  name       = "datasync-agent-${var.environment}"
}
