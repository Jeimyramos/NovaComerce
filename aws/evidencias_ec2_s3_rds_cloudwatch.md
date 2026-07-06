# Evidencias de Servicios AWS

> Agregar las capturas reales en `evidencias/capturas_servicios/` y enlazarlas aquí. Todas las capturas deben mostrar el nombre del estudiante y la hora del sistema visibles.

## VPC y Subredes
- [ ] Captura de la VPC creada (Consola VPC → Your VPCs).
- [ ] Captura de las 6 subredes con sus AZ y CIDR.
- [ ] Captura de las tablas de rutas (pública y privada).

## EC2
- [ ] Captura de las 2 instancias EC2 en estado `running`.
- [ ] Captura del Security Group `nova-ec2-sg` con sus reglas.
- [ ] Captura del Auto Scaling Group (configuración min/max/deseado).
- [ ] Captura del Target Group con ambas instancias en estado `healthy`.

## S3
- [ ] Captura del bucket con Block Public Access activado.
- [ ] Captura de versionado habilitado.
- [ ] Captura del archivo de prueba subido y su URL/objeto en el bucket.

## RDS
- [ ] Captura de la instancia RDS en estado `available`.
- [ ] Captura de la configuración de backups automáticos (ventana y retención).
- [ ] Captura de una conexión exitosa desde una instancia EC2 (por ejemplo, vía `mysql -h <endpoint> -u admin -p`).

## CloudWatch
- [ ] Captura del dashboard con métricas de EC2 y RDS.
- [ ] Captura de la alarma `CPU-Alta-EC2` con su umbral configurado.
- [ ] Captura del historial de la alarma (estado OK/ALARM).

## IAM
- [ ] Captura del rol `EC2-WordPress-Role` (o el rol del laboratorio usado) y su política adjunta.

## S3 — Archivos Estáticos (requisito reforzado de esta variante)
- [ ] Captura del bucket `wp-static-media` con versionado, Block Public Access y lifecycle configurados.
- [ ] Captura del plugin de integración WordPress→S3 configurado (bucket + método de autenticación).
- [ ] Captura de los 3 archivos de prueba subidos, visibles como objetos en el bucket.
- [ ] Captura de cada URL de archivo abierta en el navegador, confirmando que el dominio es de S3 (no de la instancia EC2).
- [ ] Captura de una entrada publicada mostrando una imagen servida desde S3.
Ver detalle completo en [`almacenamiento_estatico/evidencia_urls_archivos_s3.md`](../almacenamiento_estatico/evidencia_urls_archivos_s3.md).
