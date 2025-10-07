# 🔐 Salidas del Módulo de Seguridad

# KMS Key
output "kms_key_id" {
  description = "ID de la KMS key"
  value       = var.enable_encryption ? aws_kms_key.main[0].id : null
}

output "kms_key_arn" {
  description = "ARN de la KMS key"
  value       = var.enable_encryption ? aws_kms_key.main[0].arn : null
}

output "kms_alias_name" {
  description = "Nombre del alias de la KMS key"
  value       = var.enable_encryption ? aws_kms_alias.main[0].name : null
}

# Security Groups
output "alb_security_group_id" {
  description = "ID del security group del ALB"
  value       = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  description = "ID del security group de EC2"
  value       = aws_security_group.ec2.id
}

output "rds_security_group_id" {
  description = "ID del security group de RDS"
  value       = aws_security_group.rds.id
}

# IAM
output "ec2_role_arn" {
  description = "ARN del rol IAM de EC2"
  value       = aws_iam_role.ec2_role.arn
}

output "ec2_role_name" {
  description = "Nombre del rol IAM de EC2"
  value       = aws_iam_role.ec2_role.name
}

output "ec2_instance_profile_name" {
  description = "Nombre del instance profile de EC2"
  value       = aws_iam_instance_profile.ec2_profile.name
}

output "ec2_instance_profile_arn" {
  description = "ARN del instance profile de EC2"
  value       = aws_iam_instance_profile.ec2_profile.arn
}

# Secrets Manager
output "db_password_secret_arn" {
  description = "ARN del secret de la password de la base de datos"
  value       = aws_secretsmanager_secret.db_password.arn
  sensitive   = true
}

output "db_password_secret_name" {
  description = "Nombre del secret de la password de la base de datos"
  value       = aws_secretsmanager_secret.db_password.name
}

output "app_secrets_arn" {
  description = "ARN del secret de la aplicación"
  value       = aws_secretsmanager_secret.app_secrets.arn
  sensitive   = true
}

output "app_secrets_name" {
  description = "Nombre del secret de la aplicación"
  value       = aws_secretsmanager_secret.app_secrets.name
}

# Security Groups Rules Summary
output "security_groups_summary" {
  description = "Resumen de los security groups creados"
  value = {
    alb = {
      id          = aws_security_group.alb.id
      name        = aws_security_group.alb.name
      description = aws_security_group.alb.description
      ingress_ports = ["80", "443"]
      egress_ports  = [tostring(var.application_port), "8081"]
    }
    ec2 = {
      id          = aws_security_group.ec2.id
      name        = aws_security_group.ec2.name
      description = aws_security_group.ec2.description
      ingress_ports = concat([tostring(var.application_port), "8081"], var.environment == "dev" ? ["22"] : [])
      egress_ports  = ["ALL"]
    }
    rds = {
      id          = aws_security_group.rds.id
      name        = aws_security_group.rds.name
      description = aws_security_group.rds.description
      ingress_ports = ["3306"]
      egress_ports  = []
    }
  }
}

# IAM Policies Summary
output "iam_policies_summary" {
  description = "Resumen de las políticas IAM creadas"
  value = {
    cloudwatch_logs = {
      name = aws_iam_policy.ec2_cloudwatch_policy.name
      arn  = aws_iam_policy.ec2_cloudwatch_policy.arn
    }
    cloudwatch_metrics = {
      name = aws_iam_policy.ec2_cloudwatch_metrics_policy.name
      arn  = aws_iam_policy.ec2_cloudwatch_metrics_policy.arn
    }
    s3_access = {
      name = aws_iam_policy.ec2_s3_policy.name
      arn  = aws_iam_policy.ec2_s3_policy.arn
    }
    secrets_manager = {
      name = aws_iam_policy.ec2_secrets_policy.name
      arn  = aws_iam_policy.ec2_secrets_policy.arn
    }
  }
}

# Encryption Status
output "encryption_status" {
  description = "Estado de la encriptación"
  value = {
    enabled    = var.enable_encryption
    kms_key_id = var.enable_encryption ? aws_kms_key.main[0].id : "disabled"
    services = {
      secrets_manager = var.enable_encryption ? "encrypted" : "default"
      s3             = var.enable_encryption ? "kms" : "aes256"
      rds            = var.enable_encryption ? "kms" : "disabled"
      cloudwatch     = var.enable_encryption ? "kms" : "default"
    }
  }
}

# Security Compliance Summary
output "security_compliance" {
  description = "Resumen de cumplimiento de seguridad"
  value = {
    principle_of_least_privilege = {
      status = "implemented"
      details = [
        "IAM roles con permisos mínimos necesarios",
        "Security groups con reglas específicas",
        "Acceso a secrets limitado por ARN"
      ]
    }
    encryption_at_rest = {
      status = var.enable_encryption ? "enabled" : "disabled"
      services = var.enable_encryption ? [
        "Secrets Manager",
        "CloudWatch Logs",
        "S3 Buckets"
      ] : []
    }
    network_segmentation = {
      status = "implemented"
      details = [
        "ALB solo acepta tráfico HTTP/HTTPS",
        "EC2 solo acepta tráfico desde ALB",
        "RDS solo acepta tráfico desde EC2",
        "SSH limitado a ambiente de desarrollo"
      ]
    }
    secrets_management = {
      status = "implemented"
      details = [
        "Passwords generadas automáticamente",
        "Secrets almacenados en AWS Secrets Manager",
        "Rotación de KMS keys habilitada",
        "Recovery window configurado por ambiente"
      ]
    }
    monitoring_logging = {
      status = "implemented"
      details = [
        "CloudWatch Logs configurado",
        "Métricas customizadas habilitadas",
        "SSM Session Manager para acceso seguro"
      ]
    }
  }
}