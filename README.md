# Caso de Estudio Final (Variante) — Implementación de WordPress en AWS
## Comercial Nova — Curso de Virtualización de Servicios Tecnológicos, UPeU
### Incluye requisito reforzado de almacenamiento de archivos estáticos en Amazon S3

## 1. Integrantes y roles
| Nombre | Rol en el proyecto |
|---|---|
| Yohan (UPeU, Filial Juliaca) | Arquitectura completa: red, cómputo, base de datos, almacenamiento, seguridad, monitoreo y despliegue |

## 2. Problema planteado y alcance
Comercial Nova necesita un portal web corporativo en WordPress, desplegado en AWS, con alta disponibilidad, seguridad, escalabilidad y control de costos. Este repositorio documenta el diseño, despliegue y evidencias de una arquitectura que cumple esos cuatro objetivos usando servicios administrados de AWS (EC2, RDS, S3, ALB/Auto Scaling, IAM, CloudWatch).

## 3. Arquitectura propuesta (resumen)
Arquitectura de 3 capas sobre una VPC segmentada en 2 zonas de disponibilidad:
- **Capa web/app:** 2 instancias EC2 con WordPress detrás de un Application Load Balancer, gestionadas por un Auto Scaling Group (min 2, max 4, escalado por CPU).
- **Capa de datos:** Amazon RDS MySQL en subred privada, con backups automáticos.
- **Almacenamiento:** Bucket S3 privado para medios/backups, con versionado y ciclo de vida.
- **Seguridad:** Security Groups por capa, IAM con mínimo privilegio, cifrado en reposo y en tránsito.
- **Monitoreo:** Dashboard y alarma de CPU en CloudWatch.

📎 Diagrama completo: [`arquitectura/diagrama.png`](arquitectura/diagrama.png)
📎 Justificación técnica detallada: [`arquitectura/justificacion_arquitectura.md`](arquitectura/justificacion_arquitectura.md)

## 4. Servicios cloud utilizados y por qué
| Servicio | Por qué se usó |
|---|---|
| Amazon VPC | Aislar y segmentar la red en capas públicas/privadas |
| Amazon EC2 | Ejecutar el stack de WordPress (Apache/PHP) |
| Application Load Balancer + Auto Scaling | Alta disponibilidad, balanceo de carga y autoescalado |
| Amazon RDS (MySQL) | Base de datos administrada, con backups automáticos, separada de la capa de app |
| Amazon S3 (bucket dedicado `wp-static-media`) | Almacenamiento durable de **archivos estáticos de WordPress** (imágenes, PDFs, adjuntos) vía plugin, accesible desde cualquier instancia del ASG |
| IAM | Control de acceso de mínimo privilegio, sin uso de root |
| CloudWatch | Observabilidad y alertamiento operacional |

## 5. Pasos para desplegar / reproducir
1. Configurar AWS CLI con las credenciales del Learner Lab (`aws configure`).
2. Ejecutar en orden los scripts de `infraestructura/scripts/`:
   1. `01_red.sh` — VPC, subredes, IGW, NAT Gateway.
   2. `02_security_groups.sh` — Security Groups.
   3. `03_rds.sh` — Instancia RDS MySQL.
   4. `04_s3.sh` — Bucket S3.
   5. `05_iam.sh` — Rol IAM para EC2.
3. Lanzar las instancias EC2 y configurar WordPress según [`wordpress/instalacion_configuracion.md`](wordpress/instalacion_configuracion.md).
3.1. Instalar y configurar el plugin de integración S3 según [`almacenamiento_estatico/configuracion_s3_wordpress.md`](almacenamiento_estatico/configuracion_s3_wordpress.md), y subir los 3 archivos de prueba.
4. Crear el Target Group, ALB y Auto Scaling Group (consola o CLI).
5. Configurar el dashboard y la alarma según [`monitoreo/alertas_configuradas.md`](monitoreo/alertas_configuradas.md).
6. Registrar todos los IDs generados en [`aws/inventario_recursos_aws.md`](aws/inventario_recursos_aws.md).

## 6. URL / evidencia de acceso al WordPress desplegado
- **URL pública (DNS del ALB):** `http://novaalbwp-458788297.us-east-1.elb.amazonaws.com`
- Ver evidencia completa en [`wordpress/evidencia_publicacion_contenido.md`](wordpress/evidencia_publicacion_contenido.md).

## 7. Evidencias de funcionamiento
Ver [`evidencias/pruebas_funcionamiento.md`](evidencias/pruebas_funcionamiento.md) y las capturas en `evidencias/capturas_servicios/`.

## 8. Estrategia de seguridad, monitoreo y costos
- **Seguridad:** ver [`seguridad/matriz_accesos.md`](seguridad/matriz_accesos.md).
- **Monitoreo:** ver [`monitoreo/alertas_configuradas.md`](monitoreo/alertas_configuradas.md).
- **Costos:** ver [`costos/estimacion_costos.md`](costos/estimacion_costos.md) y [`costos/optimizacion_costos.md`](costos/optimizacion_costos.md).

