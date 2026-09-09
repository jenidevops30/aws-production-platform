locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "Jeni"
  }
}

# -------------------------------------------------------------
# Multi-AZ DB Subnet Group (Isolated Private DB Subnets)
# -------------------------------------------------------------
resource "aws_db_subnet_group" "mariadb" {
  name        = "${local.name_prefix}-db-subnet-group"
  description = "Database subnet group spanning isolated private subnets across 2 AZs"
  subnet_ids  = var.db_subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-db-subnet-group"
      Tier = "database"
    }
  )
}

# -------------------------------------------------------------
# Database Security Group (Layered Defense - Ingress from App SG Only)
# -------------------------------------------------------------
resource "aws_security_group" "db" {
  name        = "${local.name_prefix}-db-sg"
  description = "Controls database traffic: allows TCP 3306 strictly from EC2 application fleet"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MariaDB ingress exclusively from EC2 application security group"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-db-sg"
      Tier = "database"
    }
  )
}

# -------------------------------------------------------------
# RDS MariaDB Parameter Group
# -------------------------------------------------------------
resource "aws_db_parameter_group" "mariadb" {
  name   = "${local.name_prefix}-mariadb-params"
  family = "mariadb10.11"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-mariadb-params"
    }
  )
}

# -------------------------------------------------------------
# RDS MariaDB Instance
# -------------------------------------------------------------
resource "aws_db_instance" "mariadb" {
  identifier = "${local.name_prefix}-mariadb"

  engine         = "mariadb"
  engine_version = "10.11"
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 3306

  db_subnet_group_name   = aws_db_subnet_group.mariadb.name
  vpc_security_group_ids = [aws_security_group.db.id]
  parameter_group_name   = aws_db_parameter_group.mariadb.name

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "Sun:04:30-Sun:05:30"

  auto_minor_version_upgrade = true
  skip_final_snapshot        = true
  deletion_protection        = false

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-mariadb"
      Tier = "database"
    }
  )
}
