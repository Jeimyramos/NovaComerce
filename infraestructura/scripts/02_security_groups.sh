#!/bin/bash
# =========================================================
# 02_security_groups.sh — Crea los Security Groups con mínimo privilegio
# Requiere VPC_ID de 01_red.sh y TU_IP (para SSH restringido)
# =========================================================
set -e

VPC_ID="<VPC_ID>"          # reemplazar con el ID real
TU_IP="<TU_IP_PUBLICA>/32" # ej. 181.65.10.20/32

echo ">> SG para el ALB..."
SG_ALB=$(aws ec2 create-security-group --group-name sg-alb --description "ALB publico" \
  --vpc-id $VPC_ID --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_ALB --protocol tcp --port 80 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id $SG_ALB --protocol tcp --port 443 --cidr 0.0.0.0/0

echo ">> SG para EC2 (solo recibe del ALB, SSH restringido a tu IP)..."
SG_EC2=$(aws ec2 create-security-group --group-name sg-ec2 --description "EC2 WordPress" \
  --vpc-id $VPC_ID --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_EC2 --protocol tcp --port 80 --source-group $SG_ALB
aws ec2 authorize-security-group-ingress --group-id $SG_EC2 --protocol tcp --port 22 --cidr $TU_IP

echo ">> SG para RDS (solo recibe de EC2)..."
SG_RDS=$(aws ec2 create-security-group --group-name sg-rds --description "RDS MySQL" \
  --vpc-id $VPC_ID --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_RDS --protocol tcp --port 3306 --source-group $SG_EC2

echo "SG_ALB=$SG_ALB"
echo "SG_EC2=$SG_EC2"
echo "SG_RDS=$SG_RDS"
