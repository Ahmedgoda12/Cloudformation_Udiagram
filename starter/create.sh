#!/bin/bash
# =============================================================
# create.sh — Deploy Udagram infrastructure + upload static files
# Run from the starter/ folder:  bash create.sh [region]
# region defaults to us-east-1
# =============================================================

set -e

REGION=${1:-us-east-1}
NETWORK_STACK="udagram-network"
APP_STACK="udagram-app"

echo "=================================================="
echo " Udagram — Create Infrastructure"
echo " Region : $REGION"
echo "=================================================="

# ── 1. Deploy Network Stack ───────────────────────────
echo ""
echo "[1/4] Creating network stack: $NETWORK_STACK ..."

aws cloudformation create-stack \
  --stack-name "$NETWORK_STACK" \
  --template-body file://network.yml \
  --parameters file://network-parameters.json \
  --region "$REGION" \
  --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM

echo "      Waiting for network stack to complete..."
aws cloudformation wait stack-create-complete \
  --stack-name "$NETWORK_STACK" \
  --region "$REGION"

echo "      Network stack created."

# ── 2. Deploy Application Stack (S3 bucket only first) ──
# We deploy the full stack but upload files ASAP after
# the bucket is ready, before EC2 instances finish booting
echo ""
echo "[2/4] Creating application stack: $APP_STACK ..."

aws cloudformation create-stack \
  --stack-name "$APP_STACK" \
  --template-body file://udagram.yml \
  --parameters file://udagram-parameters.json \
  --region "$REGION" \
  --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM

# ── 3. Upload files to S3 as soon as bucket is ready ──
# Poll until bucket exists then upload immediately
# EC2 instances take ~3-5 min to boot — plenty of time
echo ""
echo "[3/4] Waiting for S3 bucket then uploading files..."

for i in $(seq 1 30); do
  BUCKET=$(aws cloudformation describe-stacks \
    --stack-name "$APP_STACK" \
    --region "$REGION" \
    --query "Stacks[0].Outputs[?OutputKey=='S3BucketName'].OutputValue" \
    --output text 2>/dev/null || echo "")

  if [ -n "$BUCKET" ] && [ "$BUCKET" != "None" ] && \
     aws s3 ls "s3://$BUCKET" --region "$REGION" > /dev/null 2>&1; then
    echo "      Bucket ready: $BUCKET"
    aws s3 cp website/index.html s3://$BUCKET/index.html
    aws s3 cp website/style.css  s3://$BUCKET/style.css
    aws s3 cp website/error.html s3://$BUCKET/error.html
    echo "      Files uploaded to S3."
    break
  fi

  echo "      Waiting for bucket... ($i/30)"
  sleep 20
done

# ── 4. Wait for full stack completion ─────────────────
echo ""
echo "[4/4] Waiting for application stack to finish..."

aws cloudformation wait stack-create-complete \
  --stack-name "$APP_STACK" \
  --region "$REGION"

echo "      Application stack created."

# ── Print outputs ─────────────────────────────────────
echo ""
echo "=================================================="
echo " Stack Outputs"
echo "=================================================="

echo ""
echo "[ Network Stack ]"
aws cloudformation describe-stacks \
  --stack-name "$NETWORK_STACK" \
  --region "$REGION" \
  --query "Stacks[0].Outputs" \
  --output table

echo ""
echo "[ Application Stack ]"
aws cloudformation describe-stacks \
  --stack-name "$APP_STACK" \
  --region "$REGION" \
  --query "Stacks[0].Outputs" \
  --output table

LB_URL=$(aws cloudformation describe-stacks \
  --stack-name "$APP_STACK" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='LoadBalancerURL'].OutputValue" \
  --output text)

echo ""
echo "=================================================="
echo " Udagram URL: $LB_URL"
echo "=================================================="
echo ""
echo " Note: Allow 3-5 minutes for EC2 instances to"
echo " pull files from S3 and pass health checks."
echo "=================================================="
