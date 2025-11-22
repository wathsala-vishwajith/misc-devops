# Canary Deployment Strategy

## Overview

Canary deployment is a progressive rollout strategy that gradually shifts traffic from the old version to the new version, allowing you to test in production with minimal risk.

### How It Works

1. Deploy new version (canary) alongside current version (stable)
2. Route small percentage of traffic (e.g., 10%) to canary
3. Monitor metrics (errors, latency, business KPIs)
4. Gradually increase traffic: 10% → 25% → 50% → 75% → 100%
5. Rollback instantly if issues detected
6. Replace stable with canary once 100% traffic is served

### Benefits

- **Risk Mitigation**: Issues affect only small subset of users
- **Real Production Testing**: Test with actual production traffic
- **Gradual Rollout**: Progressive confidence building
- **Data-Driven**: Make decisions based on real metrics
- **Easy Rollback**: Quick revert if problems arise

### Drawbacks

- **Complex Monitoring**: Requires robust observability
- **Longer Deployment**: Takes more time than instant switch
- **Resource Usage**: Runs multiple versions simultaneously
- **Session Handling**: User sessions may hit different versions

## Architecture

```
                  ┌─────────────┐
                  │   Service   │
                  └──────┬──────┘
                         │
            ┌────────────┴────────────┐
            │                         │
        10% │                     90% │
            │                         │
     ┌──────▼──────┐          ┌──────▼──────┐
     │   Canary    │          │   Stable    │
     │   v2.0.0    │          │   v1.0.0    │
     │  1 replica  │          │  9 replicas │
     └─────────────┘          └─────────────┘
```

## Kubernetes Configuration

### Components

1. **stable-deployment.yml**: Current production version
2. **canary-deployment.yml**: New canary version
3. **service.yml**: Service routing traffic to both
4. **canary-rollout.sh**: Automated progressive rollout script
5. **istio-virtual-service.yml**: Advanced traffic splitting with Istio

## Deployment Process

### Phase 1: Deploy Canary (10% Traffic)

```bash
# Deploy canary deployment
kubectl apply -f canary-deployment.yml

# Scale to match traffic split
kubectl scale deployment app-canary -n production --replicas=1
kubectl scale deployment app-stable -n production --replicas=9

# Verify pods
kubectl get pods -n production -l app=cicd-demo
```

### Phase 2: Monitor Metrics

```bash
# Watch error rates
kubectl logs -f deployment/app-canary -n production | grep ERROR

# Monitor latency
kubectl top pods -n production

# Check custom metrics (if using Prometheus)
# Error rate query: rate(http_requests_total{status=~"5.."}[5m])
# Latency query: histogram_quantile(0.99, http_request_duration_seconds)
```

### Phase 3: Increase to 25%

```bash
# Adjust replica counts
kubectl scale deployment app-canary -n production --replicas=3
kubectl scale deployment app-stable -n production --replicas=9

# Continue monitoring
./monitor-canary.sh
```

### Phase 4: Increase to 50%

```bash
kubectl scale deployment app-canary -n production --replicas=5
kubectl scale deployment app-stable -n production --replicas=5

# Monitor for 10-15 minutes
sleep 600
```

### Phase 5: Increase to 75%

```bash
kubectl scale deployment app-canary -n production --replicas=8
kubectl scale deployment app-stable -n production --replicas=2

# Monitor closely
sleep 600
```

### Phase 6: Complete Rollout (100%)

```bash
# Scale canary to 100%
kubectl scale deployment app-canary -n production --replicas=10
kubectl scale deployment app-stable -n production --replicas=0

# Update stable deployment with new version
kubectl set image deployment/app-stable \
    app=cicd-pipeline-demo:v2.0.0 -n production

kubectl scale deployment app-stable -n production --replicas=10

# Remove canary
kubectl delete deployment app-canary -n production
```

## Automated Rollout

Use the provided script for automated progressive rollout:

```bash
# Run automated canary rollout
./canary-rollout.sh

# With custom parameters
./canary-rollout.sh --initial=10 --increment=20 --wait=600
```

## Monitoring & Decision Making

### Key Metrics to Monitor

#### Error Rate
```bash
# Canary error rate
kubectl logs deployment/app-canary -n production \
    --since=5m | grep ERROR | wc -l

# Stable error rate
kubectl logs deployment/app-stable -n production \
    --since=5m | grep ERROR | wc -l
```

#### Latency
```bash
# Average response time
kubectl logs deployment/app-canary -n production \
    --since=5m | grep "response_time" | \
    awk '{sum+=$NF; count++} END {print sum/count}'
```

