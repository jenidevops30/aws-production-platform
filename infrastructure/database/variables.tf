variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name identifier"
  type        = string
  default     = "devops-portfolio"
}

variable "environment" {
  description = "Environment name (e.g., lab, staging, prod)"
  type        = string
  default     = "lab"
}

variable "vpc_id" {
  description = "VPC ID where the database and security groups reside"
  type        = string
}

variable "db_subnet_ids" {
  description = "List of private database subnet IDs across multiple Availability Zones"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security Group ID of the EC2 application fleet permitted to connect to MariaDB"
  type        = string
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "portfolio"
}

variable "db_username" {
  description = "Master username for database"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Master password for database"
  type        = string
  sensitive   = true
  default     = "DevOpsPlatform2026Lab!"
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Allocated storage size in gigabytes"
  type        = number
  default     = 20
}

variable "backup_retention_period" {
  description = "The days to retain backups for"
  type        = number
  default     = 7
}
