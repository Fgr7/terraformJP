# 🔧 Configuración de versiones y providers
terraform {
  required_version = ">= 1.5"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.4"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
  
  # Backend configuration - Se sobrescribe por ambiente
  backend "s3" {
    # Configuración específica en cada ambiente
  }
}

# 🌍 Provider AWS
provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = var.owner
      Repository  = var.repository_url
    }
  }
}

# 🔐 Provider Random para passwords
provider "random" {}

# 🔑 Provider TLS para keys
provider "tls" {}