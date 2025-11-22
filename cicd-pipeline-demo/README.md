# CI/CD Pipeline Demo

A comprehensive demonstration project showcasing modern CI/CD practices including GitHub Actions, Jenkins, automated testing, code quality checks with SonarQube, Docker containerization, and advanced deployment strategies (blue-green and canary).

## 🎯 Project Overview

This project demonstrates a complete, production-ready CI/CD pipeline for a Node.js microservice, implementing industry best practices for:

- **Continuous Integration**: Automated builds, testing, and code quality checks
- **Continuous Deployment**: Multiple deployment strategies for zero-downtime releases
- **Code Quality**: SonarQube integration with quality gates
- **Containerization**: Docker and docker-compose configurations
- **Orchestration**: Kubernetes deployment manifests
- **Security**: Vulnerability scanning and security best practices

## 📋 Table of Contents

- [Features](#features)
- [Quick Start](#quick-start)
- [Architecture](#architecture)
- [CI/CD Workflows](#cicd-workflows)
- [Deployment Strategies](#deployment-strategies)
- [Code Quality](#code-quality)
- [Docker](#docker)
- [Kubernetes](#kubernetes)
- [Monitoring](#monitoring)
- [Security](#security)
- [Best Practices](#best-practices)
- [Contributing](#contributing)
- [License](#license)

## ✨ Features

### CI/CD Platforms
- ✅ **GitHub Actions** - Multi-stage workflows for CI/CD
- ✅ **Jenkins** - Declarative pipeline with Groovy scripts
- ✅ **Automated Testing** - Jest with coverage reporting
- ✅ **Code Linting** - ESLint for code consistency

### Code Quality
- ✅ **SonarQube Integration** - Comprehensive code analysis
- ✅ **Quality Gates** - Automated quality thresholds
- ✅ **Coverage Reports** - 80%+ coverage requirement
- ✅ **Security Scanning** - Snyk and npm audit

### Containerization
- ✅ **Multi-stage Dockerfile** - Optimized production images
- ✅ **Docker Compose** - Complete development environment
- ✅ **Container Security** - Non-root user, minimal base image
- ✅ **Health Checks** - Automated container health monitoring

### Deployment Strategies
- ✅ **Blue-Green Deployment** - Zero-downtime instant switch
- ✅ **Canary Deployment** - Progressive rollout with monitoring
- ✅ **Rolling Updates** - Kubernetes native deployments
- ✅ **Automated Rollback** - Quick revert on failures

### Infrastructure
- ✅ **Kubernetes Manifests** - Production-ready configurations
- ✅ **Service Mesh Support** - Istio integration ready
- ✅ **Load Balancing** - Multiple service configurations
- ✅ **Auto-scaling** - HPA configurations

## 🚀 Quick Start

### Prerequisites

- Node.js >= 18.0.0
- Docker & Docker Compose
- kubectl (for Kubernetes deployments)
- Optional: Jenkins, SonarQube

### Local Development

```bash
# Clone the repository
git clone <repository-url>
cd cicd-pipeline-demo

# Install dependencies
npm install

# Run tests
npm test

# Start development server
npm run dev

# Run linting
npm run lint
```

### Docker Quick Start

```bash
# Build and run with Docker Compose
docker-compose up -d

# View logs
docker-compose logs -f app

# Access the application
curl http://localhost:3000/health

# Access SonarQube
open http://localhost:9000  # admin/admin
```

### Running Tests

```bash
# Unit tests
npm test

# With coverage
npm test -- --coverage

# Watch mode
npm run test:watch

# Linting
npm run lint
npm run lint:fix
```

## 🏗 Architecture

### Application Structure

```
cicd-pipeline-demo/
├── src/                          # Application source code
│   ├── index.js                  # Main application entry
│   ├── routes/                   # API routes
│   │   ├── api.js
│   │   └── health.js
│   └── utils/                    # Utility functions
│       └── logger.js
├── tests/                        # Test files
│   ├── api.test.js
│   └── health.test.js
├── .github/                      # GitHub Actions workflows
│   └── workflows/
│       ├── ci.yml               # Continuous Integration
│       ├── code-quality.yml     # SonarQube analysis
│       ├── docker.yml           # Docker build & push
│       └── deploy.yml           # Deployment workflows
├── jenkins/                      # Jenkins configuration
│   ├── Jenkinsfile              # Pipeline definition
│   └── README.md
├── docker/                       # Docker configurations
│   ├── nginx/                   # Nginx reverse proxy
│   └── README.md
├── kubernetes/                   # Kubernetes manifests
├── deployment-strategies/        # Deployment strategy configs
│   ├── blue-green/              # Blue-green deployment
│   └── canary/                  # Canary deployment
├── sonarqube/                   # SonarQube configuration
│   ├── quality-profile.xml
│   ├── quality-gate.json
│   └── README.md
├── Dockerfile                    # Production Docker image
├── docker-compose.yml           # Local development stack
├── Jenkinsfile                  # Jenkins pipeline
├── sonar-project.properties     # SonarQube project config
└── package.json                 # Node.js dependencies
```

### Technology Stack

**Backend:**
- Node.js 18+
- Express.js
- Winston (logging)
- Helmet (security)

**Testing:**
- Jest
- Supertest

**CI/CD:**
- GitHub Actions
- Jenkins
- Docker
- Kubernetes

**Code Quality:**
- SonarQube
- ESLint
- Snyk

## 🔄 CI/CD Workflows

### GitHub Actions

#### CI Pipeline (`.github/workflows/ci.yml`)

Runs on every push and pull request:

1. **Linting** - ESLint code quality checks
2. **Testing** - Unit tests across multiple Node versions (16, 18, 20)
3. **Coverage** - Code coverage reporting to Codecov
4. **Build** - Application build verification
5. **Security** - npm audit and Snyk scanning

```bash
# Triggered automatically on push/PR
# Or manually trigger:
gh workflow run ci.yml
```

#### Code Quality (`.github/workflows/code-quality.yml`)

1. **SonarQube Analysis** - Comprehensive code scanning
2. **Quality Gate** - Automated quality threshold checks
3. **Complexity Reports** - Code complexity analysis

#### Docker Build (`.github/workflows/docker.yml`)

1. **Multi-platform Build** - AMD64 and ARM64
2. **Registry Push** - Push to GitHub Container Registry
3. **Trivy Scan** - Container vulnerability scanning
4. **Snyk Container Scan** - Additional security analysis

#### Deployment (`.github/workflows/deploy.yml`)

Supports multiple deployment strategies:
- Blue-Green deployment
- Canary deployment with progressive rollout
- Rolling updates

### Jenkins Pipeline

Comprehensive Jenkinsfile with:

- **Parallel Execution** - Security scanning in parallel
- **Quality Gates** - SonarQube integration
- **Docker Integration** - Build and push images
- **Flexible Deployment** - Multiple strategy support
- **Notifications** - Email and Slack integration

```bash
# Build with parameters
# Select: Environment, Deployment Strategy, SonarQube Analysis
```

## 🎨 Deployment Strategies

### Blue-Green Deployment

**Use Case:** Zero-downtime deployments with instant rollback capability

```bash
cd deployment-strategies/blue-green

# Deploy green environment
kubectl apply -f green-deployment.yml

# Switch traffic
./switch-traffic.sh green

# Rollback if needed
./rollback.sh
```

**Benefits:**
- Instant traffic switch
- Easy rollback
- Production testing before switch

**Read more:** [Blue-Green README](deployment-strategies/blue-green/README.md)

### Canary Deployment

**Use Case:** Progressive rollout with real-time monitoring

```bash
cd deployment-strategies/canary

# Deploy canary
kubectl apply -f canary-deployment.yml

# Automated progressive rollout
./canary-rollout.sh
```

**Rollout Stages:**
1. 10% traffic → Monitor 5 min
2. 25% traffic → Monitor 5 min
3. 50% traffic → Monitor 5 min
4. 75% traffic → Monitor 5 min
5. 100% traffic → Complete

**Read more:** [Canary README](deployment-strategies/canary/README.md)

## 📊 Code Quality

### SonarQube

Comprehensive code quality analysis with:

- **Bug Detection** - Zero tolerance for bugs
- **Vulnerability Scanning** - Security issue detection
- **Code Smells** - Maintainability metrics
- **Coverage** - Minimum 80% required
- **Duplications** - Maximum 3% allowed

#### Running SonarQube Locally

```bash
# Start SonarQube
docker-compose up -d sonarqube

# Run analysis
npm test  # Generate coverage
npm run sonar

# View results
open http://localhost:9000
```

#### Quality Gate Thresholds

| Metric | Threshold | Severity |
|--------|-----------|----------|
| Coverage | ≥ 80% | Error |
| Duplications | ≤ 3% | Error |
| New Bugs | 0 | Error |
| New Vulnerabilities | 0 | Error |
| Maintainability Rating | A | Error |
| Security Rating | A | Error |

**Read more:** [SonarQube README](sonarqube/README.md)

### Code Metrics

```bash
# Run linting
npm run lint

# Fix auto-fixable issues
npm run lint:fix

# Generate coverage report
npm test -- --coverage

# View coverage
open coverage/index.html
```

## 🐳 Docker

### Multi-stage Dockerfile

Optimized production image:

- **Builder Stage** - Install dependencies
- **Production Stage** - Minimal runtime image
- **Security** - Non-root user, Alpine base
- **Size** - < 150MB final image

```bash
# Build image
docker build -t cicd-pipeline-demo:latest .

# Run container
docker run -p 3000:3000 cicd-pipeline-demo:latest

# Build with args
docker build \
  --build-arg BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ') \
  --build-arg VCS_REF=$(git rev-parse --short HEAD) \
  -t cicd-pipeline-demo:v1.0.0 .
```

### Docker Compose

Complete development environment:

```yaml
Services:
  - app          # Main application
  - redis        # Caching layer
  - nginx        # Reverse proxy
  - sonarqube    # Code quality
  - postgres     # SonarQube database
```

```bash
# Start all services
docker-compose up -d

# Scale application
docker-compose up -d --scale app=3

# View logs
docker-compose logs -f

# Stop everything
docker-compose down
```

**Read more:** [Docker README](docker/README.md)

## ☸️ Kubernetes

### Deployments

Production-ready Kubernetes configurations:

```bash
# Create namespace
kubectl create namespace production

# Deploy application
kubectl apply -f kubernetes/

# Check status
kubectl get pods -n production
kubectl get services -n production

# View logs
kubectl logs -f deployment/app -n production
```

### Features

- **Health Checks** - Liveness and readiness probes
- **Resource Limits** - CPU and memory constraints
- **Auto-scaling** - HPA configurations
- **Service Mesh** - Istio ready
- **Security** - Pod security policies

## 📈 Monitoring

### Health Endpoints

```bash
# Health check
curl http://localhost:3000/health

# Readiness check
curl http://localhost:3000/health/ready

# Liveness check
curl http://localhost:3000/health/live
```

### Metrics

- **Prometheus** - Metrics collection (annotations ready)
- **Grafana** - Visualization dashboards
- **Logging** - Winston structured logging
- **Tracing** - OpenTelemetry ready

## 🔒 Security

### Security Measures

- ✅ **Container Scanning** - Trivy and Snyk
- ✅ **Dependency Audit** - npm audit in CI
- ✅ **Non-root User** - Containers run as user 1001
- ✅ **Security Headers** - Helmet.js integration
- ✅ **Secrets Management** - Kubernetes secrets
- ✅ **HTTPS** - Ready for TLS termination

### Running Security Scans

```bash
# NPM audit
npm audit

# Fix vulnerabilities
npm audit fix

# Docker image scan
docker scan cicd-pipeline-demo:latest

# Trivy scan
trivy image cicd-pipeline-demo:latest
```

## 🎯 Best Practices

### Development

1. **Branch Strategy** - GitFlow (main, develop, feature/*)
2. **Commit Messages** - Conventional commits
3. **Code Review** - Required PR approvals
4. **Testing** - 80%+ coverage required
5. **Linting** - ESLint for consistency

### CI/CD

1. **Fast Feedback** - Fail fast on errors
2. **Parallel Execution** - Run tests in parallel
3. **Caching** - Cache dependencies
4. **Security** - Scan early and often
5. **Notifications** - Alert on failures

### Deployment

1. **Gradual Rollout** - Use canary for critical changes
2. **Monitoring** - Watch metrics during deployments
3. **Rollback Plan** - Always have rollback ready
4. **Database Migrations** - Backward compatible
5. **Health Checks** - Proper probe configuration

### Operations

1. **Logging** - Structured JSON logs
2. **Metrics** - Expose Prometheus metrics
3. **Alerting** - Set up meaningful alerts
4. **Documentation** - Keep docs updated
5. **Disaster Recovery** - Regular backups

## 🛠 Troubleshooting

### Common Issues

#### Application won't start

```bash
# Check logs
docker-compose logs app

# Verify environment
cat .env

# Test locally
npm start
```

#### Tests failing

```bash
# Run with verbose output
npm test -- --verbose

# Check coverage
npm test -- --coverage

# Update snapshots if needed
npm test -- -u
```

#### Docker build fails

```bash
# Clear build cache
docker builder prune

# Build without cache
docker build --no-cache -t cicd-pipeline-demo .
```

#### Kubernetes deployment issues

```bash
# Check pod status
kubectl describe pod <pod-name> -n production

# View events
kubectl get events -n production --sort-by='.lastTimestamp'

# Check logs
kubectl logs <pod-name> -n production
```

## 📚 Additional Resources

### Documentation

- [Jenkins Setup](jenkins/README.md)
- [Docker Guide](docker/README.md)
- [SonarQube Configuration](sonarqube/README.md)
- [Blue-Green Deployment](deployment-strategies/blue-green/README.md)
- [Canary Deployment](deployment-strategies/canary/README.md)

### External Links

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [SonarQube Documentation](https://docs.sonarqube.org/)

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow the existing code style
- Add tests for new features
- Update documentation as needed
- Ensure all tests pass
- Maintain code coverage above 80%

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Authors

DevOps Team

## 🙏 Acknowledgments

- Node.js community
- Docker and Kubernetes teams
- SonarQube contributors
- GitHub Actions developers
- All open-source contributors

---

## 📞 Support

For issues and questions:

- **Issues**: [GitHub Issues](https://github.com/yourusername/cicd-pipeline-demo/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/cicd-pipeline-demo/discussions)
- **Email**: devops@example.com

---

**Built with ❤️ by the DevOps Team**

*Last updated: 2024*
