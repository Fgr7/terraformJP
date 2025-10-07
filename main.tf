# 🏗️ Configuración principal de Terraform para Arka Valenzuela

# 🔍 Data sources para información de AWS
data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 🌐 Módulo de Networking
module "networking" {
  source = "./modules/networking"

  # Variables básicas
  project_name    = var.project_name
  environment     = var.environment
  aws_region      = var.aws_region

  # VPC Configuration
  vpc_cidr               = var.vpc_cidr
  availability_zones     = var.availability_zones
  public_subnet_cidrs    = var.public_subnet_cidrs
  private_subnet_cidrs   = var.private_subnet_cidrs
  database_subnet_cidrs  = var.database_subnet_cidrs

  # Tags
  additional_tags = var.additional_tags
}

# 🔐 Módulo de Security
module "security" {
  source = "./modules/security"

  # Variables básicas
  project_name = var.project_name
  environment  = var.environment

  # Networking
  vpc_id                = module.networking.vpc_id
  vpc_cidr_block        = module.networking.vpc_cidr_block
  allowed_cidr_blocks   = var.allowed_cidr_blocks

  # Application
  application_port      = var.application_port
  enable_encryption     = var.enable_encryption

  # Tags
  additional_tags = var.additional_tags

  depends_on = [module.networking]
}

# 💻 Módulo de Compute
module "compute" {
  source = "./modules/compute"

  # Variables básicas
  project_name = var.project_name
  environment  = var.environment

  # Networking
  vpc_id                     = module.networking.vpc_id
  public_subnet_ids          = module.networking.public_subnet_ids
  private_subnet_ids         = module.networking.private_subnet_ids

  # Security
  alb_security_group_id      = module.security.alb_security_group_id
  ec2_security_group_id      = module.security.ec2_security_group_id
  iam_instance_profile_name  = module.security.iam_instance_profile_name
  kms_key_id                 = module.security.kms_key_id

  # Instance Configuration
  instance_type              = var.instance_type
  ami_id                     = data.aws_ami.ubuntu.id
  min_size                   = var.min_size
  max_size                   = var.max_size
  desired_capacity           = var.desired_capacity

  # Application
  application_port           = var.application_port
  health_check_path          = var.health_check_path
  container_image            = var.container_image
  ssl_certificate_arn        = var.ssl_certificate_arn

  # Monitoring
  enable_detailed_monitoring = var.enable_detailed_monitoring

  # Tags
  additional_tags = var.additional_tags

  depends_on = [module.networking, module.security]
}

# 🗄️ Módulo de Database
module "database" {
  source = "./modules/database"

  # Variables básicas
  project_name = var.project_name
  environment  = var.environment

  # Networking
  vpc_id                    = module.networking.vpc_id
  database_subnet_ids       = module.networking.database_subnet_ids

  # Security
  rds_security_group_id     = module.security.rds_security_group_id
  kms_key_id                = module.security.kms_key_id

  # Database Configuration
  db_instance_class         = var.db_instance_class
  db_allocated_storage      = var.db_allocated_storage
  db_max_allocated_storage  = var.db_max_allocated_storage
  backup_retention_period   = var.backup_retention_period
  enable_deletion_protection = var.enable_deletion_protection
  enable_encryption         = var.enable_encryption

  # Tags
  additional_tags = var.additional_tags

  depends_on = [module.networking, module.security]
}

# 💾 Módulo de Storage
module "storage" {
  source = "./modules/storage"

  # Variables básicas
  project_name = var.project_name
  environment  = var.environment

  # Security
  kms_key_id                = module.security.kms_key_id
  enable_encryption         = var.enable_encryption

  # Tags
  additional_tags = var.additional_tags

  depends_on = [module.security]
}

# 📊 Módulo de Monitoring
module "monitoring" {
  source = "./modules/monitoring"

  # Variables básicas
  project_name = var.project_name
  environment  = var.environment

  # Resources to monitor
  alb_arn                   = module.compute.alb_arn
  autoscaling_group_name    = module.compute.autoscaling_group_name
  rds_instance_id           = module.database.rds_instance_id

  # Configuration
  log_retention_days        = var.log_retention_days
  enable_detailed_monitoring = var.enable_detailed_monitoring

  # Tags
  additional_tags = var.additional_tags

  depends_on = [module.compute, module.database]
}

# 🏷️ Locals para computaciones
locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = var.owner
      Repository  = var.repository_url
      CreatedAt   = timestamp()
    },
    var.additional_tags
  )

  # Resource naming
  name_prefix = "${var.project_name}-${var.environment}"
  
  # Account and region info
  account_id = data.aws_caller_identity.current.account_id
  region     = var.aws_region
}