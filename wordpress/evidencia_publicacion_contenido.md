# Evidencia de Publicación de Contenido en WordPress

> Completar esta plantilla con capturas reales una vez desplegado el sitio. Cada captura debe mostrar el nombre del estudiante y la hora del sistema visibles (por ejemplo, con el reloj del sistema operativo o un widget/terminal abierto al costado).

## 1. Instalación completada
- **Captura:** `evidencias/capturas_servicios/01_instalacion_completada.png`
- **Descripción:** Pantalla final del asistente de instalación de WordPress mostrando "Éxito".

## 2. Acceso al panel de administración
- **Captura:** `evidencias/capturas_servicios/02_panel_admin.png`
- **Descripción:** Vista del escritorio de `/wp-admin` tras iniciar sesión.
- **Usuario administrador:** `<usuario>`
- **URL de acceso:** `http://<dns-del-alb>/wp-admin`

## 3. Entrada publicada
- **Captura:** `evidencias/capturas_servicios/03_entrada_publicada.png`
- **Título de la entrada:** `<título de prueba>`
- **URL pública:** `http://<dns-del-alb>/?p=<id>`
- **Descripción:** La entrada se guarda en RDS y es visible públicamente a través del ALB.

## 4. Verificación de balanceo de carga
- **Captura:** `evidencias/capturas_servicios/04_balanceo_carga.png`
- **Descripción:** Recargar la página varias veces y mostrar (por ejemplo, agregando el hostname/IP privada de la instancia en el footer temporalmente) que las respuestas provienen de ambas instancias EC2.

## 5. Medios en S3
- **Captura:** `evidencias/capturas_servicios/05_medios_s3.png`
- **Descripción:** Archivo subido desde la biblioteca de medios de WordPress, visible en el bucket S3 correspondiente.

## 6. Registro de trazabilidad
| Fecha/Hora | Acción | Responsable |
|---|---|---|
| `<fecha>` | Instalación de WordPress en EC2 #1 | `<nombre>` |
| `<fecha>` | Instalación de WordPress en EC2 #2 | `<nombre>` |
| `<fecha>` | Configuración de RDS y conexión | `<nombre>` |
| `<fecha>` | Publicación de entrada de prueba | `<nombre>` |
| `<fecha>` | Configuración de S3 para medios | `<nombre>` |
