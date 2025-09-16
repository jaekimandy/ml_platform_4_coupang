# Coupang ML Platform Infrastructure

A production-ready ML platform designed to support Coupang's Search & Discovery and Ads Growth teams. Built for scale, performance, and reliability.

## 🎯 Project Purpose

This project demonstrates the technical expertise required for **Coupang's Principal Cloud Infra Engineer** role, specifically focusing on MLOps infrastructure that enables:

- **Search & Discovery**: 20M+ weekly users, petabyte-scale data processing
- **Ads Growth**: GMV forecasting, ROAS optimization, budget allocation
- **Platform Scale**: Sub-100ms inference latency, 10X scalability

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Client Apps   │    │   ML Gateway    │    │  Model Serving  │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ • Search Team   │───▶│ • Java Spring   │───▶│ • Triton Server │
│ • Ads Team      │    │ • API Routing   │    │ • A/B Testing   │
│ • Other ML Apps │    │ • Auth & Rate   │    │ • Auto-scaling  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Infrastructure Layer                           │
├─────────────────────────────────────────────────────────────────┤
│  Kafka (Events)  │  Redis (Features)  │  PostgreSQL (Metadata) │
│  Kubernetes      │  Prometheus        │  Grafana               │
└─────────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites
- Docker Desktop with Kubernetes enabled
- Java 17+
- Node.js 18+
- Helm 3.x

### Installation

#### Quick Start (NodePort - Most Convenient)
```bash
git clone <repository>
cd coupang-ml-platform

# Deploy with direct access (no port-forwarding needed)
cd helm
./install.sh nodeport

# Access services directly
# ML Dashboard: http://localhost:30300
# ML Gateway API: http://localhost:30080
# Grafana: http://localhost:30301
# Triton Server: http://localhost:30800
```

#### Production-Like Deployment (ClusterIP)
```bash
git clone <repository>
cd coupang-ml-platform

# Deploy with production-like services
cd helm
./install.sh

# Access services (requires port-forwarding)
# ML Dashboard: http://localhost:3000
# ML Gateway API: http://localhost:8080
# Grafana: http://localhost:3001
# Triton Server: http://localhost:8000
```

#### Manual Build & Deploy
```bash
# 1. Build Docker images first
cd scripts
./build-images.sh

# 2. Deploy with Helm
cd ../helm
helm install coupang-ml coupang-ml-platform \
  --values values-dev.yaml \
  --namespace ml-platform --create-namespace
```

## 📋 Key Features

### 🔧 Technical Capabilities
- **High-Performance Serving**: Triton Inference Server with TensorRT optimization
- **Scalable Architecture**: Kubernetes-native with horizontal auto-scaling
- **Multi-Framework Support**: TensorFlow, PyTorch, ONNX model serving
- **Real-time Features**: Redis-based feature store with sub-ms latency
- **Event Streaming**: Kafka for real-time data processing
- **Comprehensive Monitoring**: Prometheus metrics + Grafana dashboards

### 🎯 ML Use Cases Supported
- **Search Ranking**: Product search and discovery optimization
- **Ads Optimization**: GMV forecasting and ROAS prediction
- **Recommendations**: Real-time personalization and collaborative filtering
- **A/B Testing**: Experiment management and traffic routing

### 🔒 Production-Ready Features
- **Security**: RBAC, mTLS, secrets management
- **Observability**: Structured logging, distributed tracing, custom metrics
- **Reliability**: Circuit breakers, graceful degradation, disaster recovery
- **DevOps**: GitOps workflows, Infrastructure as Code, automated deployments

## 📁 Project Structure

```
coupang-ml-platform/
├── backend-services/           # Java Spring Boot microservices
│   ├── ml-gateway/            # API gateway and request routing
│   ├── model-registry/        # Model metadata and versioning
│   ├── experiment-manager/    # A/B testing framework
│   └── data-processor/        # Stream processing service
├── frontend-dashboard/        # Next.js monitoring dashboard
├── helm/                      # Kubernetes deployment charts
│   └── coupang-ml-platform/   # Main Helm chart
├── ml-models/                 # Sample ML model configurations
│   ├── search-ranking/        # Search & discovery models
│   └── ads-optimization/      # Ads growth models
├── docs/                      # Architecture and guides
│   ├── ARCHITECTURE.md        # System design documentation
│   └── INTERVIEW_GUIDE.md     # Interview preparation guide
└── scripts/                   # Deployment and utility scripts
```

## 🎓 Interview Preparation

This project is specifically designed for the **Coupang Principal Cloud Infra Engineer** interview:

### Technical Demonstrations
- ✅ Large-scale distributed system design
- ✅ Kubernetes and cloud platform expertise  
- ✅ ML infrastructure and MLOps practices
- ✅ Java backend services development
- ✅ Performance optimization and scalability
- ✅ Monitoring and operational excellence

