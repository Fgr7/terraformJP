# 🔐 Variables del Módulo de Seguridad

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.project_name))
    error_message = "El nombre del proyecto debe contener solo letras minúsculas, números y guiones, y no puede empezar o terminar con guión."
  }
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser 'dev', 'staging' o 'prod'."
  }
}

variable "vpc_id" {
  description = "ID de la VPC donde crear los recursos"
  type        = string
  
  validation {
    condition     = can(regex("^vpc-[a-z0-9]+$", var.vpc_id))
    error_message = "El VPC ID debe tener el formato 'vpc-xxxxxxxxx'."
  }
}

variable "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  type        = string
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "El CIDR block debe ser un CIDR válido (ej: 10.0.0.0/16)."
  }
}

variable "allowed_cidr_blocks" {
  description = "Lista de CIDR blocks permitidos para acceso externo"
  type        = list(string)
  default     = ["0.0.0.0/0"]
  
  validation {
    condition = alltrue([
      for cidr in var.allowed_cidr_blocks : can(cidrhost(cidr, 0))
    ])
    error_message = "Todos los CIDR blocks deben ser válidos."
  }
}

variable "application_port" {
  description = "Puerto donde corre la aplicación"
  type        = number
  default     = 8080
  
  validation {
    condition     = var.application_port >= 1024 && var.application_port <= 65535
    error_message = "El puerto de la aplicación debe estar entre 1024 y 65535."
  }
}

variable "enable_encryption" {
  description = "Habilitar encriptación KMS para servicios compatibles"
  type        = bool
  default     = true
}

variable "enable_ssh_access" {
  description = "Habilitar acceso SSH a instancias EC2 (solo en desarrollo)"
  type        = bool
  default     = false
}

variable "ssh_allowed_cidr_blocks" {
  description = "CIDR blocks permitidos para acceso SSH"
  type        = list(string)
  default     = []
  
  validation {
    condition = alltrue([
      for cidr in var.ssh_allowed_cidr_blocks : can(cidrhost(cidr, 0))
    ])
    error_message = "Todos los CIDR blocks SSH deben ser válidos."
  }
}

variable "kms_key_rotation_enabled" {
  description = "Habilitar rotación automática de la KMS key"
  type        = bool
  default     = true
}

variable "secrets_recovery_window_days" {
  description = "Días de ventana de recuperación para secrets eliminados"
  type        = number
  default     = null
  
  validation {
    condition = var.secrets_recovery_window_days == null || (
      var.secrets_recovery_window_days >= 7 && var.secrets_recovery_window_days <= 30
    )
    error_message = "La ventana de recuperación debe estar entre 7 y 30 días, o ser null para eliminación inmediata."
  }
}

variable "enable_detailed_monitoring" {
  description = "Habilitar monitoreo detallado de CloudWatch"
  type        = bool
  default     = false
}

variable "cloudwatch_log_retention_days" {
  description = "Días de retención para logs de CloudWatch"
  type        = number
  default     = 30
  
  validation {
    condition = contains([
      1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653
    ], var.cloudwatch_log_retention_days)
    error_message = "Los días de retención deben ser uno de los valores válidos de CloudWatch."
  }
}

variable "db_instance_class" {
  description = "Clase de instancia para RDS"
  type        = string
  default     = "db.t3.micro"
  
  validation {
    condition = can(regex("^db\\.(t3|t4g|m5|m6i|r5|r6g)\\.(micro|small|medium|large|xlarge|2xlarge)$", var.db_instance_class))
    error_message = "La clase de instancia debe ser válida para RDS."
  }
}

variable "enable_backup_encryption" {
  description = "Habilitar encriptación para backups automáticos"
  type        = bool
  default     = true
}

variable "additional_tags" {
  description = "Tags adicionales para aplicar a todos los recursos"
  type        = map(string)
  default     = {}
  
  validation {
    condition = alltrue([
      for key, value in var.additional_tags : can(regex("^[a-zA-Z0-9+\\-=._:/@\\s]+$", key))
    ])
    error_message = "Las keys de los tags deben contener solo caracteres válidos."
  }
}

variable "security_group_description_prefix" {
  description = "Prefijo para las descripciones de security groups"
  type        = string
  default     = "Managed by Terraform"
}

variable "enable_flow_logs" {
  description = "Habilitar VPC Flow Logs para auditoria de red"
  type        = bool
  default     = false
}

variable "flow_logs_s3_bucket" {
  description = "Bucket S3 para almacenar VPC Flow Logs"
  type        = string
  default     = ""
}

variable "enable_guardduty_integration" {
  description = "Habilitar integración con AWS GuardDuty"
  type        = bool
  default     = false
}

variable "enable_config_rules" {
  description = "Habilitar reglas de AWS Config para compliance"
  type        = bool
  default     = false
}

variable "compliance_standards" {
  description = "Estándares de compliance a aplicar"
  type        = list(string)
  default     = ["CIS", "PCI-DSS", "SOC2"]
  
  validation {
    condition = alltrue([
      for standard in var.compliance_standards : contains(["CIS", "PCI-DSS", "SOC2", "HIPAA", "ISO27001"], standard)
    ])
    error_message = "Los estándares de compliance deben ser válidos: CIS, PCI-DSS, SOC2, HIPAA, ISO27001."
  }
}

variable "enable_waf" {
  description = "Habilitar AWS WAF para protección web"
  type        = bool
  default     = false
}

variable "waf_rate_limit" {
  description = "Límite de rate limiting para WAF (requests per 5 minutes)"
  type        = number
  default     = 10000
  
  validation {
    condition     = var.waf_rate_limit >= 100 && var.waf_rate_limit <= 20000000
    error_message = "El rate limit debe estar entre 100 y 20,000,000."
  }
}

variable "enable_secrets_rotation" {
  description = "Habilitar rotación automática de secrets"
  type        = bool
  default     = false
}

variable "secrets_rotation_schedule" {
  description = "Programación para rotación de secrets (en días)"
  type        = number
  default     = 90
  
  validation {
    condition     = var.secrets_rotation_schedule >= 30 && var.secrets_rotation_schedule <= 365
    error_message = "La programación de rotación debe estar entre 30 y 365 días."
  }
}

# Variables para configuración de ambiente específica
variable "environment_config" {
  description = "Configuración específica por ambiente"
  type = object({
    enable_detailed_monitoring = bool
    backup_retention_days     = number
    multi_az_deployment      = bool
    deletion_protection      = bool
  })
  default = {
    enable_detailed_monitoring = false
    backup_retention_days     = 7
    multi_az_deployment      = false
    deletion_protection      = false
  }
}

# Variables para configuración de red avanzada
variable "network_config" {
  description = "Configuración avanzada de red"
  type = object({
    enable_nat_gateway     = bool
    enable_vpc_endpoints   = bool
    enable_private_subnets = bool
    dns_hostnames         = bool
    dns_resolution        = bool
  })
  default = {
    enable_nat_gateway     = true
    enable_vpc_endpoints   = false
    enable_private_subnets = true
    dns_hostnames         = true
    dns_resolution        = true
  }
}

# Variables para configuración de alertas
variable "alerting_config" {
  description = "Configuración de alertas y notificaciones"
  type = object({
    enable_sns_notifications = bool
    sns_topic_arn           = string
    alert_on_high_cpu       = bool
    alert_on_disk_usage     = bool
    alert_on_memory_usage   = bool
  })
  default = {
    enable_sns_notifications = false
    sns_topic_arn           = ""
    alert_on_high_cpu       = true
    alert_on_disk_usage     = true
    alert_on_memory_usage   = true
  }
}