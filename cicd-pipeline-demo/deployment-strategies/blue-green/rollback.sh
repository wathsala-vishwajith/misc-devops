#!/bin/bash

# Blue-Green Deployment Rollback Script
# Quick rollback to previous version

set -e

NAMESPACE=${NAMESPACE:-production}
SERVICE_NAME=${SERVICE_NAME:-app-service}

echo "========================================="
echo "Blue-Green Deployment Rollback"
echo "========================================="

# Get current version
CURRENT_VERSION=$(kubectl get service $SERVICE_NAME -n $NAMESPACE \
    -o jsonpath='{.spec.selector.version}')

echo "Current version: $CURRENT_VERSION"

# Determine rollback target
if [ "$CURRENT_VERSION" == "green" ]; then
    ROLLBACK_VERSION="blue"
elif [ "$CURRENT_VERSION" == "blue" ]; then
    ROLLBACK_VERSION="green"
else
    echo "Error: Unknown current version: $CURRENT_VERSION"
    exit 1
fi

echo "Rolling back to: $ROLLBACK_VERSION"
echo ""

# Confirm rollback
read -p "Are you sure you want to rollback? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo "Rollback cancelled"
    exit 0
fi

# Execute rollback using switch script
./switch-traffic.sh $ROLLBACK_VERSION

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Rollback completed successfully!"
    echo "Now serving traffic from $ROLLBACK_VERSION environment"
else
    echo ""
    echo "✗ Rollback failed!"
    exit 1
fi
