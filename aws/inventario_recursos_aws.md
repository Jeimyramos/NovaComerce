# Inventario de Recursos AWS — Comercial Nova (Desplegado)

## Red
| Recurso | ID / Nombre | AZ | CIDR |
|---|---|---|---|
| VPC | `vpc-0140335c9fc7d26e3` (nova-vpc) | — | 10.0.0.0/16 |
| Internet Gateway | `igw-07ba645399849fbc0` | — | — |
| NAT Gateway (Regional) | `nat-1590e52d508efd65b` | us-east-1a | — |
| VPC Endpoint S3 (Gateway) | `vpce-079c3f41a74ccd2a9` | — | — |
| Subred pública 1 | `subnet-052f1fbb8d8a5fef9` (nova-subnet-public1-us-east-1a) | us-east-1a | 10.0.0.0/20 |
| Subred pública 2 | `subnet-0ea61dd1553355e0f` (nova-subnet-public2-us-east-1b) | us-east-1b | 10.0.16.0/20 |
| Subred privada app 1 | `subnet-084d0c42e806f8a60` (nova-subnet-private1-us-east-1a) | us-east-1a | 10.0.128.0/20 |
| Subred privada app 2 | `subnet-03085087beaac905d` (nova-subnet-private2-us-east-1b) | us-east-1b | 10.0.144.0/20 |

## Cómputo
| Recurso | ID / Nombre | Detalle |
|---|---|---|
| Auto Scaling Group | `nova-wp-asg` | Min 2, Deseado 2, Máx 4, target tracking CPU 70% |
| Launch Template | `nova-wp-lt` (lt-0cdba89343eda5f61) | Amazon Linux 2023, t3.micro |
| Instancia EC2 #1 (ASG) | `i-03b71894574ec2424` | us-east-1a, Healthy/InService |
| Instancia EC2 #2 (ASG) | `i-009e6297e82b4dc23` | us-east-1b, Healthy/InService |
| Application Load Balancer | `novaalbwp` | DNS: `novaalbwp-458788297.us-east-1.elb.amazonaws.com` |
| Target Group | `nova-wp-tg` | HTTP:80, health check `/` |
| Key Pair | `nova-key` | — |

> Nota: se lanzaron inicialmente 2 instancias manuales (`nova-wp-1`, `nova-wp-2`) para validar la instalación de WordPress y la conexión a RDS. Una vez confirmado el funcionamiento y trasladada esa configuración al Launch Template, dichas instancias se terminaron, quedando únicamente las 2 gestionadas por el Auto Scaling Group.

## Base de datos
| Recurso | ID / Nombre | Detalle |
|---|---|---|
| RDS MySQL | `nova-wp-db` | Endpoint: `nova-wp-db.ctbpfom46xos.us-east-1.rds.amazonaws.com` |
| DB Subnet Group | `nova-db-subnet-group` | Subredes privadas AZ-A y AZ-B |
| Retención de backups | 7 días | — |
| Base de datos inicial | `wordpress` | — |
| Usuario maestro | `admin` | — |

## Almacenamiento
| Recurso | Nombre | Detalle |
|---|---|---|
| Bucket S3 | `wp-static-media-phol` | Privado (con excepción de política en `/wp-content/uploads/*`), versionado activo, lifecycle a Standard-IA (30d) y Glacier (90d) |

## Seguridad
| Recurso | ID | Detalle |
|---|---|---|
| nova-alb-sg | `sg-011051c3e074e5882` | 80/443 público |
| nova-ec2-sg | `sg-0bac8260d5d1e12a4` | 80 desde ALB SG, 22 desde IP admin y desde sí mismo (EIC Endpoint) |
| nova-rds-sg | (creado vía consola) | 3306 desde nova-ec2-sg |
| IAM Instance Profile | `LabInstanceProfile` | Usado en lugar de rol personalizado (limitación de AWS Academy) |
| EC2 Instance Connect Endpoint | `eice-0eab2e86da8450584` | Acceso administrativo a instancias privadas |

## Monitoreo
| Recurso | Nombre | Detalle |
|---|---|---|
| Dashboard | `nova-wordpress-dashboard` | Métrica CPUUtilization de instancias EC2 |
| Alarma | `CPU-Alta-EC2` | Umbral: CPU > 70% durante 5 minutos |

## WordPress
| Dato | Valor |
|---|---|
| URL del sitio | `http://novaalbwp-458788297.us-east-1.elb.amazonaws.com` |
| Plugin de integración S3 | WP Offload Media Lite (autenticación vía IAM Role del servidor) |
