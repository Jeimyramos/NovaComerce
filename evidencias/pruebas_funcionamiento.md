# Pruebas de Funcionamiento

| # | Prueba | Resultado esperado | Resultado obtenido | Captura |
|---|---|---|---|---|
| 1 | Acceso al sitio vía DNS del ALB | Sitio WordPress carga correctamente | `<pendiente>` | `capturas_servicios/06_sitio_online.png` |
| 2 | Instalación de WordPress | Wizard completa sin errores | `<pendiente>` | `capturas_servicios/01_instalacion_completada.png` |
| 3 | Login en `/wp-admin` | Acceso exitoso al panel | `<pendiente>` | `capturas_servicios/02_panel_admin.png` |
| 4 | Publicación de entrada | Entrada visible públicamente | `<pendiente>` | `capturas_servicios/03_entrada_publicada.png` |
| 5 | Balanceo de carga (recargar varias veces) | Respuestas alternan entre EC2 #1 y #2 | `<pendiente>` | `capturas_servicios/04_balanceo_carga.png` |
| 6 | Caída simulada de una instancia (stop EC2) | ASG la reemplaza, sitio sigue disponible | `<pendiente>` | `capturas_servicios/07_autohealing.png` |
| 7 | Subida de archivo a medios | Archivo visible en bucket S3 | `<pendiente>` | `capturas_servicios/05_medios_s3.png` |
| 8 | Conexión EC2 → RDS | Conexión exitosa desde consola/CLI | `<pendiente>` | `capturas_servicios/08_conexion_rds.png` |
| 9 | Alarma de CPU (prueba de carga con `stress` o `ab`) | Alarma pasa a estado `ALARM` y ASG escala | `<pendiente>` | `capturas_servicios/09_alarma_disparada.png` |
| 10 | Backup automático de RDS | Snapshot automático visible en consola | `<pendiente>` | `capturas_servicios/10_backup_rds.png` |
| 11 | Subida de 3 archivos estáticos (imagen, PDF, otro) desde WordPress | Objetos visibles en bucket `wp-static-media` | `<pendiente>` | `capturas_servicios/13_15_archivos_s3.png` |
| 12 | Apertura directa de URL de archivo estático | URL con dominio S3 carga el archivo correctamente | `<pendiente>` | `capturas_servicios/16_objetos_en_bucket.png` |
| 13 | Entrada publicada con imagen alojada en S3 | Imagen visible en el sitio, servida desde dominio S3 | `<pendiente>` | `capturas_servicios/17_entrada_con_imagen_s3.png` |

## Lecciones aprendidas
_(Completar al finalizar el despliegue: qué funcionó, qué restricciones de AWS Academy se encontraron, qué se haría diferente en un entorno productivo real.)_