## 9. Evidencias específicas de AWS (VPC, EC2, S3, RDS, IAM, CloudWatch)
Ver [`aws/inventario_recursos_aws.md`](aws/inventario_recursos_aws.md) y [`aws/evidencias_ec2_s3_rds_cloudwatch.md`](aws/evidencias_ec2_s3_rds_cloudwatch.md).

## 9.1 Evidencia de integración WordPress + S3 para archivos estáticos
Requisito reforzado de esta variante: los archivos estáticos (imágenes, PDFs, adjuntos) se almacenan en un bucket S3 dedicado (`wp-static-media`) vía plugin de offload, no en el disco local de las instancias EC2.
- Configuración técnica: [`almacenamiento_estatico/configuracion_s3_wordpress.md`](almacenamiento_estatico/configuracion_s3_wordpress.md)
- Evidencia de los 3 archivos de prueba y sus URLs servidas desde S3: [`almacenamiento_estatico/evidencia_urls_archivos_s3.md`](almacenamiento_estatico/evidencia_urls_archivos_s3.md)

## 10. Limitaciones conocidas y mejoras futuras
**Limitaciones (AWS Academy Learner Lab) encontradas durante el despliegue:**
- No fue posible crear roles IAM personalizados (`iam:CreateRole` bloqueado); se usó el rol predeterminado `LabInstanceProfile` para las instancias EC2 en su lugar.
- No se pudo activar el Monitoreo Mejorado de RDS (bloqueo de creación del rol `rds-monitoring-role`); se usó el monitoreo estándar de CloudWatch, que cumple igualmente el requisito de observabilidad.
- El validador automático de políticas de S3 (Access Analyzer) no está disponible en el laboratorio; la política de bucket se guardó y verificó manualmente sin esa validación.
- La sesión del Learner Lab tiene un límite de horas; al expirar, las instancias EC2 se detienen automáticamente (no así RDS). Se documentó el reinicio de instancias como parte del proceso operativo normal en este entorno.
- `EC2 Instance Connect Endpoint` presentó fallas de conexión intermitentes; se usó `AWS Systems Manager Session Manager` como alternativa (adicionalmente más segura, ya que no requiere abrir el puerto 22 a ninguna IP).

**Mejoras futuras:**
- Agregar Amazon CloudFront como CDN y capa de caché frente al ALB, permitiendo mantener el bucket S3 100% privado (opción B documentada en `almacenamiento_estatico/configuracion_s3_wordpress.md`).
- Agregar Amazon ElastiCache (Redis) para cache de objetos de WordPress.
- Migrar a RDS Multi-AZ y Read Replicas en un entorno de producción real (no disponible/limitado en este laboratorio).
- Automatizar el despliegue completo con Terraform o CloudFormation (los scripts de `infraestructura/scripts/` sirven de base para ello).
- Implementar CI/CD para despliegue de actualizaciones de WordPress sin downtime.
- Crear roles IAM de mínimo privilegio personalizados (en vez de `LabInstanceProfile`) en una cuenta de producción sin las restricciones del laboratorio académico.

## 11. Lecciones aprendidas
- Las llaves de autenticación (`AUTH_KEY`, `SECURE_AUTH_KEY`, etc.) deben ser idénticas en todas las instancias EC2 detrás del Load Balancer. Al generarse distintas por instancia, las cookies de sesión no eran válidas entre instancias, causando fallos de login intermitentes al alternar el balanceo de carga entre ellas. Se resolvió igualando las 8 llaves en `wp-config.php` de ambas instancias (y luego incluyéndolas ya unificadas en el Launch Template del Auto Scaling Group).
- Una imagen previamente offloaded a S3 mostró un enlace roto al insertarse desde la Biblioteca de Medios en una entrada nueva, posiblemente por un desfase de sincronización tras habilitar la opción "Remove Local Media" del plugin. Se resolvió subiendo una imagen nueva directamente en el editor de la entrada, la cual se offload correctamente a S3 y se muestra sin problemas.
- AWS Academy Learner Lab impone varias restricciones de permisos IAM (`iam:CreateRole`, monitoreo mejorado de RDS, Access Analyzer de S3) que obligaron a usar roles predeterminados del laboratorio (`LabInstanceProfile`) en lugar de roles personalizados, y a omitir la validación automática de políticas de bucket. Estas limitaciones se documentaron en `seguridad/matriz_accesos.md`.
- El Auto Scaling Group, una vez integrado con el Launch Template (que ya incluía la configuración completa de `wp-config.php`), lanzó instancias funcionales sin intervención manual — validando que la configuración inicial hecha a mano en las instancias de prueba (`nova-wp-1`, `nova-wp-2`) se trasladó correctamente al proceso automatizado.

---
**Fecha límite de entrega:** 10:00 a.m. del 06 de julio de 2026.
**Curso:** Virtualización de Servicios Tecnológicos — UPeU, Filial Juliaca.
