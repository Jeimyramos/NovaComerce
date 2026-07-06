# Monitoreo y Alertamiento — CloudWatch

## 1. Dashboard
Crear un dashboard llamado `nova-wordpress-dashboard` con los siguientes widgets:

| Widget | Métrica | Namespace | Dimensión |
|---|---|---|---|
| CPU EC2 | `CPUUtilization` | `AWS/EC2` | Por instancia (Auto Scaling Group) |
| Red EC2 | `NetworkIn` / `NetworkOut` | `AWS/EC2` | Por instancia |
| CPU RDS | `CPUUtilization` | `AWS/RDS` | `DBInstanceIdentifier=nova-wp-db` |
| Conexiones RDS | `DatabaseConnections` | `AWS/RDS` | `DBInstanceIdentifier=nova-wp-db` |
| Almacenamiento RDS | `FreeStorageSpace` | `AWS/RDS` | `DBInstanceIdentifier=nova-wp-db` |
| Salud ALB | `HealthyHostCount` / `UnHealthyHostCount` | `AWS/ApplicationELB` | Target Group |

Comando CLI de referencia para crear el dashboard:

```bash
aws cloudwatch put-dashboard --dashboard-name nova-wordpress-dashboard --dashboard-body file://dashboard.json
```

## 2. Alarma configurada (obligatoria)

**Alarma: `CPU-Alta-EC2`**
- Métrica: `CPUUtilization` (namespace `AWS/EC2`)
- Umbral: `> 70%` durante 2 períodos consecutivos de 5 minutos
- Acción: notificar vía SNS (correo del equipo) y disparar la política de escalado del Auto Scaling Group

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name "CPU-Alta-EC2" \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 300 \
  --threshold 70 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2 \
  --alarm-actions <ARN_SNS_TOPIC> \
  --dimensions Name=AutoScalingGroupName,Value=nova-wp-asg
```

**Alarma adicional recomendada: `Almacenamiento-Bajo-RDS`**
- Métrica: `FreeStorageSpace` < 2 GB → notificación preventiva antes de quedarse sin espacio.

## 3. Evidencia requerida
- [ ] Captura del dashboard con las métricas visibles.
- [ ] Captura de la alarma configurada mostrando el umbral y su estado (`OK` / `ALARM`).
- [ ] Captura de una notificación generada (si se llegó a disparar la alarma en pruebas de carga).
