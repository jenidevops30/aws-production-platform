output "db_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.mariadb.identifier
}

output "db_endpoint" {
  description = "Connection endpoint for MariaDB"
  value       = aws_db_instance.mariadb.endpoint
}

output "db_address" {
  description = "DNS hostname of the MariaDB instance"
  value       = aws_db_instance.mariadb.address
}

output "db_port" {
  description = "Port number on which MariaDB accepts connections"
  value       = aws_db_instance.mariadb.port
}

output "db_security_group_id" {
  description = "Security Group ID protecting the MariaDB tier"
  value       = aws_security_group.db.id
}

output "db_subnet_group_name" {
  description = "Database subnet group name"
  value       = aws_db_subnet_group.mariadb.name
}

output "db_name" {
  description = "Database name"
  value       = aws_db_instance.mariadb.db_name
}
