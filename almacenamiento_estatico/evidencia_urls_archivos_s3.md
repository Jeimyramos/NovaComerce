# Evidencia — Archivos Estáticos Sirviéndose desde S3

> Completar con datos y capturas reales. Cada captura debe mostrar nombre del estudiante y hora del sistema.

## 1. Configuración del bucket
- **Bucket:** `wp-static-media-phol`
- **Captura:** `evidencias/capturas_servicios/11_bucket_config_principal.png`
- **Debe mostrarse:** Block Public Access, versionado habilitado, regla de ciclo de vida.

## 2. Integración WordPress + S3 (plugin)
- **Plugin usado:** WP Offload Media Lite (o equivalente, indicar cuál)
- **Captura:** `evidencias/capturas_servicios/12_plugin_configurado.png`
- **Debe mostrarse:** pantalla de configuración del plugin con el bucket seleccionado y el método de autenticación (IAM Role).

## 3. Archivos de prueba subidos

| # | Tipo de archivo | Nombre del archivo | URL servida (debe ser dominio S3) | ¿Carga correctamente? |
|---|---|---|---|---|
| 1 | Imagen (.jpg/.png) | `<nombre>` | `https://wp-static-media-phol.s3.amazonaws.com/wp-content/uploads/...` | `<Sí/No>` |
| 2 | Documento (.pdf) | `<nombre>` | `https://wp-static-media-phol.s3.amazonaws.com/wp-content/uploads/...` | `<Sí/No>` |
| 3 | Otro estático (.docx/.svg) | `<nombre>` | `https://wp-static-media-phol.s3.amazonaws.com/wp-content/uploads/...` | `<Sí/No>` |

- **Captura archivo 1:** `evidencias/capturas_servicios/13_archivo_imagen_s3.png`
- **Captura archivo 2:** `evidencias/capturas_servicios/14_archivo_pdf_s3.png`
- **Captura archivo 3:** `evidencias/capturas_servicios/15_archivo_otro_s3.png`

## 4. Verificación en la consola S3
- **Captura:** `evidencias/capturas_servicios/16_objetos_en_bucket.png`
- **Debe mostrarse:** los 3 objetos listados dentro del bucket, con su ruta `wp-content/uploads/...`.

## 5. Evidencia en una entrada publicada
- **Entrada:** `<título de la entrada de prueba>`
- **Captura:** `evidencias/capturas_servicios/17_entrada_con_imagen_s3.png`
- **Debe mostrarse:** la entrada publicada en el sitio, con la imagen visible, y (opcional) el código fuente de la página (`Ctrl+U` o clic derecho → "Inspeccionar") mostrando que el `<img src="...">` apunta al dominio de S3.

## 6. Conclusión de la validación
`<Completar: confirmar si los 3 archivos se sirven correctamente desde S3 y no desde el disco local de las instancias EC2, y cualquier observación relevante (por ejemplo, si se usó la opción A o B de acceso descrita en configuracion_s3_wordpress.md).>`
