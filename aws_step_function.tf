# IAM Role for Step Function
resource "aws_iam_role" "step_function_role" {
  name = "step-function-datasync-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "Step Function DataSync Role"
    Environment = var.environment
  }
}

# IAM Policy for Step Function to start DataSync tasks
resource "aws_iam_role_policy" "step_function_datasync_policy" {
  name = "step-function-datasync-policy-${var.environment}"
  role = aws_iam_role.step_function_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "datasync:StartTaskExecution"
        ]
        Resource = aws_datasync_task.gcs_to_s3.arn
      },
      {
        Effect = "Allow"
        Action = [
          "datasync:DescribeTaskExecution"
        ]
        Resource = "${aws_datasync_task.gcs_to_s3.arn}/execution/*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeNetworkInterfaces"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogDelivery",
          "logs:CreateLogStream",
          "logs:GetLogDelivery",
          "logs:UpdateLogDelivery",
          "logs:DeleteLogDelivery",
          "logs:ListLogDeliveries",
          "logs:PutLogEvents",
          "logs:PutResourcePolicy",
          "logs:DescribeResourcePolicies",
          "logs:DescribeLogGroups"
        ]
        Resource = "*"
      }
    ]
  })
}

# CloudWatch Log Group for Step Function
resource "aws_cloudwatch_log_group" "step_function_logs" {
  name              = "/aws/stepfunctions/datasync-workflow-${var.environment}"
  retention_in_days = 14

  tags = {
    Name        = "Step Function DataSync Logs"
    Environment = var.environment
  }
}

# Step Function Definition
resource "aws_sfn_state_machine" "datasync_workflow" {
  name     = "datasync-workflow-${var.environment}"
  role_arn = aws_iam_role.step_function_role.arn

  definition = jsonencode({
    Comment = "DataSync workflow to transfer data from GCS to S3"
    StartAt = "StartDataSyncTask"
    States = {
      StartDataSyncTask = {
        Type     = "Task"
        Resource = "arn:aws:states:::aws-sdk:datasync:startTaskExecution"
        Parameters = {
          TaskArn = aws_datasync_task.gcs_to_s3.arn
        }
        Next = "CheckDataSyncTask"
        Retry = [
          {
            ErrorEquals     = ["States.TaskFailed"]
            IntervalSeconds = 30
            MaxAttempts     = 3
            BackoffRate     = 2.0
          }
        ]
        Catch = [
          {
            ErrorEquals = ["States.ALL"]
            Next        = "TaskFailed"
            ResultPath  = "$.error"
          }
        ]
      }
      CheckDataSyncTask = {
        Type     = "Task"
        Resource = "arn:aws:states:::aws-sdk:datasync:describeTaskExecution"
        Parameters = {
          "TaskExecutionArn.$" = "$.TaskExecutionArn"
        }
        Next = "CheckTaskStatus"
        Retry = [
          {
            ErrorEquals     = ["States.TaskFailed"]
            IntervalSeconds = 5
            MaxAttempts     = 3
            BackoffRate     = 1.5
          }
        ]
        Catch = [
          {
            ErrorEquals = ["States.ALL"]
            Next        = "TaskFailed"
            ResultPath  = "$.error"
          }
        ]
      }
      CheckTaskStatus = {
        Type = "Choice"
        Choices = [
          {
            Variable = "$.Status"
            StringEquals = "SUCCESS"
            Next = "TaskCompleted"
          },
          {
            Variable = "$.Status"
            StringEquals = "ERROR"
            Next = "TaskFailed"
          }
        ]
        Default = "WaitBeforeCheck"
      }
      WaitBeforeCheck = {
        Type = "Wait"
        Seconds = 5
        Next = "CheckDataSyncTask"
      }
      TaskCompleted = {
        Type = "Succeed"
        Comment = "DataSync task completed successfully"
      }
      TaskFailed = {
        Type  = "Fail"
        Cause = "DataSync task execution failed"
      }
    }
  })

  logging_configuration {
    log_destination        = "${aws_cloudwatch_log_group.step_function_logs.arn}:*"
    include_execution_data = true
    level                  = "ERROR"
  }

  tags = {
    Name        = "DataSync Workflow"
    Environment = var.environment
  }
}
