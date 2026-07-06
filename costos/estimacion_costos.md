# Estimación de Costos Mensuales — Arquitectura Inicial

> Precios de referencia us-east-1 (verificar con AWS Pricing Calculator / Cost Explorer al momento del despliegue, ya que pueden variar).

| Servicio | Configuración | Costo estimado mensual (USD) |
|---|---|---|
| EC2 (2x t3.micro) | On-Demand, 730h/mes c/u | ~$15.20 (2 x $7.60) |
| Application Load Balancer | 1 ALB + LCU básicas | ~$16.50 |
| NAT Gateway | 1 NAT GW + procesamiento de datos (~10 GB) | ~$33.00 |
| RDS MySQL (db.t3.micro) | 20 GB gp2, Single-AZ, backups 7 días | ~$25.00 |
| S3 | 5 GB almacenamiento + solicitudes moderadas | ~$1.00 |
| CloudWatch | 1 dashboard + 2 alarmas + métricas estándar | ~$3.00 |
| Transferencia de datos saliente | ~10 GB/mes | ~$0.90 |
| **Total estimado** | | **≈ $94.60 / mes** |

## Componentes de mayor costo
1. **NAT Gateway** (~35% del total): cobra por hora de disponibilidad + por GB procesado, incluso con poco tráfico.
2. **RDS** (~26%): el motor administrado y el almacenamiento con backups son el segundo mayor rubro.
3. **ALB** (~17%): costo fijo por hora más LCU (Load Balancer Capacity Units).

## Nota sobre AWS Academy
En el Learner Lab no se realizan cobros reales (se usa crédito del laboratorio), pero esta estimación representa el costo que tendría la arquitectura en una cuenta de producción, tal como pide la rúbrica.
