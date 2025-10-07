# 🔧 Variables globales para todos los ambientes

variable "aws_region" {
  description = "AWS region para desplegar recursos"
  type        = string
  default     = "us-east-1"
  
  validation {
    condition = can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}$", var.aws_region))
    error_message = "AWS region debe tener formato válido (ej: us-east-1)."
  }
}

variable "environment" {
  description = "Ambiente de deployment (dev, staging, prod)"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment debe ser: dev, staging, o prod."
  }
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "arka-valenzuela"
  
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name debe contener solo minúsculas, números y guiones."
  }
}

variable "owner" {
  description = "Propietario del proyecto"
  type        = string
  default     = "devops-team"
}

variable "repository_url" {
  description = "URL del repositorio"
  type        = string
  default     = "https://github.com/kokedevops/arkavalenzuela"
}

# 🌐 Variables de networking
variable "vpc_cidr" {
  description = "CIDR block para VPC"
  type        = string
  default     = "10.0.0.0/16"
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR debe ser un bloque CIDR válido."
  }
}

variable "availability_zones" {
  description = "Lista de availability zones a usar"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks para subnets públicas"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks para subnets privadas"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24", "10.0.30.0/24"]
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks para subnets de base de datos"
  type        = list(string)
  default     = ["10.0.100.0/24", "10.0.101.0/24", "10.0.102.0/24"]
}

# 💻 Variables de compute
variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.medium"
  
  validation {
    condition = contains([
      "t3.micro", "t3.small", "t3.medium", "t3.large", "t3.xlarge",
      "c5.large", "c5.xlarge", "c5.2xlarge", "c5.4xlarge",
      "m5.large", "m5.xlarge", "m5.2xlarge", "m5.4xlarge"
    ], var.instance_type)
    error_message = "Instance type debe ser un tipo válido de AWS."
  }
}

variable "min_size" {
  description = "Tamaño mínimo del Auto Scaling Group"
  type        = number
  default     = 1
  
  validation {
    condition     = var.min_size >= 1 && var.min_size <= 10
    error_message = "Min size debe estar entre 1 y 10."
  }
}

variable "max_size" {
  description = "Tamaño máximo del Auto Scaling Group"
  type        = number
  default     = 5
  
  validation {
    condition     = var.max_size >= 1 && var.max_size <= 20
    error_message = "Max size debe estar entre 1 y 20."
  }
}

variable "desired_capacity" {
  description = "Capacidad deseada del Auto Scaling Group"
  type        = number
  default     = 2
  
  validation {
    condition     = var.desired_capacity >= 1
    error_message = "Desired capacity debe ser al menos 1."
  }
}

# 🗄️ Variables de base de datos
variable "db_instance_class" {
  description = "Clase de instancia RDS"
  type        = string
  default     = "db.t3.micro"
  
  validation {
    condition = contains([
      "db.t3.micro", "db.t3.small", "db.t3.medium", "db.t3.large",
      "db.r5.large", "db.r5.xlarge", "db.r5.2xlarge"
    ], var.db_instance_class)
    error_message = "DB instance class debe ser un tipo válido de RDS."
  }
}

variable "db_allocated_storage" {
  description = "Almacenamiento inicial para RDS (GB)"
  type        = number
  default     = 20
  
  validation {
    condition     = var.db_allocated_storage >= 20 && var.db_allocated_storage <= 1000
    error_message = "DB allocated storage debe estar entre 20 y 1000 GB."
  }
}

variable "db_max_allocated_storage" {
  description = "Almacenamiento máximo para RDS autoscaling (GB)"
  type        = number
  default     = 100
  
  validation {
    condition     = var.db_max_allocated_storage >= 20 && var.db_max_allocated_storage <= 2000
    error_message = "DB max allocated storage debe estar entre 20 y 2000 GB."
  }
}

variable "backup_retention_period" {
  description = "Período de retención de backups en días"
  type        = number
  default     = 7
  
  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "Backup retention period debe estar entre 1 y 35 días."
  }
}

# 🔐 Variables de seguridad
variable "enable_deletion_protection" {
  description = "Habilitar protección contra eliminación"
  type        = bool
  default     = true
}

variable "enable_encryption" {
  description = "Habilitar encriptación"
  type        = bool
  default     = true
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks permitidos para acceso externo"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # ⚠️ Cambiar en producción
}

variable "ssl_certificate_arn" {
  description = "ARN del certificado SSL para ALB"
  type        = string
  default     = ""
}

# 📊 Variables de monitoreo
variable "enable_detailed_monitoring" {
  description = "Habilitar monitoreo detallado"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Días de retención para CloudWatch Logs"
  type        = number
  default     = 14
  
  validation {
    condition = contains([
      1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653
    ], var.log_retention_days)
    error_message = "Log retention days debe ser un valor válido de CloudWatch."
  }
}

# 🏷️ Variables de tags adicionales
variable "additional_tags" {
  description = "Tags adicionales para aplicar a todos los recursos"
  type        = map(string)
  default     = {}
}

# 📱 Variables de aplicación
variable "application_port" {
  description = "Puerto de la aplicación"
  type        = number
  default     = 8080
  
  validation {
    condition     = var.application_port > 0 && var.application_port < 65536
    error_message = "Application port debe estar entre 1 y 65535."
  }
}

variable "health_check_path" {
  description = "Path para health check"
  type        = string
  default     = "/actuator/health"
}

variable "container_image" {
  description = "Imagen Docker de la aplicación"
  type        = string
  default     = "ghcr.io/kokedevops/arkavalenzuela:latest"
}