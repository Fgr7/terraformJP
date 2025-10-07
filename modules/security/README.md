# 🔐 Módulo de Seguridad - README

Este módulo implementa todas las mejores prácticas de seguridad para la infraestructura de AWS, siguiendo los principios de Zero Trust y defensa en profundidad.

## 🎯 Características

### 🔑 Gestión de Claves y Encriptación
- **KMS Keys** con rotación automática habilitada
- **Encriptación en reposo** para todos los servicios compatibles
- **Políticas de KMS** restrictivas con acceso granular
- **Aliases** para facilitar la gestión de keys

### 🛡️ Security Groups
- **Principio de menor privilegio** aplicado
- **Segmentación de red** por capas (ALB, EC2, RDS)
- **Reglas específicas** para cada tipo de tráfico
- **Ambiente-aware** (reglas diferentes por ambiente)

### 👤 Gestión de Identidad y Acceso (IAM)
- **Roles IAM** con permisos mínimos necesarios
- **Políticas granulares** por servicio
- **Instance Profiles** para EC2
- **Integración con AWS Systems Manager**

### 🔐 Gestión de Secretos
- **AWS Secrets Manager** para credenciales
- **Generación automática** de passwords seguros
- **Encriptación** con KMS keys dedicadas
- **Recovery windows** configurables por ambiente

### 📊 Monitoreo y Logging
- **CloudWatch Logs** con encriptación
- **Métricas customizadas** para aplicaciones
- **Retención configurable** de logs
- **Integration** con AWS Config y GuardDuty

## 📁 Estructura

```
modules/security/
├── main.tf          # Recursos principales
├── variables.tf     # Variables del módulo
├── outputs.tf       # Salidas del módulo
├── versions.tf      # Versiones de providers
└── README.md        # Esta documentación
```

## 🚀 Uso

```hcl
module "security" {
  source = "./modules/security"
  
  # Configuración básica
  project_name    = "arka-proyecto"
  environment     = "dev"
  vpc_id          = module.networking.vpc_id
  vpc_cidr_block  = "10.0.0.0/16"
  
  # Configuración de aplicación
  application_port = 8080
  
  # Configuración de seguridad
  enable_encryption = true
  allowed_cidr_blocks = ["0.0.0.0/0"]
  
  # Tags adicionales
  additional_tags = {
    Owner = "DevOps Team"
    Cost_Center = "Engineering"
  }
}
```

## 📋 Variables Principales

| Variable | Descripción | Tipo | Default | Requerida |
|----------|-------------|------|---------|-----------|
| `project_name` | Nombre del proyecto | `string` | - | ✅ |
| `environment` | Ambiente (dev/staging/prod) | `string` | - | ✅ |
| `vpc_id` | ID de la VPC | `string` | - | ✅ |
| `vpc_cidr_block` | CIDR block de la VPC | `string` | - | ✅ |
| `application_port` | Puerto de la aplicación | `number` | `8080` | ❌ |
| `enable_encryption` | Habilitar encriptación KMS | `bool` | `true` | ❌ |
| `allowed_cidr_blocks` | CIDRs permitidos | `list(string)` | `["0.0.0.0/0"]` | ❌ |

## 📤 Outputs Principales

| Output | Descripción |
|--------|-------------|
| `kms_key_arn` | ARN de la KMS key principal |
| `alb_security_group_id` | ID del security group del ALB |
| `ec2_security_group_id` | ID del security group de EC2 |
| `rds_security_group_id` | ID del security group de RDS |
| `ec2_instance_profile_name` | Nombre del instance profile |
| `db_password_secret_name` | Nombre del secret de DB |
| `security_compliance` | Resumen de compliance |

## 🔒 Configuración de Seguridad por Ambiente

### Desarrollo (dev)
- SSH habilitado desde IPs específicas
- Recovery window de secrets: 0 días
- Logging básico
- Instancias single-AZ

### Staging (staging)
- SSH deshabilitado
- Recovery window: 7 días
- Logging extendido
- Algunas protecciones de producción

### Producción (prod)
- Máxima seguridad habilitada
- Recovery window: 30 días
- Logging completo con retención extendida
- Multi-AZ deployment
- Deletion protection habilitado

## 🛡️ Security Groups - Matriz de Tráfico

### ALB Security Group
| Dirección | Puerto | Protocolo | Origen/Destino | Propósito |
|-----------|--------|-----------|----------------|-----------|
| Inbound | 80 | TCP | 0.0.0.0/0 | HTTP público |
| Inbound | 443 | TCP | 0.0.0.0/0 | HTTPS público |
| Outbound | 8080 | TCP | VPC CIDR | App port |
| Outbound | 8081 | TCP | VPC CIDR | Health checks |

