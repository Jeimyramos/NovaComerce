# Matriz de Accesos y Seguridad

## 1. Principio de mínimo privilegio (IAM)

| Rol / Usuario | Servicio | Permisos otorgados | Justificación |
|---|---|---|---|
| `EC2-WordPress-Role` (Instance Profile de las EC2) | S3 | `s3:GetObject`, `s3:PutObject`, `s3:ListBucket` sobre el bucket del proyecto únicamente | Las instancias solo necesitan leer/escribir medios en el bucket específico, no administrar S3 ni acceder a otros buckets |
| `LabRole` / rol del Learner Lab | General (según restricción del laboratorio) | Predefinido por AWS Academy | En Academy no siempre se pueden crear roles IAM personalizados; se documenta como limitación si aplica |
| Estudiantes (consola) | Todos los servicios del proyecto | Acceso vía credenciales temporales del Learner Lab | No se usa la cuenta root para ninguna operación diaria |

**Reglas aplicadas:**
- Ningún recurso usa credenciales de la cuenta **root**.
- Ninguna política usa `"Action": "*"` ni `"Resource": "*"` salvo el rol predeterminado de laboratorio (fuera de nuestro control).
- Las claves de acceso (access keys) **no** se hardcodean en el código ni en `wp-config.php`; el acceso a S3 desde EC2 se hace vía IAM Role (credenciales temporales automáticas).

## 2. Security Groups (control de acceso de red)

| Security Group | Dirección | Puerto | Origen/Destino | Propósito |
|---|---|---|---|---|
| `nova-alb-sg` | Entrada | 80, 443 | `0.0.0.0/0` | Tráfico web público hacia el balanceador |
| `nova-ec2-sg` | Entrada | 80 | `nova-alb-sg` | Solo el ALB puede hablar con las instancias de aplicación |
| `nova-ec2-sg` | Entrada | 22 | IP del administrador (`/32`) | SSH restringido, no abierto a internet |
| `nova-rds-sg` | Entrada | 3306 | `nova-ec2-sg` | Solo las instancias de aplicación acceden a la base de datos |

## 3. Cifrado

| Recurso | Cifrado en reposo | Cifrado en tránsito |
|---|---|---|
| EBS de instancias EC2 | Sí (KMS por defecto) | — |
| RDS MySQL | Sí (`--storage-encrypted`) | Conexión TLS disponible (forzar `require_secure_transport` según motor) |
| Bucket S3 | Sí (SSE-S3 / AES256) | HTTPS obligatorio para acceso vía API/consola |
| ALB → Cliente | — | HTTPS (certificado ACM o autofirmado en laboratorio) |

## 4. Endurecimiento básico aplicado
- Subredes de aplicación y datos sin IP pública (acceso saliente solo vía NAT Gateway).
- SSH restringido por IP; se recomienda migrar a **AWS Systems Manager Session Manager** cuando esté disponible en el laboratorio, eliminando la necesidad de abrir el puerto 22.
- Bucket S3 con **Block Public Access** activado en las 4 opciones.
- Auto Scaling con health checks: instancias no saludables se reemplazan automáticamente (reduce ventanas de exposición por configuraciones corruptas).
- Contraseñas de WordPress y RDS con complejidad mínima de 12 caracteres, no reutilizadas entre entornos.

## 5. Limitaciones conocidas
- AWS Academy Learner Lab puede restringir la creación de roles/políticas IAM personalizadas; en ese caso se usa el rol predeterminado del laboratorio y se documenta aquí con evidencia (captura del error de permisos, si ocurre).
