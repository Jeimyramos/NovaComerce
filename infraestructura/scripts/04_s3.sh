#!/bin/bash
# =========================================================
# 04_s3.sh — Crea el bucket S3 privado con versionado y ciclo de vida
# =========================================================
set -e

BUCKET_NAME="wp-static-media-phol"
REGION="us-east-1"

echo ">> Creando bucket..."
aws s3api create-bucket --bucket $BUCKET_NAME --region $REGION

echo ">> Bloqueando acceso público..."
aws s3api put-public-access-block --bucket $BUCKET_NAME --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo ">> Habilitando versionado..."
aws s3api put-bucket-versioning --bucket $BUCKET_NAME --versioning-configuration Status=Enabled

echo ">> Configurando cifrado por defecto (SSE-S3)..."
aws s3api put-bucket-encryption --bucket $BUCKET_NAME --server-side-encryption-configuration '{
  "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
}'

echo ">> Configurando ciclo de vida (Standard-IA a los 30 días, Glacier a los 90)..."
aws s3api put-bucket-lifecycle-configuration --bucket $BUCKET_NAME --lifecycle-configuration '{
  "Rules": [{
    "ID": "MediaLifecycle",
    "Status": "Enabled",
    "Filter": {},
    "Transitions": [
      {"Days": 30, "StorageClass": "STANDARD_IA"},
      {"Days": 90, "StorageClass": "GLACIER"}
    ]
  }]
}'

echo ">> Prueba de carga y recuperación..."
echo "archivo de prueba" > /tmp/prueba.txt
aws s3 cp /tmp/prueba.txt s3://$BUCKET_NAME/prueba.txt
aws s3 cp s3://$BUCKET_NAME/prueba.txt /tmp/prueba_descargada.txt
cat /tmp/prueba_descargada.txt

echo "BUCKET=$BUCKET_NAME"
