#!/bin/bash

# Canary Deployment Progressive Rollout Script
# Gradually increases canary traffic while monitoring metrics

set -e

NAMESPACE=${NAMESPACE:-production}
CANARY_DEPLOYMENT="app-canary"
STABLE_DEPLOYMENT="app-stable"
TOTAL_REPLICAS=10
WAIT_TIME=${WAIT_TIME:-300}  # 5 minutes between stages

# Traffic percentages for progressive rollout
STAGES=(10 25 50 75 100)

echo "========================================="
echo "Canary Deployment Progressive Rollout"
echo "========================================="
echo "Namespace: $NAMESPACE"
echo "Total Replicas: $TOTAL_REPLICAS"
echo "Wait Time: ${WAIT_TIME}s between stages"
echo "Stages: ${STAGES[@]}%"
echo ""

# Function to calculate replica count for percentage
calculate_replicas() {
    local percentage=$1
    echo $(( TOTAL_REPLICAS * percentage / 100 ))
}

# Function to check deployment health
check_deployment_health() {
    local deployment=$1
    local replicas=$2

    echo "Checking health of $deployment..."

    # Wait for rollout
    kubectl rollout status deployment/$deployment -n $NAMESPACE --timeout=300s

    # Check if desired replicas are ready
    ready_replicas=$(kubectl get deployment $deployment -n $NAMESPACE \
        -o jsonpath='{.status.readyReplicas}')

    if [ "$ready_replicas" -ge "$replicas" ]; then
        echo "✓ $deployment is healthy ($ready_replicas/$replicas ready)"
        return 0
    else
        echo "✗ $deployment is not healthy ($ready_replicas/$replicas ready)"
        return 1
    fi
}

# Function to get error rate
get_error_rate() {
    local deployment=$1
    local errors=$(kubectl logs deployment/$deployment -n $NAMESPACE \
        --since=5m --tail=1000 2>/dev/null | grep -i error | wc -l)
    local total=$(kubectl logs deployment/$deployment -n $NAMESPACE \
        --since=5m --tail=1000 2>/dev/null | wc -l)

    if [ "$total" -gt 0 ]; then
        echo "scale=2; ($errors / $total) * 100" | bc
    else
        echo "0"
    fi
}

# Function to monitor canary metrics
monitor_canary() {
    echo "Monitoring canary metrics..."

    # Get error rates
    canary_errors=$(get_error_rate $CANARY_DEPLOYMENT)
    stable_errors=$(get_error_rate $STABLE_DEPLOYMENT)

    echo "Canary error rate: ${canary_errors}%"
    echo "Stable error rate: ${stable_errors}%"

    # Check if canary error rate is acceptable (< 1%)
    if (( $(echo "$canary_errors > 1.0" | bc -l) )); then
        echo "✗ Canary error rate too high!"
        return 1
    fi

    # Check if canary error rate is significantly higher than stable
    error_diff=$(echo "$canary_errors - $stable_errors" | bc)
    if (( $(echo "$error_diff > 0.5" | bc -l) )); then
        echo "✗ Canary error rate significantly higher than stable!"
        return 1
    fi

    echo "✓ Canary metrics look good"
    return 0
}

# Function to scale deployments
scale_deployments() {
    local percentage=$1
    local canary_replicas=$(calculate_replicas $percentage)
    local stable_replicas=$((TOTAL_REPLICAS - canary_replicas))

    echo "Scaling to ${percentage}% canary traffic..."
    echo "  Canary: $canary_replicas replicas"
    echo "  Stable: $stable_replicas replicas"

    kubectl scale deployment $CANARY_DEPLOYMENT \
        --replicas=$canary_replicas -n $NAMESPACE

    kubectl scale deployment $STABLE_DEPLOYMENT \
        --replicas=$stable_replicas -n $NAMESPACE

    # Wait for scaling
    sleep 30

    # Check health
    if ! check_deployment_health $CANARY_DEPLOYMENT $canary_replicas; then
        echo "✗ Canary deployment unhealthy"
        return 1
    fi

    if [ $stable_replicas -gt 0 ]; then
        if ! check_deployment_health $STABLE_DEPLOYMENT $stable_replicas; then
            echo "✗ Stable deployment unhealthy"
            return 1
        fi
    fi

    return 0
}

# Function to rollback
rollback() {
    echo ""
    echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
    echo "ROLLBACK TRIGGERED"
    echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"

    echo "Scaling canary to 0 replicas..."
    kubectl scale deployment $CANARY_DEPLOYMENT --replicas=0 -n $NAMESPACE

    echo "Scaling stable to $TOTAL_REPLICAS replicas..."
    kubectl scale deployment $STABLE_DEPLOYMENT --replicas=$TOTAL_REPLICAS -n $NAMESPACE

    echo "Deleting canary deployment..."
    kubectl delete deployment $CANARY_DEPLOYMENT -n $NAMESPACE

    echo ""
    echo "✓ Rollback completed"
    exit 1
}

# Function to complete rollout
complete_rollout() {
    echo ""
    echo "Completing canary rollout..."

    # Update stable deployment with canary image
    canary_image=$(kubectl get deployment $CANARY_DEPLOYMENT -n $NAMESPACE \
        -o jsonpath='{.spec.template.spec.containers[0].image}')

    echo "Updating stable deployment to image: $canary_image"
    kubectl set image deployment/$STABLE_DEPLOYMENT \
        app=$canary_image -n $NAMESPACE

    # Scale stable to full capacity
    kubectl scale deployment $STABLE_DEPLOYMENT \
        --replicas=$TOTAL_REPLICAS -n $NAMESPACE

    # Wait for stable rollout
    kubectl rollout status deployment/$STABLE_DEPLOYMENT -n $NAMESPACE

    # Delete canary
    echo "Removing canary deployment..."
    kubectl delete deployment $CANARY_DEPLOYMENT -n $NAMESPACE

    echo ""
    echo "✓ Rollout completed successfully!"
}

# Main execution
echo "Step 0: Initial deployment check"
if ! kubectl get deployment $CANARY_DEPLOYMENT -n $NAMESPACE > /dev/null 2>&1; then
    echo "✗ Canary deployment not found. Please deploy it first."
    exit 1
fi

# Progressive rollout through stages
for stage in "${STAGES[@]}"; do
    echo ""
    echo "========================================="
    echo "Stage: ${stage}% Canary Traffic"
    echo "========================================="

    if ! scale_deployments $stage; then
        echo "✗ Failed to scale to ${stage}%"
        rollback
    fi

    echo ""
    echo "Waiting ${WAIT_TIME}s for metrics to stabilize..."
    sleep $WAIT_TIME

    echo ""
    if ! monitor_canary; then
        echo "✗ Canary metrics indicate issues"
        rollback
    fi

    if [ $stage -eq 100 ]; then
        complete_rollout
    else
        echo ""
        echo "✓ Stage ${stage}% completed successfully"
        echo "Proceeding to next stage..."
    fi
done

echo ""
echo "========================================="
echo "Canary Deployment Completed Successfully!"
echo "========================================="
echo ""
echo "The new version is now serving 100% of traffic."
echo ""

exit 0
