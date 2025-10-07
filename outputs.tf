# 📤 Outputs principales de la infraestructura

# 🌐 Networking Outputs
output "vpc_id" {
  description = "ID de la VPC"
  value       = module.networking.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  value       = module.networking.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs de las subnets públicas"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs de las subnets privadas"
  value       = module.networking.private_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs de las subnets de base de datos"
  value       = module.networking.database_subnet_ids
}

output "internet_gateway_id" {
  description = "ID del Internet Gateway"
  value       = module.networking.internet_gateway_id
}

output "nat_gateway_ids" {
  description = "IDs de los NAT Gateways"
  value       = module.networking.nat_gateway_ids
}

# 🔐 Security Outputs
output "alb_security_group_id" {
  description = "ID del Security Group del ALB"
  value       = module.security.alb_security_group_id
}

output "ec2_security_group_id" {
  description = "ID del Security Group de EC2"
  value       = module.security.ec2_security_group_id
}

output "rds_security_group_id" {
  description = "ID del Security Group de RDS"
  value       = module.security.rds_security_group_id
}

output "iam_instance_profile_name" {
  description = "Nombre del IAM Instance Profile"
  value       = module.security.iam_instance_profile_name
}

output "kms_key_id" {
  description = "ID de la KMS Key"
  value       = module.security.kms_key_id
}

# 💻 Compute Outputs
output "application_load_balancer_dns" {
  description = "DNS name del Application Load Balancer"
  value       = module.compute.alb_dns_name
}

output "application_load_balancer_zone_id" {
  description = "Zone ID del Application Load Balancer"
  value       = module.compute.alb_zone_id
}

output "application_load_balancer_arn" {
  description = "ARN del Application Load Balancer"
  value       = module.compute.alb_arn
}

output "autoscaling_group_name" {
  description = "Nombre del Auto Scaling Group"
  value       = module.compute.autoscaling_group_name
}

output "autoscaling_group_arn" {
  description = "ARN del Auto Scaling Group"
  value       = module.compute.autoscaling_group_arn
}

output "launch_template_id" {
  description = "ID del Launch Template"
  value       = module.compute.launch_template_id
}

# 🗄️ Database Outputs
output "rds_endpoint" {
  description = "Endpoint de la base de datos RDS"
  value       = module.database.rds_endpoint
  sensitive   = true
}

output "rds_port" {
  description = "Puerto de la base de datos RDS"
  value       = module.database.rds_port
}

output "rds_database_name" {
  description = "Nombre de la base de datos"
  value       = module.database.database_name
}

output "rds_username" {
  description = "Username de la base de datos"
  value       = module.database.username
  sensitive   = true
}

output "rds_parameter_group_name" {
  description = "Nombre del Parameter Group de RDS"
  value       = module.database.parameter_group_name
}

output "rds_subnet_group_name" {
  description = "Nombre del Subnet Group de RDS"
  value       = module.database.subnet_group_name
}

# 📊 Monitoring Outputs
output "cloudwatch_log_group_name" {
  description = "Nombre del CloudWatch Log Group"
  value       = module.monitoring.log_group_name
}

output "sns_topic_arn" {
  description = "ARN del SNS Topic para alertas"
  value       = module.monitoring.sns_topic_arn
}

output "cloudwatch_dashboard_url" {
  description = "URL del CloudWatch Dashboard"
  value       = module.monitoring.dashboard_url
}

# 💾 Storage Outputs
output "s3_bucket_name" {
  description = "Nombre del bucket S3 para aplicación"
  value       = module.storage.s3_bucket_name
}

output "s3_bucket_arn" {
  description = "ARN del bucket S3"
  value       = module.storage.s3_bucket_arn
}

# 🔗 Application URLs
output "application_url" {
  description = "URL principal de la aplicación"
  value       = var.ssl_certificate_arn != "" ? "https://${module.compute.alb_dns_name}" : "http://${module.compute.alb_dns_name}"
}

output "health_check_url" {
  description = "URL del health check"
  value       = "${var.ssl_certificate_arn != "" ? "https" : "http"}://${module.compute.alb_dns_name}${var.health_check_path}"
}

# 📋 Environment Info
output "environment_info" {
  description = "Información del ambiente"
  value = {
    environment     = var.environment
    project_name    = var.project_name
    aws_region      = var.aws_region
    instance_type   = var.instance_type
    min_size        = var.min_size
    max_size        = var.max_size
    desired_capacity = var.desired_capacity
  }
}

# 🔧 Connection Info
output "connection_info" {
  description = "Información de conexión"
  value = {
    application_url = var.ssl_certificate_arn != "" ? "https://${module.compute.alb_dns_name}" : "http://${module.compute.alb_dns_name}"
    health_check   = "${var.ssl_certificate_arn != "" ? "https" : "http"}://${module.compute.alb_dns_name}${var.health_check_path}"
    database_host  = module.database.rds_endpoint
    database_port  = module.database.rds_port
  }
  sensitive = true
}

# 📊 Resource Counts
output "resource_summary" {
  description = "Resumen de recursos creados"
  value = {
    vpc_count                = 1
    public_subnets_count     = length(var.public_subnet_cidrs)
    private_subnets_count    = length(var.private_subnet_cidrs)
    database_subnets_count   = length(var.database_subnet_cidrs)
    security_groups_count    = 3  # ALB, EC2, RDS
    ec2_min_instances        = var.min_size
    ec2_max_instances        = var.max_size
    ec2_desired_instances    = var.desired_capacity
    rds_instances_count      = 1
    s3_buckets_count         = 1
    cloudwatch_log_groups    = 1
  }
}