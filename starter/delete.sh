#!/bin/bash
# =============================================================
# delete.sh — Tear down Udagram infrastructure
# Run from the starter/ folder:  bash delete.sh [region]
# region defaults to us-east-1
# =============================================================

set -e

REGION=${1:-us-east-1}
NETWORK_STACK="udagram-network"
APP_STACK="udagram-app"

echo "=================================================="
echo " Udagram — Delete Infrastructure"
echo " Region : $REGION"
echo "=================================================="

# ── 1. Empty S3 bucket first (required before stack delete)
echo ""
echo "[0/2] Emptying S3 bucket..."

BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$APP_STACK" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='S3BucketName'].OutputValue" \
  --output text 2>/dev/null || echo "")

if [ -n "$BUCKET_NAME" ] && [ "$BUCKET_NAME" != "None" ]; then
  echo "      Emptying: $BUCKET_NAME"
  aws s3 rm "s3://$BUCKET_NAME" --recursive --region "$REGION" || true
  echo "      Bucket emptied."
else
  echo "      Could not find bucket name, skipping."
fi

# ── 2. Delete Application Stack ───────────────────────
echo ""
echo "[1/2] Deleting application stack: $APP_STACK ..."

aws cloudformation delete-stack \
  --stack-name "$APP_STACK" \
  --region "$REGION"

echo "      Waiting for application stack deletion..."
aws cloudformation wait stack-delete-complete \
  --stack-name "$APP_STACK" \
  --region "$REGION"

echo "      Application stack deleted."

# ── 3. Delete Network Stack ───────────────────────────
echo ""
echo "[2/2] Deleting network stack: $NETWORK_STACK ..."

aws cloudformation delete-stack \
  --stack-name "$NETWORK_STACK" \
  --region "$REGION"

echo "      Waiting for network stack deletion..."
aws cloudformation wait stack-delete-complete \
  --stack-name "$NETWORK_STACK" \
  --region "$REGION"

echo "      Network stack deleted."

echo ""
echo "=================================================="
echo " All Udagram infrastructure deleted."
echo "=================================================="
