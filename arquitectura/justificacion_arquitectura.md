# Justificación de Arquitectura — Comercial Nova (WordPress en AWS)

## 1. Resumen de la arquitectura

La solución despliega un sitio WordPress altamente disponible sobre una VPC segmentada en 2 zonas de disponibilidad (AZ), separando capa web/app, capa de datos y almacenamiento de objetos.

```
                                   Internet
                                      |
                              [Internet Gateway]
                                      |
                        ┌─────────────┴─────────────┐
                        |     Application Load       |
                        |     Balancer (público)     |
                        └─────────────┬─────────────┘
              ┌────────────────────────┴────────────────────────┐
        Subred Pública AZ-A                              Subred Pública AZ-B
        (ALB, NAT Gateway)                                (ALB, NAT Gateway)
              │                                                   │
   ┌──────────┴──────────┐                             ┌──────────┴──────────┐
   Subred Privada AZ-A                                  Subred Privada AZ-B
   [EC2 WordPress #1] ── Auto Scaling Group ──          [EC2 WordPress #2]
   (Apache + PHP + WP)                                  (Apache + PHP + WP)
              │                                                   │
              └───────────────────┬───────────────────────────────┘
                                   │
                        ┌──────────┴──────────┐
                        │   Amazon RDS MySQL   │
                        │  (Subred privada BD) │
                        └──────────────────────┘

   [Amazon S3] ← medios de WordPress / respaldos (acceso vía IAM Role de EC2)
   [CloudWatch] ← métricas y alarmas de EC2 y RDS
   [IAM] ← roles y políticas de mínimo privilegio
```

## 2. Componentes y justificación técnica

### 2.1 Red (VPC)
- **VPC** `10.0.0.0/16` dedicada al proyecto, aislando el entorno de otros laboratorios.
- **2 subredes públicas** (`10.0.1.0/24`, `10.0.2.0/24`) en AZ-A y AZ-B: alojan el ALB y el NAT Gateway.
- **2 subredes privadas** (`10.0.11.0/24`, `10.0.12.0/24`): alojan las instancias EC2 de WordPress, sin IP pública directa.
- **2 subredes privadas de datos** (`10.0.21.0/24`, `10.0.22.0/24`): alojan RDS (subnet group Multi-AZ).
- **Internet Gateway** para las subredes públicas.
- **NAT Gateway** (modelo **Regional**, un único NAT Gateway que da salida a internet a todas las AZs de la VPC) para que las instancias privadas puedan descargar actualizaciones/paquetes sin exponerse directamente a internet.
- **VPC Endpoint de Gateway para S3** (gratuito): permite que las instancias en subredes privadas accedan a S3 directamente sin pasar por el NAT Gateway, reduciendo el tráfico procesado (y por ende el costo) del NAT.
- **Tablas de rutas** separadas para público (ruta 0.0.0.0/0 → IGW) y privado (ruta 0.0.0.0/0 → NAT GW).

**Justificación:** separar capas en subredes distintas reduce la superficie de ataque (las instancias de aplicación y la base de datos nunca son accesibles directamente desde internet) y es un requisito de buenas prácticas de arquitectura en la nube (Well-Architected Framework, pilar de seguridad).

### 2.2 Cómputo (EC2 + Auto Scaling + ALB)
- **2 instancias EC2** (t3.micro, Amazon Linux 2) en subredes privadas, una por AZ, ejecutando Apache/Nginx + PHP + WordPress.
- **Application Load Balancer** en subredes públicas, distribuye tráfico HTTP/HTTPS entre las instancias mediante un Target Group con health checks a `/wp-login.php` o `/`.
- **Auto Scaling Group** (mín 2, deseado 2, máx 4) con política de escalamiento por CPU (>70% agrega instancia, <30% remueve), usando un Launch Template con la AMI ya configurada con WordPress (o un script de user-data que instala el stack al arrancar).

**Justificación:** el ALB + ASG cumple el requisito de balanceo de carga y autoescalado ante aumento de demanda, y ofrece *autohealing*: si una instancia falla el health check, el ASG la reemplaza automáticamente. Distribuir las 2 instancias en 2 AZ da tolerancia a fallos de zona.

