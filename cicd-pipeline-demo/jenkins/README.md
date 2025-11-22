# Jenkins Pipeline Configuration

This directory contains Jenkins pipeline configurations and setup instructions.

## Prerequisites

1. **Jenkins Installation** (2.400+ recommended)
2. **Required Plugins**:
   - Pipeline
   - Docker Pipeline
   - SonarQube Scanner
   - Kubernetes
   - Git
   - Email Extension
   - Slack Notification (optional)

## Setup Instructions

### 1. Install Jenkins Plugins

```bash
# Via Jenkins CLI
java -jar jenkins-cli.jar -s http://localhost:8080/ install-plugin \
  workflow-aggregator \
  docker-workflow \
  sonar \
  kubernetes \
  email-ext \
  slack
```

### 2. Configure Credentials

Add the following credentials in Jenkins (Manage Jenkins → Credentials):

- **SonarQube Token**: `sonar-token` (Secret text)
- **SonarQube Host URL**: `sonar-host-url` (Secret text)
- **Docker Registry**: `docker-credentials` (Username with password)
- **Kubernetes Config**: `kube-config` (Secret file)

### 3. Configure SonarQube Server

1. Go to: Manage Jenkins → Configure System → SonarQube servers
2. Add SonarQube server:
   - Name: `SonarQube`
   - Server URL: Your SonarQube URL
   - Server authentication token: Select `sonar-token` credential

### 4. Create Pipeline Job

1. New Item → Pipeline
2. Configure:
   - Pipeline script from SCM
   - SCM: Git
   - Repository URL: Your repo URL
   - Script Path: `Jenkinsfile`

### 5. Configure Webhooks (Optional)

Set up webhooks in your Git repository to trigger builds automatically:

```
http://jenkins-url/github-webhook/
```

## Pipeline Features

### Stages

1. **Checkout**: Pull code from repository
2. **Environment Setup**: Verify build environment
3. **Install Dependencies**: Install npm packages
4. **Lint**: Run ESLint checks
5. **Unit Tests**: Execute test suite with coverage
6. **SonarQube Analysis**: Code quality analysis
7. **Quality Gate**: Wait for SonarQube quality gate
8. **Security Scan**: NPM audit and dependency checks
9. **Build Docker Image**: Create container image
10. **Docker Image Scan**: Vulnerability scanning with Trivy
11. **Push Docker Image**: Push to registry (main branch only)
12. **Deploy**: Deploy using selected strategy
13. **Smoke Tests**: Verify deployment

### Parameters

- **DEPLOY_ENVIRONMENT**: staging | production
- **DEPLOYMENT_STRATEGY**: rolling | blue-green | canary
- **RUN_SONAR**: Enable/disable SonarQube analysis
- **SKIP_TESTS**: Skip test execution

### Deployment Strategies

#### Rolling Deployment
Default strategy, updates pods gradually.

#### Blue-Green Deployment
Zero-downtime deployment with instant rollback capability.

#### Canary Deployment
Gradual rollout: 10% → 50% → 100%

## Usage

### Manual Trigger

1. Go to Jenkins job
2. Click "Build with Parameters"
3. Select options
4. Click "Build"

### Automatic Trigger

Push to `main` or `develop` branch triggers automatic build.

## Monitoring

### Build Artifacts

- Test coverage reports
- SonarQube analysis results
- Docker image tags
- Deployment logs

### Notifications

- Email notifications on build status
- Slack notifications (if configured)

## Troubleshooting

### Common Issues

**Build fails at Docker stage**
```bash
# Verify Docker is available
docker --version
# Check Docker daemon
systemctl status docker
```

**SonarQube quality gate fails**
- Review code quality metrics in SonarQube
- Check coverage thresholds
- Review security hotspots

**Deployment fails**
```bash
# Check Kubernetes connectivity
kubectl cluster-info
# Verify namespace exists
kubectl get namespaces
```

## Best Practices

1. **Always run tests** before merging to main
2. **Review SonarQube reports** for code quality issues
3. **Test in staging** before production deployment
4. **Use semantic versioning** for releases
5. **Monitor deployments** closely, especially canary rollouts
6. **Keep credentials secure** - never commit to repository

## Additional Resources

- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [Docker Pipeline Plugin](https://plugins.jenkins.io/docker-workflow/)
- [SonarQube Scanner](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner-for-jenkins/)
