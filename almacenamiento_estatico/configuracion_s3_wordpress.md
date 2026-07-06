# Configuración de Almacenamiento Estático (S3) para WordPress

Este documento detalla cómo Comercial Nova almacena los archivos estáticos de WordPress (imágenes, documentos, adjuntos) en Amazon S3 en lugar del disco local de las instancias EC2, cumpliendo el requisito reforzado de la variante del caso de estudio.

## 1. Por qué S3 para archivos estáticos (justificación)
- Las instancias EC2 son **efímeras** (el Auto Scaling Group puede reemplazarlas en cualquier momento) → si los medios se guardaran solo en el disco local, se perderían al reemplazar una instancia, y además cada instancia tendría una copia distinta (inconsistencia entre EC2 #1 y #2).
- S3 ofrece **durabilidad de 11 nueves**, acceso concurrente desde ambas instancias, y separa el ciclo de vida del contenido del ciclo de vida del cómputo.
- Permite aplicar **políticas de ciclo de vida** (archivos poco usados a Standard-IA) sin tocar la capa de aplicación.

## 2. Bucket dedicado
- **Nombre:** `wp-static-media-phol` (bucket exclusivo para archivos estáticos, separado de cualquier bucket de backups si se usa uno adicional).
- **Acceso:** privado por defecto (Block Public Access activo en las 4 opciones).
- **Versionado:** habilitado (protege contra sobrescritura/eliminación accidental).
- **Cifrado:** SSE-S3 (AES256) por defecto.
- **Ciclo de vida:** objetos migran a `STANDARD_IA` a los 30 días (ver `infraestructura/scripts/04_s3.sh`, ya configurado).

Creación (reutiliza el script existente, ajustando el nombre del bucket):
```bash
./infraestructura/scripts/04_s3.sh
```

## 3. Integración WordPress → S3

### Opción recomendada: plugin **WP Offload Media Lite**
1. En `/wp-admin` → Plugins → Add New → buscar "WP Offload Media Lite" → Install → Activate.
2. Ir a **Settings → Offload Media**.
3. Método de autenticación: **"Use IAM instance role"** (no se ingresan Access Keys manualmente; usa el rol `EC2-WordPress-Role` ya asociado a las instancias — esto mantiene el principio de mínimo privilegio).
4. Bucket: seleccionar `wp-static-media-phol`.
5. Región: `us-east-1` (o la usada en el resto del proyecto).
6. Activar la opción **"Remove Files From Server"** (los archivos quedan solo en S3, no duplicados en el disco de EC2) — opcional, pero recomendado para consistencia real entre instancias.
7. Guardar configuración.

### Flujo resultante
- Cuando un usuario sube un archivo desde la Biblioteca de Medios de WordPress, el plugin lo envía automáticamente a S3 usando las credenciales temporales del rol IAM de la instancia.
- WordPress reescribe las URLs de esos archivos para que apunten directamente al dominio de S3 (o CloudFront si se configura), por ejemplo:
  `https://wp-static-media-phol.s3.amazonaws.com/wp-content/uploads/2026/07/imagen.jpg`

## 4. Estrategia de acceso (privado + permisos mínimos)
- El bucket **no es público**; el acceso de lectura a los objetos se resuelve de una de estas dos formas (elegir una y documentarla):
  - **(A) URLs firmadas/objeto por objeto con ACL de lectura pública solo en el prefijo `uploads/`** — si se requiere que el público vea las imágenes del sitio sin autenticación, se aplica una política de bucket que permite `s3:GetObject` únicamente sobre `arn:aws:s3:::wp-static-media-phol/wp-content/uploads/*`, mantiniendo todo lo demás privado.
  - **(B, más segura) Amazon CloudFront** delante del bucket privado, usando Origin Access Control (OAC), de modo que el bucket permanece 100% privado y solo CloudFront puede leerlo. *(Recomendado como mejora futura si el tiempo del laboratorio lo permite.)*
- **Carga (escritura):** solo mediante el rol IAM `EC2-WordPress-Role`, con permisos `s3:PutObject` limitados a ese bucket — ninguna credencial de acceso se hardcodea en WordPress ni en el repositorio.

Política de bucket ejemplo (opción A, lectura pública solo en `/uploads/*`):
```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicReadUploadsOnly",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::wp-static-media-phol/wp-content/uploads/*"
  }]
}
```

## 5. Validación (3 archivos de prueba obligatorios)
Subir desde la Biblioteca de Medios de WordPress:
1. Una imagen `.jpg` o `.png`.
2. Un documento `.pdf`.
3. Otro archivo estático (por ejemplo `.docx` o `.svg`).

Para cada uno, confirmar:
- El objeto aparece en el bucket S3 (consola S3 → verificar el objeto y su ruta).
- La URL del archivo (la que WordPress muestra en la Biblioteca de Medios) apunta al dominio de S3, no a la IP/DNS de una instancia EC2.
- Abrir esa URL directamente en el navegador y confirmar que carga el archivo.

Ver el detalle de evidencia en [`evidencia_urls_archivos_s3.md`](evidencia_urls_archivos_s3.md).
