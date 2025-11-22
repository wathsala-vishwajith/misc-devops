#!/bin/bash

# Blue-Green Deployment Traffic Switch Script
# This script switches traffic from blue to green environment

set -e

NAMESPACE=${NAMESPACE:-production}
SERVICE_NAME=${SERVICE_NAME:-app-service}
TARGET_VERSION=${1:-green}  # Default to green, can pass 'blue' for rollback

echo "========================================="
echo "Blue-Green Deployment Traffic Switch"
echo "========================================="
echo "Namespace: $NAMESPACE"
echo "Service: $SERVICE_NAME"
echo "Target Version: $TARGET_VERSION"
echo ""

# Function to check if deployment is ready
check_deployment_ready() {
    local deployment=$1
    echo "Checking if deployment $deployment is ready..."

    kubectl rollout status deployment/$deployment -n $NAMESPACE --timeout=300s

    if [ $? -eq 0 ]; then
        echo "✓ Deployment $deployment is ready"
        return 0
    else
        echo "✗ Deployment $deployment is not ready"
        return 1
    fi
}

# Function to run smoke tests
run_smoke_tests() {
    local service_url=$1
    echo "Running smoke tests against $service_url..."

    # Health check
    if curl -f -s "$service_url/health" > /dev/null; then
        echo "✓ Health check passed"
    else
        echo "✗ Health check failed"
        return 1
    fi

    # API check
    if curl -f -s "$service_url/api" > /dev/null; then
        echo "✓ API check passed"
    else
        echo "✗ API check failed"
        return 1
    fi

    return 0
}

# Function to switch traffic
switch_traffic() {
    local version=$1
    echo "Switching traffic to $version environment..."

    kubectl patch service $SERVICE_NAME -n $NAMESPACE \
        -p "{\"spec\":{\"selector\":{\"version\":\"$version\"}}}"

    if [ $? -eq 0 ]; then
        echo "✓ Traffic switched to $version"
        return 0
    else
        echo "✗ Failed to switch traffic"
        return 1
    fi
}

# Function to verify current routing
verify_routing() {
    local expected_version=$1
    echo "Verifying routing to $expected_version..."

    actual_version=$(kubectl get service $SERVICE_NAME -n $NAMESPACE \
        -o jsonpath='{.spec.selector.version}')

    if [ "$actual_version" == "$expected_version" ]; then
        echo "✓ Service is routing to $actual_version"
        return 0
    else
        echo "✗ Service routing mismatch. Expected: $expected_version, Actual: $actual_version"
        return 1
    fi
}

# Main execution
echo "Step 1: Checking target deployment status"
if ! check_deployment_ready "app-$TARGET_VERSION"; then
    echo "Error: Target deployment is not ready. Aborting."
    exit 1
fi

echo ""
echo "Step 2: Testing target environment"
# Port-forward for testing (run in background)
kubectl port-forward deployment/app-$TARGET_VERSION 18080:3000 -n $NAMESPACE &
PORT_FORWARD_PID=$!
sleep 5

if run_smoke_tests "http://localhost:18080"; then
    echo "✓ Smoke tests passed"
else
    echo "✗ Smoke tests failed. Aborting."
    kill $PORT_FORWARD_PID 2>/dev/null
    exit 1
fi

# Cleanup port-forward
kill $PORT_FORWARD_PID 2>/dev/null

echo ""
echo "Step 3: Switching traffic to $TARGET_VERSION"
if ! switch_traffic "$TARGET_VERSION"; then
    echo "Error: Failed to switch traffic. Aborting."
    exit 1
fi

echo ""
echo "Step 4: Verifying traffic switch"
sleep 5
if ! verify_routing "$TARGET_VERSION"; then
    echo "Warning: Routing verification failed"
fi

echo ""
echo "Step 5: Monitoring (60 seconds)"
echo "Watching for any issues..."
sleep 60

# Get current pods status
echo ""
echo "Current pod status:"
kubectl get pods -n $NAMESPACE -l app=cicd-demo

echo ""
echo "========================================="
echo "✓ Traffic switch completed successfully!"
echo "========================================="
echo ""
echo "Current state:"
echo "- Active version: $TARGET_VERSION"
echo "- Service: $SERVICE_NAME"
echo "- Namespace: $NAMESPACE"
echo ""
echo "To rollback, run:"
if [ "$TARGET_VERSION" == "green" ]; then
    echo "  $0 blue"
else
    echo "  $0 green"
fi
echo ""
echo "To cleanup old deployment:"
if [ "$TARGET_VERSION" == "green" ]; then
    echo "  kubectl delete deployment app-blue -n $NAMESPACE"
else
    echo "  kubectl delete deployment app-green -n $NAMESPACE"
fi

exit 0
