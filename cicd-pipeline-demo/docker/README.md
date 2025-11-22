# Docker Configuration

This directory contains Docker and docker-compose configurations for the CI/CD Pipeline Demo.

## Quick Start

### Build and Run with Docker Compose

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop all services
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

### Build Docker Image Manually

```bash
# Build the image
docker build -t cicd-pipeline-demo:latest .

# Run the container
docker run -d -p 3000:3000 --name cicd-demo cicd-pipeline-demo:latest

# View logs
docker logs -f cicd-demo
```

## Services

### Application (app)
- **Port**: 3000
- **Description**: Main Node.js application
- **Health Check**: http://localhost:3000/health

### Redis
- **Port**: 6379
- **Description**: Caching layer
- **Data Persistence**: Volume mounted

### SonarQube
- **Port**: 9000
- **Description**: Code quality analysis platform
- **Default Credentials**: admin/admin (change on first login)
- **Database**: PostgreSQL

### PostgreSQL
- **Port**: 5432 (internal only)
- **Description**: Database for SonarQube
- **Database**: sonar
- **User**: sonar

### Nginx
- **Ports**: 80, 443
- **Description**: Reverse proxy and load balancer
- **Configuration**: ./docker/nginx/

## Docker Image Features

### Multi-stage Build
- Optimized image size
- Separate build and runtime stages
- Security best practices

### Security
- Non-root user (nodejs:1001)
- Minimal base image (Alpine)
- Health checks enabled
- Signal handling with dumb-init

### Health Checks
All services include health checks:
```yaml
healthcheck:
  test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:3000/health"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 40s
```

## Environment Variables

### Application
```env
NODE_ENV=production
PORT=3000
LOG_LEVEL=info
```

### SonarQube
```env
SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true
SONAR_JDBC_URL=jdbc:postgresql://postgres:5432/sonar
SONAR_JDBC_USERNAME=sonar
SONAR_JDBC_PASSWORD=sonar
```

## Volumes

### Persistent Data
- `redis-data`: Redis persistence
- `sonarqube-data`: SonarQube data
- `sonarqube-extensions`: SonarQube plugins
- `sonarqube-logs`: SonarQube logs
- `postgres-data`: PostgreSQL data

### Mounted Volumes
- `./logs:/app/logs`: Application logs
- `./docker/nginx/nginx.conf`: Nginx configuration

## Networking

All services run on the `app-network` bridge network with subnet `172.20.0.0/16`.

## Best Practices

### Image Optimization
```dockerfile
# Use specific versions
FROM node:18-alpine

# Multi-stage builds
FROM node:18-alpine AS builder
FROM node:18-alpine AS production

# Layer caching
COPY package*.json ./
RUN npm ci
COPY . .
```

### Security
```dockerfile
# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

USER nodejs

# Health checks
HEALTHCHECK --interval=30s --timeout=3s CMD ...
```

### Logging
```bash
# View real-time logs
docker-compose logs -f

# View specific service
docker-compose logs -f app

# Last 100 lines
docker-compose logs --tail=100 app
```

## Troubleshooting

### Container won't start
```bash
# Check logs
docker-compose logs app

# Inspect container
docker inspect cicd-demo-app

# Check resource usage
docker stats
```

### Port already in use
```bash
# Find process using port
lsof -i :3000

# Use different port
docker run -p 3001:3000 cicd-pipeline-demo
```

### Clean up
```bash
# Remove all containers
docker-compose down

# Remove volumes
docker-compose down -v

# Remove images
docker rmi cicd-pipeline-demo

# Prune system
docker system prune -a
```

## Advanced Usage

### Build with Custom Tags
```bash
docker build \
  --build-arg BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ') \
  --build-arg VCS_REF=$(git rev-parse --short HEAD) \
  --build-arg VERSION=1.0.0 \
  -t cicd-pipeline-demo:1.0.0 \
  .
```

### Multi-platform Build
```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t cicd-pipeline-demo:latest \
  --push \
  .
```

### Override docker-compose Configuration
```bash
# Development override
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up

# Production configuration
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up
```

## Monitoring

### Container Health
```bash
# Check health status
docker ps --format "table {{.Names}}\t{{.Status}}"

# Detailed health check
docker inspect --format='{{json .State.Health}}' cicd-demo-app
```

### Resource Usage
```bash
# Real-time stats
docker stats

# Specific container
docker stats cicd-demo-app
```

## References

- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
