#!/bin/bash
# =========================================================
# 01_red.sh — Crea VPC, subredes públicas/privadas, IGW y NAT Gateway
# Requiere: AWS CLI configurado (aws configure) con permisos del Learner Lab
# =========================================================
set -e

REGION="us-east-1"
VPC_CIDR="10.0.0.0/16"

echo ">> Creando VPC..."
VPC_ID=$(aws ec2 create-vpc --cidr-block $VPC_CIDR --region $REGION \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=nova-vpc}]' \
  --query 'Vpc.VpcId' --output text)
echo "VPC creada: $VPC_ID"

aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-support "{\"Value\":true}"
aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames "{\"Value\":true}"

echo ">> Creando Internet Gateway..."
IGW_ID=$(aws ec2 create-internet-gateway \
  --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=nova-igw}]' \
  --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 attach-internet-gateway --vpc-id $VPC_ID --internet-gateway-id $IGW_ID

echo ">> Creando subredes..."
SUBNET_PUB_A=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.1.0/24 \
  --availability-zone ${REGION}a --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-pub-a}]' \
  --query 'Subnet.SubnetId' --output text)
SUBNET_PUB_B=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.2.0/24 \
  --availability-zone ${REGION}b --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-pub-b}]' \
  --query 'Subnet.SubnetId' --output text)
SUBNET_PRIV_APP_A=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.11.0/24 \
  --availability-zone ${REGION}a --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-priv-app-a}]' \
  --query 'Subnet.SubnetId' --output text)
SUBNET_PRIV_APP_B=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.12.0/24 \
  --availability-zone ${REGION}b --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-priv-app-b}]' \
  --query 'Subnet.SubnetId' --output text)
SUBNET_PRIV_DB_A=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.21.0/24 \
  --availability-zone ${REGION}a --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-priv-db-a}]' \
  --query 'Subnet.SubnetId' --output text)
SUBNET_PRIV_DB_B=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.22.0/24 \
  --availability-zone ${REGION}b --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=nova-priv-db-b}]' \
  --query 'Subnet.SubnetId' --output text)

echo ">> Asignando IP pública automática a subredes públicas..."
aws ec2 modify-subnet-attribute --subnet-id $SUBNET_PUB_A --map-public-ip-on-launch
aws ec2 modify-subnet-attribute --subnet-id $SUBNET_PUB_B --map-public-ip-on-launch

echo ">> Creando NAT Gateway (en subred pública A)..."
EIP_ALLOC=$(aws ec2 allocate-address --domain vpc --query 'AllocationId' --output text)
NAT_ID=$(aws ec2 create-nat-gateway --subnet-id $SUBNET_PUB_A --allocation-id $EIP_ALLOC \
  --tag-specifications 'ResourceType=natgateway,Tags=[{Key=Name,Value=nova-nat}]' \
  --query 'NatGateway.NatGatewayId' --output text)
echo "Esperando a que el NAT Gateway esté disponible (puede tardar unos minutos)..."
aws ec2 wait nat-gateway-available --nat-gateway-ids $NAT_ID

echo ">> Creando tablas de rutas..."
RT_PUB=$(aws ec2 create-route-table --vpc-id $VPC_ID \
  --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=nova-rt-public}]' \
  --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-route --route-table-id $RT_PUB --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID
aws ec2 associate-route-table --route-table-id $RT_PUB --subnet-id $SUBNET_PUB_A
aws ec2 associate-route-table --route-table-id $RT_PUB --subnet-id $SUBNET_PUB_B

RT_PRIV=$(aws ec2 create-route-table --vpc-id $VPC_ID \
  --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=nova-rt-private}]' \
  --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-route --route-table-id $RT_PRIV --destination-cidr-block 0.0.0.0/0 --nat-gateway-id $NAT_ID
aws ec2 associate-route-table --route-table-id $RT_PRIV --subnet-id $SUBNET_PRIV_APP_A
aws ec2 associate-route-table --route-table-id $RT_PRIV --subnet-id $SUBNET_PRIV_APP_B
aws ec2 associate-route-table --route-table-id $RT_PRIV --subnet-id $SUBNET_PRIV_DB_A
aws ec2 associate-route-table --route-table-id $RT_PRIV --subnet-id $SUBNET_PRIV_DB_B

echo ">> Listo. Guarda estos IDs en aws/inventario_recursos_aws.md:"
echo "VPC_ID=$VPC_ID"
echo "IGW_ID=$IGW_ID"
echo "SUBNET_PUB_A=$SUBNET_PUB_A  SUBNET_PUB_B=$SUBNET_PUB_B"
echo "SUBNET_PRIV_APP_A=$SUBNET_PRIV_APP_A  SUBNET_PRIV_APP_B=$SUBNET_PRIV_APP_B"
echo "SUBNET_PRIV_DB_A=$SUBNET_PRIV_DB_A  SUBNET_PRIV_DB_B=$SUBNET_PRIV_DB_B"
echo "NAT_ID=$NAT_ID"
