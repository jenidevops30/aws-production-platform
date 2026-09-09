variable "aws_region" {
  description = "AWS region for observability resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "devops-portfolio"
}

variable "environment" {
  description = "Environment name (e.g., lab, staging, prod)"
  type        = string
  default     = "lab"
}

variable "asg_name" {
  description = "Name of the Auto Scaling Group to monitor"
  type        = string
  default     = "devops-portfolio-lab-asg"
}

variable "target_group_arn_suffix" {
  description = "Target Group ARN suffix for CloudWatch ALB metrics (e.g. targetgroup/devops-portfolio-lab-tg/18984d5e013b7916)"
  type        = string
}

variable "alb_arn_suffix" {
  description = "Application Load Balancer ARN suffix for CloudWatch ALB metrics (e.g. app/devops-portfolio-lab-alb/c990666014e7a783)"
  type        = string
}

variable "db_instance_id" {
  description = "RDS MariaDB instance identifier to monitor"
  type        = string
  default     = "devops-portfolio-lab-mariadb"
}

variable "alert_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
  default     = "admin@example.com"
}
