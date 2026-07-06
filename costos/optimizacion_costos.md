# Optimización de Costos

## Acciones concretas propuestas

### 1. Rightsizing de instancias EC2
Monitorear CPUUtilization durante 2 semanas; si el promedio se mantiene bajo 20%, migrar de `t3.micro` a `t3.nano` o ajustar el mínimo del Auto Scaling Group a 1 instancia fuera de horario laboral.
**Ahorro estimado:** ~30-40% del costo de cómputo (~$5/mes).

### 2. S3 Intelligent-Tiering / lifecycle a Standard-IA y Glacier
Mover automáticamente medios poco accedidos a Standard-IA después de 30 días y a Glacier después de 90 días (ya configurado en `04_s3.sh`).
**Ahorro estimado:** hasta 40% del costo de almacenamiento S3 a mediano plazo.

### 3. Horarios de apagado para entornos no productivos
Si existe un entorno de staging/pruebas, apagar las instancias EC2 y detener RDS fuera de horario laboral (noches/fines de semana) usando AWS Instance Scheduler o una regla de EventBridge + Lambda.
**Ahorro estimado:** hasta 65% en el entorno no productivo (pagar solo ~10h/día en vez de 24h).

### 4. Reemplazar NAT Gateway por NAT Instance (solo si el tráfico es bajo) o eliminarlo si no se requiere salida a internet desde las subredes privadas
Si las instancias no necesitan descargar actualizaciones frecuentes, evaluar un VPC Endpoint para S3 (gratis) en vez de rutear ese tráfico por el NAT Gateway.
**Ahorro estimado:** ~$10-15/mes al reducir el procesamiento de datos por el NAT GW.

### 5. Reserva de capacidad (Savings Plans / Reserved Instances) a mediano plazo
Una vez validada la carga base en producción, contratar Savings Plans de 1 año para EC2 y RDS Reserved Instances.
**Ahorro estimado:** 30-40% sobre el precio On-Demand.

## Comparación: Arquitectura Inicial vs. Optimizada

| Rubro | Inicial (On-Demand, sin optimizar) | Optimizada (rightsizing + lifecycle + horarios) |
|---|---|---|
| EC2 | $15.20 | $9.00 |
| ALB | $16.50 | $16.50 |
| NAT Gateway | $33.00 | $20.00 (VPC Endpoint S3 + menor tráfico) |
| RDS | $25.00 | $18.00 (apagado en entorno no prod, si aplica) |
| S3 | $1.00 | $0.60 (lifecycle) |
| CloudWatch | $3.00 | $3.00 |
| **Total** | **≈ $94.60** | **≈ $67.10** |

**Ahorro proyectado: ~29% mensual** manteniendo disponibilidad y rendimiento para el tráfico esperado.
