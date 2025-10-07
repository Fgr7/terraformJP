# 🔐 Módulo de Seguridad - Terraform
# Este módulo implementa todas las mejores prácticas de seguridad

# Variables del módulo
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Ambiente (dev, staging, prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks permitidos para acceso externo"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "application_port" {
  description = "Puerto de la aplicación"
  type        = number
  default     = 8080
}

variable "enable_encryption" {
  description = "Habilitar encriptación"
  type        = bool
  default     = true
}

variable "additional_tags" {
  description = "Tags adicionales"
  type        = map(string)
  default     = {}
}

# Locals
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  
  common_tags = merge(
    {
      Name        = local.name_prefix
      Project     = var.project_name
      Environment = var.environment
      Module      = "security"
      ManagedBy   = "terraform"
    },
    var.additional_tags
  )
}

# 🔑 KMS Key para encriptación
resource "aws_kms_key" "main" {
  count = var.enable_encryption ? 1 : 0
  
  description              = "KMS key for ${local.name_prefix} encryption"
  key_usage               = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  
  # Política de la key
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow CloudWatch Logs"
        Effect = "Allow"
        Principal = {
          Service = "logs.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow S3 Service"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })
  
  # Rotación automática
  enable_key_rotation = true
  
  # Prevenir eliminación accidental
  deletion_window_in_days = var.environment == "prod" ? 30 : 7
  
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-kms-key"
  })
}

# 🏷️ Alias para la KMS Key
resource "aws_kms_alias" "main" {
  count = var.enable_encryption ? 1 : 0
  
  name          = "alias/${local.name_prefix}-key"
  target_key_id = aws_kms_key.main[0].key_id
}

# 🛡️ Security Group para ALB
resource "aws_security_group" "alb" {
  name_prefix = "${local.name_prefix}-alb-"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  # HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  # HTTPS
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  # Outbound - Solo al puerto de la aplicación en EC2
  egress {
    description = "To EC2 instances"
    from_port   = var.application_port
    to_port     = var.application_port
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  # Health checks
  egress {
    description = "Health checks"
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-alb-sg"
    Type = "alb"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# 🛡️ Security Group para EC2
resource "aws_security_group" "ec2" {
  name_prefix = "${local.name_prefix}-ec2-"
  description = "Security group for EC2 instances"
  vpc_id      = var.vpc_id

  # Tráfico desde ALB
  ingress {
    description     = "From ALB"
    from_port       = var.application_port
    to_port         = var.application_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Health checks desde ALB
  ingress {
    description     = "Health checks from ALB"
    from_port       = 8081
    to_port         = 8081
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # SSH solo desde bastion o VPN (si es necesario)
  dynamic "ingress" {
    for_each = var.environment == "dev" ? [1] : []
    content {
      description = "SSH for development"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    }
  }

  # Outbound - Todo el tráfico para actualizaciones y dependencias
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-sg"
    Type = "compute"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# 🛡️ Security Group para RDS
resource "aws_security_group" "rds" {
  name_prefix = "${local.name_prefix}-rds-"
  description = "Security group for RDS database"
  vpc_id      = var.vpc_id

  # Tráfico desde EC2 únicamente
  ingress {
    description     = "MySQL/Aurora from EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  # Sin egress rules - RDS no necesita conectividad saliente

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-rds-sg"
    Type = "database"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# 👤 IAM Role para EC2
resource "aws_iam_role" "ec2_role" {
  name = "${local.name_prefix}-ec2-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-role"
  })
}

# 📋 IAM Policy para EC2 - CloudWatch Logs
resource "aws_iam_policy" "ec2_cloudwatch_policy" {
  name        = "${local.name_prefix}-ec2-cloudwatch-policy"
  description = "Policy for EC2 to write to CloudWatch Logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams",
          "logs:DescribeLogGroups"
        ]
        Resource = [
          "arn:aws:logs:*:*:log-group:/aws/ec2/${local.name_prefix}",
          "arn:aws:logs:*:*:log-group:/aws/ec2/${local.name_prefix}/*"
        ]
      }
    ]
  })

  tags = local.common_tags
}

# 📋 IAM Policy para EC2 - CloudWatch Metrics
resource "aws_iam_policy" "ec2_cloudwatch_metrics_policy" {
  name        = "${local.name_prefix}-ec2-cloudwatch-metrics-policy"
  description = "Policy for EC2 to publish custom metrics to CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "AWS/EC2/Custom"
          }
        }
      }
    ]
  })

  tags = local.common_tags
}

# 📋 IAM Policy para EC2 - S3 Access (limitado)
resource "aws_iam_policy" "ec2_s3_policy" {
  name        = "${local.name_prefix}-ec2-s3-policy"
  description = "Policy for EC2 to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::${local.name_prefix}-*/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.name_prefix}-*"
        ]
      }
    ]
  })

  tags = local.common_tags
}

# 📋 IAM Policy para EC2 - Secrets Manager
resource "aws_iam_policy" "ec2_secrets_policy" {
  name        = "${local.name_prefix}-ec2-secrets-policy"
  description = "Policy for EC2 to access Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [
          "arn:aws:secretsmanager:*:*:secret:${local.name_prefix}/*"
        ]
      }
    ]
  })

  tags = local.common_tags
}

# 🔗 Attach policies to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_ssm_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_cloudwatch_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_metrics_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_cloudwatch_metrics_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_s3_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_s3_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_secrets_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_secrets_policy.arn
}

# 👤 Instance Profile para EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${local.name_prefix}-ec2-profile"
  role = aws_iam_role.ec2_role.name

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-profile"
  })
}

# 🔐 Secrets Manager para database password
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${local.name_prefix}-db-password"
  description             = "Database password for ${local.name_prefix}"
  recovery_window_in_days = var.environment == "prod" ? 30 : 0
  
  kms_key_id = var.enable_encryption ? aws_kms_key.main[0].arn : null

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-db-password"
    Type = "database-credential"
  })
}

# 🔐 Generate random password
resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = "arkaadmin"
    password = random_password.db_password.result
  })
}

resource "random_password" "db_password" {
  length  = 32
  special = true
  
  # Excluir caracteres que pueden causar problemas
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 🔐 Secrets Manager para application secrets
resource "aws_secretsmanager_secret" "app_secrets" {
  name                    = "${local.name_prefix}-app-secrets"
  description             = "Application secrets for ${local.name_prefix}"
  recovery_window_in_days = var.environment == "prod" ? 30 : 0
  
  kms_key_id = var.enable_encryption ? aws_kms_key.main[0].arn : null

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-app-secrets"
    Type = "application-credential"
  })
}

resource "aws_secretsmanager_secret_version" "app_secrets" {
  secret_id = aws_secretsmanager_secret.app_secrets.id
  secret_string = jsonencode({
    jwt_secret     = random_password.jwt_secret.result
    api_key        = random_password.api_key.result
    encryption_key = random_password.encryption_key.result
  })
}

resource "random_password" "jwt_secret" {
  length  = 64
  special = false
}

resource "random_password" "api_key" {
  length  = 32
  special = false
}

resource "random_password" "encryption_key" {
  length  = 32
  special = false
}

# 📊 Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}