#!/bin/bash
# =========================================================
# 03_rds.sh — Crea el DB Subnet Group y la instancia RDS MySQL
# =========================================================
set -e

SUBNET_PRIV_DB_A="<SUBNET_PRIV_DB_A>"
SUBNET_PRIV_DB_B="<SUBNET_PRIV_DB_B>"
SG_RDS="<SG_RDS>"
DB_PASSWORD="<DEFINIR_PASSWORD_SEGURO>"

echo ">> Creando DB Subnet Group..."
aws rds create-db-subnet-group \
  --db-subnet-group-name nova-db-subnet-group \
  --db-subnet-group-description "Subredes privadas para RDS" \
  --subnet-ids $SUBNET_PRIV_DB_A $SUBNET_PRIV_DB_B

echo ">> Creando instancia RDS MySQL..."
aws rds create-db-instance \
  --db-instance-identifier nova-wp-db \
  --db-instance-class db.t3.micro \
  --engine mysql \
  --engine-version 8.0 \
  --master-username admin \
  --master-user-password "$DB_PASSWORD" \
  --allocated-storage 20 \
  --storage-type gp2 \
  --db-name wordpress \
  --vpc-security-group-ids $SG_RDS \
  --db-subnet-group-name nova-db-subnet-group \
  --backup-retention-period 7 \
  --preferred-backup-window "03:00-04:00" \
  --no-publicly-accessible \
  --storage-encrypted

echo ">> Esperando a que RDS esté disponible (varios minutos)..."
aws rds wait db-instance-available --db-instance-identifier nova-wp-db

aws rds describe-db-instances --db-instance-identifier nova-wp-db \
  --query 'DBInstances[0].Endpoint.Address' --output text