### EC2 Security Group
| Dirección | Puerto | Protocolo | Origen/Destino | Propósito |
|-----------|--------|-----------|----------------|-----------|
| Inbound | 8080 | TCP | ALB SG | App traffic |
| Inbound | 8081 | TCP | ALB SG | Health checks |
| Inbound | 22 | TCP | Allowed CIDRs | SSH (dev only) |
| Outbound | ALL | ALL | 0.0.0.0/0 | Internet access |

### RDS Security Group
| Dirección | Puerto | Protocolo | Origen/Destino | Propósito |
|-----------|--------|-----------|----------------|-----------|
| Inbound | 3306 | TCP | EC2 SG | Database access |

## 🔑 IAM Roles y Políticas

### EC2 Role Políticas
- **AmazonSSMManagedInstanceCore**: Session Manager
- **Custom CloudWatch Logs**: Escritura de logs
- **Custom CloudWatch Metrics**: Métricas customizadas
- **Custom S3 Access**: Acceso limitado a buckets del proyecto
- **Custom Secrets Manager**: Lectura de secrets específicos

## 🔐 Secrets Management

### Database Secrets
```json
{
  "username": "arkaadmin",
  "password": "<generated-32-char-password>"
}
```

### Application Secrets
```json
{
  "jwt_secret": "<generated-64-char-string>",
  "api_key": "<generated-32-char-string>",
  "encryption_key": "<generated-32-char-string>"
}
```

## 📊 Compliance y Auditoría

### Estándares Soportados
- **CIS (Center for Internet Security)**
- **PCI-DSS (Payment Card Industry)**
- **SOC 2 (Service Organization Control)**
- **ISO 27001**
- **HIPAA (Healthcare)**

### Controles Implementados
- ✅ Encriptación en reposo y en tránsito
- ✅ Principio de menor privilegio
- ✅ Segmentación de red
- ✅ Gestión segura de secretos
- ✅ Logging y monitoreo
- ✅ Rotación de claves
- ✅ Backup encryption
- ✅ Multi-factor authentication ready

## 🚨 Alertas y Monitoreo

### Métricas Monitoreadas
- CPU utilization > 80%
- Disk usage > 85%
- Memory usage > 90%
- Failed authentication attempts
- Unusual API calls
- Network anomalies

### Integrations
- **AWS CloudWatch**: Métricas y logs
- **AWS Config**: Compliance monitoring
- **AWS GuardDuty**: Threat detection
- **AWS WAF**: Web application firewall
- **SNS**: Notificaciones

## 🔧 Configuración Avanzada

### Habilitar WAF
```hcl
module "security" {
  # ... configuración básica ...
  
  enable_waf = true
  waf_rate_limit = 10000
}
```

### Habilitar Flow Logs
```hcl
module "security" {
  # ... configuración básica ...
  
  enable_flow_logs = true
  flow_logs_s3_bucket = "my-vpc-flow-logs-bucket"
}
```

### Configuración de Alertas
```hcl
module "security" {
  # ... configuración básica ...
  
  alerting_config = {
    enable_sns_notifications = true
    sns_topic_arn = "arn:aws:sns:region:account:topic"
    alert_on_high_cpu = true
    alert_on_disk_usage = true
    alert_on_memory_usage = true
  }
}
```

## 🛠️ Troubleshooting

### Problemas Comunes

1. **KMS Key Access Denied**
   - Verificar políticas de la KMS key
   - Confirmar que el service tiene permisos

2. **Security Group Rules**
   - Verificar CIDR blocks
   - Confirmar referencias entre security groups

3. **Secrets Manager Access**
   - Verificar IAM policies
   - Confirmar ARNs de los secrets

### Comandos Útiles

```bash
# Verificar security groups
aws ec2 describe-security-groups --group-ids sg-xxxxxxxxx

# Verificar IAM role
aws iam get-role --role-name arka-dev-ec2-role

# Verificar KMS key
aws kms describe-key --key-id alias/arka-dev-key

# Verificar secrets
aws secretsmanager describe-secret --secret-id arka-dev-db-password
```

## 📚 Referencias

- [AWS Security Best Practices](https://aws.amazon.com/architecture/security-identity-compliance/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)
- [AWS Well-Architected Framework - Security Pillar](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/welcome.html)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)

## 🤝 Contribuciones

Para contribuir a este módulo:

1. Fork el repositorio
2. Crear una rama para la feature
3. Commit los cambios
4. Crear un Pull Request
5. Documentar los cambios

## 📄 Licencia

Este módulo está bajo la licencia MIT. Ver `LICENSE` para más detalles.