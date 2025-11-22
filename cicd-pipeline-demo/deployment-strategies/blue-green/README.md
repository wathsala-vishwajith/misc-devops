# Blue-Green Deployment Strategy

## Overview

Blue-Green deployment is a release strategy that reduces downtime and risk by running two identical production environments called Blue and Green.

### How It Works

1. **Blue** environment runs the current production version
2. **Green** environment is deployed with the new version
3. Testing is performed on Green while Blue serves production traffic
4. Traffic is switched from Blue to Green instantly
5. Blue is kept as backup for quick rollback if needed

### Benefits

- **Zero Downtime**: Instant switch between environments
- **Quick Rollback**: Simply switch back to Blue if issues arise
- **Safe Testing**: Test in production-like environment before switch
- **Simple Process**: Easy to understand and implement

### Drawbacks

- **Resource Intensive**: Requires 2x infrastructure
- **Database Complexity**: Schema changes need careful planning
- **State Management**: Session/cache data needs consideration

## Architecture

```
┌─────────────┐
│   Service   │ ──► Traffic routing
└──────┬──────┘
       │
   ┌───┴────┐
   │        │
┌──▼───┐ ┌──▼───┐
│ Blue │ │Green │
│ v1.0 │ │ v2.0 │
└──────┘ └──────┘
```

## Kubernetes Configuration

### Components

1. **blue-deployment.yml**: Blue environment deployment
2. **green-deployment.yml**: Green environment deployment
3. **service.yml**: Service for routing traffic
4. **switch-traffic.sh**: Script to switch traffic

## Deployment Process

### Step 1: Deploy Green Environment

```bash
# Apply green deployment
kubectl apply -f green-deployment.yml

# Wait for rollout
kubectl rollout status deployment/app-green -n production

# Verify pods are running
kubectl get pods -n production -l version=green
```

### Step 2: Test Green Environment

```bash
# Port-forward to test
kubectl port-forward deployment/app-green 8080:3000 -n production

# Run smoke tests
curl http://localhost:8080/health
curl http://localhost:8080/api

# Run full test suite
npm run test:e2e -- --baseUrl=http://localhost:8080
```

### Step 3: Switch Traffic

```bash
# Update service selector to point to green
kubectl patch service app-service -n production \
  -p '{"spec":{"selector":{"version":"green"}}}'

# Verify traffic switch
kubectl get service app-service -n production -o yaml
```

### Step 4: Monitor

```bash
# Watch logs
kubectl logs -f deployment/app-green -n production

# Monitor metrics
kubectl top pods -n production

# Check for errors
kubectl get events -n production --sort-by='.lastTimestamp'
```

### Step 5: Decommission Blue

```bash
# After successful verification (e.g., 1 hour)
kubectl delete deployment app-blue -n production

# Or keep for quick rollback
# kubectl scale deployment app-blue --replicas=0 -n production
```

## Rollback

### Quick Rollback

```bash
# Switch traffic back to blue
kubectl patch service app-service -n production \
  -p '{"spec":{"selector":{"version":"blue"}}}'

# Verify rollback
curl http://your-app.com/health

# Delete failed green deployment
kubectl delete deployment app-green -n production
```

### Automated Rollback

The deployment script includes automatic rollback on failure:

```bash
#!/bin/bash
set -e

# Deploy green
kubectl apply -f green-deployment.yml

# Wait and test
if ! ./run-smoke-tests.sh; then
  echo "Tests failed, rolling back"
  kubectl patch service app-service -p '{"spec":{"selector":{"version":"blue"}}}'
  kubectl delete deployment app-green
  exit 1
fi

# Switch traffic
kubectl patch service app-service -p '{"spec":{"selector":{"version":"green"}}}'
```

## Best Practices

### Database Migrations

```bash
# Use backward-compatible migrations
# Version N should work with schema N-1

# Example process:
# 1. Deploy code that works with old and new schema
# 2. Run migration
# 3. Deploy code that uses new schema
```

### Session Management

```yaml
# Use sticky sessions or external session store
apiVersion: v1
kind: Service
spec:
  sessionAffinity: ClientIP
  sessionAffinityConfig:
    clientIP:
      timeoutSeconds: 10800
```

### Health Checks

```yaml
# Ensure proper health checks
livenessProbe:
  httpGet:
    path: /health/live
    port: 3000
readinessProbe:
  httpGet:
    path: /health/ready
    port: 3000
```

### Monitoring

```bash
# Monitor during switch
watch -n 1 'kubectl get pods -n production'
watch -n 1 'curl -s http://your-app.com/health | jq'

# Check error rates
kubectl logs -n production -l app=myapp --since=5m | grep ERROR
```

## Automation

### CI/CD Integration

#### GitHub Actions
```yaml
- name: Deploy Green
  run: |
    kubectl apply -f kubernetes/blue-green/green-deployment.yml
    kubectl rollout status deployment/app-green

- name: Switch Traffic
  run: |
    kubectl patch service app-service \
      -p '{"spec":{"selector":{"version":"green"}}}'
```

#### Jenkins
```groovy
stage('Blue-Green Deploy') {
    steps {
        sh 'kubectl apply -f green-deployment.yml'
        sh 'kubectl rollout status deployment/app-green'
        sh './switch-traffic.sh'
    }
}
```

## Troubleshooting

### Traffic Not Switching

```bash
# Check service selector
kubectl get service app-service -o yaml | grep -A2 selector

# Verify pod labels
kubectl get pods --show-labels -n production

# Test service endpoints
kubectl get endpoints app-service -n production
```

### Pods Not Starting

```bash
# Check pod status
kubectl describe pod <pod-name> -n production

# View logs
kubectl logs <pod-name> -n production

# Check resources
kubectl top nodes
kubectl top pods -n production
```

### Database Issues

```bash
# Check database connectivity
kubectl exec -it <pod-name> -n production -- nc -zv database-host 5432

# Verify migrations
kubectl logs <pod-name> -n production | grep migration
```

## Cost Optimization

### Scale Down Blue After Switch

```yaml
# After successful switch and monitoring period
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
spec:
  scaleTargetRef:
    name: app-blue
  minReplicas: 0  # Scale to zero when not in use
  maxReplicas: 10
```

### Use Spot Instances

```yaml
# For non-production blue environment
nodeSelector:
  node-type: spot
tolerations:
  - key: spot
    operator: Equal
    value: "true"
```

## Examples

See the following files:
- `blue-deployment.yml`: Blue environment configuration
- `green-deployment.yml`: Green environment configuration
- `service.yml`: Service configuration
- `switch-traffic.sh`: Traffic switching script
- `rollback.sh`: Rollback script

## References

- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Service Documentation](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Blue-Green Deployments](https://martinfowler.com/bliki/BlueGreenDeployment.html)
