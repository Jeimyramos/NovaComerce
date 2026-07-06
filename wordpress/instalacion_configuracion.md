# Instalación y Configuración de WordPress en EC2

Esta guía documenta paso a paso cómo desplegar WordPress sobre las instancias EC2 en AWS Academy Learner Lab. Reemplaza los valores entre `<>` por los reales de tu entorno y agrega tus capturas en `evidencias/capturas_servicios/`.

## 1. Prerrequisitos
- VPC, subredes públicas/privadas, Internet Gateway y NAT Gateway ya creados (ver `aws/inventario_recursos_aws.md`).
- Security Groups creados: `sg-alb`, `sg-ec2`, `sg-rds`.
- Instancia RDS MySQL ya disponible (ver sección RDS).

## 2. Lanzar la instancia EC2
1. AMI: Amazon Linux 2023 (o Amazon Linux 2).
2. Tipo: `t3.micro` (elegible en AWS Academy).
3. Subred: privada (AZ-A para la instancia 1, AZ-B para la instancia 2).
4. Security Group: `sg-ec2`.
5. Rol IAM asociado: `EC2-WordPress-Role` (permisos S3 mínimos, ver `seguridad/matriz_accesos.md`).
6. User data (arranque automático), ejemplo:

```bash
#!/bin/bash
dnf update -y
dnf install -y httpd php php-mysqlnd php-fpm php-gd php-mbstring php-xml wget unzip
systemctl enable httpd
systemctl start httpd
cd /var/www/html
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz --strip-components=1
rm -f latest.tar.gz
cp wp-config-sample.php wp-config.php
chown -R apache:apache /var/www/html
systemctl restart httpd
```

## 3. Configurar `wp-config.php`
Editar los datos de conexión a la base de datos apuntando al **endpoint de RDS**:

```php
define( 'DB_NAME', 'wordpress' );
define( 'DB_USER', '<usuario_rds>' );
define( 'DB_PASSWORD', '<password_rds>' );
define( 'DB_HOST', '<endpoint-rds>.rds.amazonaws.com' );
```

> Las credenciales reales NO deben subirse al repositorio. Usar variables de entorno o AWS Secrets Manager/Parameter Store en un entorno productivo; para este laboratorio, documentar en local y omitir el archivo con datos sensibles vía `.gitignore`.

## 4. Instalación vía navegador
1. Acceder a la URL del **Application Load Balancer** (no la IP de una instancia directamente).
2. Completar el asistente de instalación de WordPress: idioma, nombre del sitio, usuario administrador, contraseña, correo.
3. Iniciar sesión en `/wp-admin`.
4. Publicar una entrada de prueba para validar que el contenido se guarda en RDS y es visible desde ambas instancias (probar refrescando varias veces para ver el balanceo).

## 5. Persistencia de medios en S3 (opcional recomendado)
Para que las imágenes subidas sean visibles desde cualquier instancia del Auto Scaling Group (y no solo desde el disco local de la instancia donde se subieron):
1. Instalar el plugin **WP Offload Media Lite** (o similar).
2. Configurar el bucket S3 creado (ver `aws/inventario_recursos_aws.md`) usando el rol IAM de la instancia (no access keys hardcodeadas).
3. Verificar que un archivo subido en la biblioteca de medios aparece en el bucket S3.

## 6. Evidencia requerida (agregar capturas en `evidencias/`)
- [ ] Pantalla de instalación de WordPress completada.
- [ ] Panel de administración (`/wp-admin`) con el usuario creado.
- [ ] Al menos una entrada publicada, visible desde la URL pública del ALB.
- [ ] Archivo de medios subido, visible en el bucket S3.
- [ ] Nombre del estudiante y hora del sistema visibles en cada captura.