### Key Discussion Points
- **Scale**: Handling 20M+ weekly search queries with sub-100ms latency
- **Architecture**: Event-driven design supporting petabyte-scale data
- **Technology**: Java/Spring Boot alignment with Coupang's stack
- **Business Impact**: Direct support for Search & Discovery and Ads Growth teams
- **Leadership**: Platform design enabling team productivity and velocity

See [INTERVIEW_GUIDE.md](docs/INTERVIEW_GUIDE.md) for detailed preparation materials.

## 📊 Monitoring & Metrics

### Key Performance Indicators
- **Inference Latency**: P50, P95, P99 response times
- **Throughput**: Requests per second (QPS)
- **Model Accuracy**: Real-time accuracy monitoring
- **System Health**: Infrastructure and service availability
- **Cost Efficiency**: Resource utilization and optimization

### Dashboards
- **ML Performance**: Inference metrics and model performance
- **Infrastructure**: Kubernetes cluster and resource monitoring  
- **Business Metrics**: Search conversion, ads ROAS, recommendation CTR
- **Operational**: Error rates, SLA compliance, capacity planning

## 🔧 Technology Stack

### Backend Services
- **Java 17** with **Spring Boot 3.x**
- **gRPC** for high-performance inter-service communication
- **Apache Kafka** for event streaming
- **PostgreSQL** for metadata storage
- **Redis** for feature store and caching

### ML Infrastructure
- **NVIDIA Triton Inference Server** for model serving
- **TensorFlow**, **PyTorch** model support
- **TensorRT** for GPU optimization
- **Dynamic batching** for throughput optimization

### Platform Infrastructure
- **Kubernetes** for container orchestration
- **Helm** for application deployment
- **Prometheus** for metrics collection
- **Grafana** for visualization and alerting

### Frontend
- **Next.js 14** with **TypeScript**
- **React** for dashboard components
- **Tailwind CSS** for styling
- **Real-time WebSocket** for live metrics

## 🚀 Deployment Options

### Built Docker Images
The platform includes these custom services that require Docker images:

**Backend Services (Java Spring Boot)**:
- `coupang/ml-gateway:1.0.0` - API gateway and request routing
- `coupang/model-registry:1.0.0` - Model metadata and versioning  
- `coupang/data-processor:1.0.0` - Stream processing service

**Frontend Service**:
- `coupang/ml-dashboard:1.0.0` - Next.js monitoring dashboard

**Build Process**:
```bash
# Automatic (included in install.sh)
cd helm && ./install.sh nodeport

# Manual build
cd scripts && ./build-images.sh
```

### Local Development (Docker Desktop)
- **NodePort Services**: Direct access without port-forwarding
- **ClusterIP + Port-forward**: Production-like networking
- Single-node Kubernetes cluster
- Reduced resource requirements
- Local Docker registry (localhost:5000)

### Production (AWS)
- **EKS** for managed Kubernetes
- **MSK** for managed Kafka
- **ElastiCache** for managed Redis
- **RDS** for managed PostgreSQL
- **ECR** for Docker images
- **S3** for model artifacts
- **ALB Ingress** for traffic routing
- **CloudWatch** for monitoring

## 📈 Scalability Design

### Horizontal Scaling
- **ML Gateway**: 3-20 instances based on load
- **Triton Servers**: Scale based on inference queue
- **Data Processing**: Kafka partition-based scaling
- **Feature Store**: Redis cluster sharding

### Performance Optimization
- **Model Serving**: TensorRT GPU acceleration
- **Batching**: Dynamic batching for optimal throughput
- **Caching**: Multi-layer caching strategy
- **Load Balancing**: Intelligent request routing

## 🔐 Security & Compliance

- **Authentication**: OAuth 2.0 / JWT tokens
- **Authorization**: Role-based access control
- **Network**: Service mesh with mutual TLS
- **Data**: Encryption at rest and in transit
- **Audit**: Comprehensive logging and compliance

## 📞 Support & Contact

For questions about this project or the associated interview preparation:

- **Quick Start**: Run `cd helm && ./install.sh nodeport` for easiest setup
- **Build Issues**: Run `cd scripts && ./build-images.sh` to build Docker images
- **Architecture Questions**: See [ARCHITECTURE.md](docs/ARCHITECTURE.md)  
- **Deployment Guide**: See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions
- **Interview Prep**: See [INTERVIEW_GUIDE.md](docs/INTERVIEW_GUIDE.md)
- **Technical Issues**: Check logs with `kubectl logs -f deployment/ml-gateway -n ml-platform`

### Available Commands
```bash
# Quick deployment options
./install.sh nodeport     # NodePort services (most convenient)
./install.sh              # ClusterIP + port-forward (production-like)
./install.sh production   # Full production configuration
./install.sh uninstall    # Remove platform
./install.sh status       # Check deployment status

# Manual build process
./scripts/build-images.sh # Build all Docker images
```

---

**Built for Coupang Principal Cloud Infra Engineer Interview**  
*Demonstrating MLOps platform expertise at scale*