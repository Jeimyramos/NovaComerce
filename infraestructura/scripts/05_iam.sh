#!/bin/bash
# =========================================================
# 05_iam.sh — Crea el rol IAM de mínimo privilegio para las instancias EC2
# Nota: en AWS Academy Learner Lab normalmente ya existe un rol "LabInstanceProfile"
# con permisos limitados; si no se puede crear roles nuevos, usar ese rol existente
# y documentarlo como restricción del laboratorio.
# =========================================================
set -e

BUCKET_NAME="<BUCKET_NAME>"

cat > /tmp/trust-policy.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "ec2.amazonaws.com"},
    "Action": "sts:AssumeRole"
  }]
}
EOF

cat > /tmp/s3-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": ["s3:GetObject", "s3:PutObject", "s3:ListBucket"],
    "Resource": [
      "arn:aws:s3:::${BUCKET_NAME}",
      "arn:aws:s3:::${BUCKET_NAME}/*"
    ]
  }]
}
EOF

aws iam create-role --role-name EC2-WordPress-Role --assume-role-policy-document file:///tmp/trust-policy.json
aws iam put-role-policy --role-name EC2-WordPress-Role --policy-name WP-S3-MinPriv --policy-document file:///tmp/s3-policy.json
aws iam create-instance-profile --instance-profile-name EC2-WordPress-Profile
aws iam add-role-to-instance-profile --instance-profile-name EC2-WordPress-Profile --role-name EC2-WordPress-Role

echo "Rol e instance profile creados: EC2-WordPress-Role / EC2-WordPress-Profile"
