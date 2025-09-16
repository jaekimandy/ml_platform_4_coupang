# Coupang ML Platform - Deployment Guide

## Prerequisites

### Required Software
- **Docker Desktop** with Kubernetes enabled
- **Java 17+** (for building backend services)  
- **Node.js 18+** (for building dashboard)
- **Helm 3.x** (for Kubernetes deployment)

### Verify Prerequisites
```bash
docker --version
java -version  
node --version
helm version
kubectl cluster-info
```

## Quick Deployment Options

### Option 1: NodePort (Most Convenient) ⭐
```bash
cd coupang-ml-platform/helm
./install.sh nodeport
```

**Direct access URLs (no port-forwarding needed):**
- ML Dashboard: http://localhost:30300
- ML Gateway API: http://localhost:30080  
- Grafana: http://localhost:30301
- Triton Server: http://localhost:30800

### Option 2: ClusterIP + Port-forward (Production-like)
```bash
cd coupang-ml-platform/helm
./install.sh
```

**Requires port-forwarding for access:**
- ML Dashboard: http://localhost:3000
- ML Gateway API: http://localhost:8080
- Grafana: http://localhost:3001  
- Triton Server: http://localhost:8000

Both options will:
1. ✅ Check all prerequisites
2. ✅ Add required Helm repositories
3. ✅ Build all Docker images locally
4. ✅ Deploy the complete platform
5. ✅ Provide access URLs

### Option 2: Manual Build & Deploy
```bash
# 1. Build Docker images
cd scripts
./build-images.sh

# 2. Deploy with Helm
cd ../helm
helm install coupang-ml helm/coupang-ml-platform \
  --values helm/coupang-ml-platform/values-dev.yaml \
  --namespace ml-platform --create-namespace

# 3. Port forward services
kubectl port-forward -n ml-platform svc/coupang-ml-ml-dashboard 3000:3000
kubectl port-forward -n ml-platform svc/coupang-ml-ml-gateway 8080:8080
kubectl port-forward -n ml-platform svc/coupang-ml-grafana 3001:80
kubectl port-forward -n ml-platform svc/coupang-ml-triton-inference 8000:8000
```

## What Gets Built

### Docker Images
The build process creates these local Docker images:

1. **ML Gateway** (`localhost:5000/coupang/ml-gateway:1.0.0`)
   - Java Spring Boot API gateway
   - Handles ML inference routing and authentication

2. **Model Registry** (`localhost:5000/coupang/model-registry:1.0.0`)  
   - Model metadata and versioning service
   - Tracks ML model deployments

3. **Data Processor** (`localhost:5000/coupang/data-processor:1.0.0`)
   - Stream processing service for ML data pipelines
   - Kafka event processing

4. **ML Dashboard** (`localhost:5000/coupang/ml-dashboard:1.0.0`)
   - Next.js dashboard for monitoring and management
   - Real-time ML platform metrics

### Infrastructure Components (Helm Subcharts)
- **Apache Kafka** (Bitnami chart) - Event streaming
- **Redis** (Bitnami chart) - Feature store and caching  
- **PostgreSQL** (Bitnami chart) - Metadata storage
- **Prometheus** (Community chart) - Metrics collection
- **Grafana** (Community chart) - Monitoring dashboards
- **Triton Inference Server** - High-performance model serving

## Access URLs

After deployment, access the platform at:

- **ML Dashboard**: http://localhost:3000
- **ML Gateway API**: http://localhost:8080
- **Grafana Monitoring**: http://localhost:3001 (admin/admin)
- **Triton Inference**: http://localhost:8000

## Build Process Details

### Java Services Build
```bash
cd backend-services
./gradlew clean build -x test
```

### Next.js Dashboard Build  
```bash
cd frontend-dashboard
npm install
npm run build
```

### Docker Image Build
```bash
# Builds and pushes to local registry (localhost:5000)
cd scripts  
./build-images.sh
```

## Troubleshooting

### Common Issues

**"Image pull errors"**
- Run `./scripts/build-images.sh` to build images locally
- Check if local registry is running: `docker ps | grep registry`

**"Helm repositories not found"**  
- Run: `helm repo add bitnami https://charts.bitnami.com/bitnami`
- Run: `helm repo update`

**"Java build failed"**
- Ensure Java 17+ is installed and in PATH
- Check Gradle wrapper: `cd backend-services && ./gradlew --version`

**"Node.js build failed"**
- Ensure Node.js 18+ is installed  
- Clear npm cache: `npm cache clean --force`

### Resource Requirements

**Minimum System Requirements (Docker Desktop):**
- 8GB RAM
- 4 CPU cores  
- 20GB disk space
- Kubernetes enabled in Docker Desktop

**Deployed Resources:**
- ~15 pods across all services
- ~4GB total memory usage
- ~2 CPU cores total usage

## Development vs Production

### Local Development (Current Setup)
- Uses `localhost:5000` Docker registry
- Reduced resource limits for Docker Desktop
- Single-replica deployments
- Simplified authentication (disabled)

### Production Deployment (Future)
```bash
# Would use:
# - AWS ECR for Docker images
# - EKS for Kubernetes  
# - MSK for Kafka, ElastiCache for Redis
# - Multi-AZ deployment with load balancing
```

## Clean Up

```bash
# Uninstall platform
cd helm
./install.sh uninstall

# Clean Docker images
cd scripts  
./build-images.sh clean
```

This deployment guide ensures you can successfully build and run the Coupang ML Platform for interview demonstration purposes.