#### Success Rate
```bash
# HTTP 200 vs 500 responses
kubectl logs deployment/app-canary -n production \
    --since=5m | grep "status=" | \
    awk '{print $NF}' | sort | uniq -c
```

### Rollback Criteria

Rollback if:
- Error rate > 1%
- P99 latency increase > 20%
- Success rate < 99%
- Critical business metric degradation
- User complaints spike

## Rollback

### Manual Rollback

```bash
# Scale down canary immediately
kubectl scale deployment app-canary -n production --replicas=0

# Scale up stable
kubectl scale deployment app-stable -n production --replicas=10

# Delete failed canary
kubectl delete deployment app-canary -n production
```

### Automated Rollback

The rollout script includes automatic rollback:

```bash
#!/bin/bash
# Check error rate
ERROR_RATE=$(calculate_error_rate)
if [ $ERROR_RATE -gt 1 ]; then
    echo "Error rate too high, rolling back"
    kubectl scale deployment app-canary --replicas=0
    kubectl scale deployment app-stable --replicas=10
    exit 1
fi
```

## Advanced: Istio-based Traffic Splitting

For more precise traffic control, use Istio:

```bash
# Apply Istio virtual service
kubectl apply -f istio-virtual-service.yml

# View traffic split
istioctl proxy-status
```

### Benefits of Istio
- Precise percentage-based routing
- Header-based routing (test users only)
- Geographic routing
- A/B testing capabilities
- Better observability

## Best Practices

### 1. Start Small
```bash
# Begin with 1-5% traffic
INITIAL_PERCENTAGE=5
```

### 2. Monitor Everything
```yaml
# Add comprehensive logging
containers:
- name: app
  env:
  - name: LOG_LEVEL
    value: debug  # For canary only
```

### 3. Use Automated Testing
```bash
# Run automated tests against canary
./run-tests.sh --target=canary

# Synthetic monitoring
./synthetic-checks.sh
```

### 4. Set Clear Success Criteria
```yaml
# Define thresholds
error_rate_threshold: 0.5%
latency_p99_threshold: 500ms
cpu_usage_threshold: 80%
```

### 5. Communication
```bash
# Notify team
slack-notify "Starting canary deployment of v2.0.0"
```

## Troubleshooting

### Canary Receiving No Traffic

```bash
# Check service endpoints
kubectl get endpoints app-service -n production

# Verify pod labels
kubectl get pods --show-labels -n production

# Check service selector
kubectl describe service app-service -n production
```

### Uneven Traffic Distribution

```bash
# Check replica counts
kubectl get deployment -n production

# Verify pod readiness
kubectl get pods -n production -o wide

# Review session affinity
kubectl get service app-service -o yaml | grep -A5 sessionAffinity
```

### High Error Rate in Canary

```bash
# Get detailed logs
kubectl logs deployment/app-canary -n production --tail=100

# Check for pod restarts
kubectl get pods -n production | grep canary

# Review resource constraints
kubectl describe pod <canary-pod> -n production | grep -A5 Resources
```

## Examples with Service Mesh (Istio)

### Install Istio
```bash
istioctl install --set profile=demo
kubectl label namespace production istio-injection=enabled
```

### Progressive Rollout
```bash
# 10% canary
kubectl apply -f istio-10-percent.yml

# 50% canary
kubectl apply -f istio-50-percent.yml

# 100% canary
kubectl apply -f istio-100-percent.yml
```

## CI/CD Integration

### GitHub Actions
```yaml
- name: Deploy Canary
  run: |
    kubectl apply -f canary-deployment.yml
    kubectl scale deployment app-canary --replicas=1

- name: Progressive Rollout
  run: ./canary-rollout.sh
```

### Jenkins
```groovy
stage('Canary Deploy') {
    steps {
        sh 'kubectl apply -f canary-deployment.yml'
        sh './canary-rollout.sh'
    }
}
```

## Metrics & Observability

### Prometheus Queries

```promql
# Error rate comparison
rate(http_requests_total{status=~"5..", version="canary"}[5m]) /
rate(http_requests_total{version="canary"}[5m])

# Latency comparison
histogram_quantile(0.99,
  rate(http_request_duration_seconds_bucket{version="canary"}[5m]))
```

### Grafana Dashboard

Create dashboards comparing:
- Canary vs Stable error rates
- Latency percentiles (P50, P95, P99)
- Request rates
- Resource utilization

## References

- [Canary Deployments](https://martinfowler.com/bliki/CanaryRelease.html)
- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Istio Traffic Management](https://istio.io/latest/docs/concepts/traffic-management/)
- [Flagger (Automated Canary)](https://flagger.app/)