### 2.3 Base de datos (RDS)
- **Amazon RDS MySQL 8.0** (db.t3.micro), desplegada en subred privada de datos, con **DB Subnet Group** que abarca las 2 AZ.
- **Security Group de RDS** solo permite tráfico entrante en el puerto 3306 desde el Security Group de las instancias EC2 (no desde internet, no desde IP pública).
- **Backups automáticos** habilitados con ventana de retención de 7 días y ventana de backup fuera de horario pico.
- Si el entorno de AWS Academy lo permite: **Multi-AZ** para failover automático; si no está disponible por restricción del laboratorio, se documenta como limitación y se compensa con snapshots manuales periódicos.

**Justificación:** separar la base de datos de la capa de aplicación permite escalar cómputo y datos de forma independiente, y restringir el acceso solo desde el SG de EC2 aplica el principio de mínimo privilegio a nivel de red.

### 2.4 Almacenamiento (S3)
- **Bucket S3** (`comercial-nova-wp-media` o `-backups`) para medios de WordPress y/o respaldos.
- Acceso **privado** (Block Public Access activado), con política de bucket restringida al Role IAM de las instancias EC2.
- **Versionado habilitado** para proteger contra sobrescrituras/eliminaciones accidentales.
- **Política de ciclo de vida**: mover objetos a S3 Standard-IA después de 30 días, y a Glacier después de 90 días (para respaldos).

**Justificación:** desacoplar el almacenamiento de medios del disco local de EC2 permite que cualquier instancia del ASG sirva el mismo contenido (necesario porque hay múltiples instancias EC2 efímeras) y reduce costos de almacenamiento a largo plazo.

### 2.5 Seguridad (IAM + Security Groups)
- **IAM Role para EC2** con política personalizada de mínimo privilegio: `s3:GetObject`, `s3:PutObject`, `s3:ListBucket` solo sobre el bucket del proyecto; sin permisos de administración.
- **Ningún usuario usa la cuenta root** para tareas diarias; se crean usuarios/roles IAM específicos (o se usa el rol proporcionado por AWS Academy Learner Lab).
- **Security Groups**:
  - `sg-alb`: permite 80/443 desde 0.0.0.0/0.
  - `sg-ec2`: permite 80 solo desde `sg-alb`, y 22 (SSH) solo desde la IP del equipo o vía Session Manager (sin abrir SSH a internet).
  - `sg-rds`: permite 3306 solo desde `sg-ec2`.
- **Cifrado**: EBS de las instancias cifrado en reposo, RDS con cifrado en reposo (KMS), tráfico ALB con HTTPS (certificado ACM o autofirmado en el laboratorio).

### 2.6 Monitoreo (CloudWatch)
- **Dashboard** con métricas de CPUUtilization y NetworkIn/Out de EC2, y CPUUtilization/FreeStorageSpace/DatabaseConnections de RDS.
- **Alarma**: CPUUtilization de EC2 > 70% durante 5 minutos → notificación (SNS) y/o disparo de escalado del ASG.

### 2.7 Costos
Ver `costos/estimacion_costos.md` y `costos/optimizacion_costos.md`.

## 3. Cómo escala la arquitectura ante mayor demanda
1. **Horizontal (cómputo):** el Auto Scaling Group añade instancias EC2 automáticamente cuando la CPU promedio supera el umbral, y el ALB reparte el tráfico entre todas las instancias sanas.
2. **Base de datos:** ante mayor carga de lectura se puede añadir una **Read Replica** de RDS; ante mayor carga general se puede aumentar la clase de instancia (vertical) sin downtime prolongado.
3. **Almacenamiento:** S3 escala automáticamente sin intervención (no tiene límite práctico de capacidad).
4. **Cache (mejora futura):** se recomienda agregar Amazon CloudFront + ElastiCache para reducir carga en EC2/RDS en picos de tráfico.

## 4. Limitaciones conocidas (AWS Academy)
- El Learner Lab de AWS Academy limita la duración de la sesión y algunos servicios (Multi-AZ RDS, ciertos tipos de instancia, ACM completo, Route53) pueden no estar disponibles o tener cuotas reducidas.
- Cualquier restricción encontrada durante el despliegue debe documentarse aquí y en el README con la evidencia correspondiente (captura del error/límite).
