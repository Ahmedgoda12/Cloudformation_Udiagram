#!/bin/bash
# =============================================================
# update.sh — Update an existing Udagram stack
# Run from the starter/ folder:
#   bash update.sh <network|app|all> [region]
# region defaults to us-east-1
# =============================================================

set -e

TARGET=${1:-all}
REGION=${2:-us-east-1}
NETWORK_STACK="udagram-network"
APP_STACK="udagram-app"

echo "=================================================="
echo " Udagram — Update Infrastructure"
echo " Target : $TARGET"
echo " Region : $REGION"
echo "=================================================="

update_network() {
  echo ""
  echo "Updating network stack: $NETWORK_STACK ..."
  aws cloudformation update-stack \
    --stack-name "$NETWORK_STACK" \
    --template-body file://network.yml \
    --parameters file://network-parameters.json \
    --region "$REGION" \
    --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM

  echo "Waiting for network stack update..."
  aws cloudformation wait stack-update-complete \
    --stack-name "$NETWORK_STACK" \
    --region "$REGION"
  echo "Network stack updated."
}

update_app() {
  echo ""
  echo "Updating application stack: $APP_STACK ..."
  aws cloudformation update-stack \
    --stack-name "$APP_STACK" \
    --template-body file://udagram.yml \
    --parameters file://udagram-parameters.json \
    --region "$REGION" \
    --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM

  echo "Waiting for application stack update..."
  aws cloudformation wait stack-update-complete \
    --stack-name "$APP_STACK" \
    --region "$REGION"
  echo "Application stack updated."
}

case "$TARGET" in
  network) update_network ;;
  app)     update_app ;;
  all)     update_network && update_app ;;
  *)
    echo "Unknown target '$TARGET'. Use: network | app | all"
    exit 1
    ;;
esac

echo ""
echo "=================================================="
echo " Update complete."
echo "=================================================="
