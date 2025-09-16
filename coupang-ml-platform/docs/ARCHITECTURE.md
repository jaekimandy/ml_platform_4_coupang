# Coupang ML Platform Architecture

## Overview
The Coupang ML Platform is designed to support large-scale machine learning workloads for e-commerce applications, specifically targeting the infrastructure needs identified in the Principal Cloud Infra Engineer role.

## System Architecture

```mermaid
graph TB
    subgraph "Client Applications"
        A[Search & Discovery Team]
        B[Ads Growth Team]
        C[Other ML Teams]
        U[Users/Browsers]
    end

    subgraph "Frontend Layer"
        N[ML Dashboard<br/>Next.js React]
    end

    subgraph "API Gateway Layer"
        D[ML Gateway<br/>Java Spring Boot]
    end

    subgraph "ML Serving Layer"
        E[Triton Inference Server]
        F[Model Registry<br/>⚠️ Disabled - No Implementation]
        G[Data Processor<br/>⚠️ Disabled - No Implementation]
    end

    subgraph "Data Layer"
        H[Apache Kafka<br/>Event Streaming]
        I[Redis<br/>Feature Store]
        J[PostgreSQL<br/>Metadata & ML Gateway DB]
    end

    subgraph "Infrastructure Layer"
        K[Kubernetes<br/>Container Orchestration]
        L[Prometheus<br/>Monitoring]
        M[Grafana<br/>Visualization]
    end

    U --> N
    A --> D
    B --> D
    C --> D
    N --> D
    N --> M
    D --> E
    D --> J
    D --> I
    E --> I
    H --> D
    K --> E
    K --> D
    K --> N
    L --> M
```

## Key Components

### 1. ML Dashboard (Next.js React)
**Purpose**: Real-time monitoring and management interface for ML infrastructure
- **Technology**: Next.js 14, React, TypeScript
- **Deployment**: Docker container (`jkim711/ml-dashboard:1.0.2`)
- **Access**: NodePort 30300 (http://localhost:30300)
- **Features**:
  - Real-time ML platform metrics visualization
  - System health monitoring dashboard
  - Quick access links to all platform services
  - Auto-refreshing performance indicators
  - Responsive design for mobile/desktop

**Key Metrics Displayed**:
- Total inference count with growth rates
- Active model count and types
- Average latency with target comparisons
- Throughput (QPS) with peak indicators
- System service status monitoring

### 2. ML Gateway (Java Spring Boot)
**Purpose**: Central API gateway for all ML inference requests
- **Technology**: Java 17, Spring Boot 3.x
- **Deployment**: Docker container (`jkim711/ml-gateway:1.0.0`)
- **Access**: NodePort 30080 (http://localhost:30080)
- **Database**: PostgreSQL via NodePort 30432
- **Cache**: Redis via NodePort 30379
- **Responsibilities**:
  - Request routing and load balancing
  - Authentication and authorization
  - Rate limiting and throttling
  - Request/response logging and metrics
  - Circuit breaker patterns for fault tolerance

**Current Implementation Status**:
- ✅ Spring Boot application deployed and running
- ✅ Connected to PostgreSQL and Redis via NodePort
- ✅ Health check endpoint available
- ⚠️ Triton integration pending (Triton service startup issues)
- ✅ Auto-scaling configuration (3-20 instances)

### 3. Triton Inference Server
**Purpose**: High-performance model serving infrastructure
- **Technology**: NVIDIA Triton Inference Server (`nvidia/tritonserver:23.10-py3`)
- **Access**: NodePort 30800 (http://localhost:30800)
- **Current Status**: ⚠️ Enabled but pods pending startup
- **Capabilities**:
  - Multi-framework support (TensorFlow, PyTorch, ONNX)
  - Dynamic batching for optimal throughput
  - Model versioning and A/B testing
  - GPU acceleration with TensorRT

**Planned Use Cases**:
- Search ranking models (TensorFlow)
- Ads optimization models (PyTorch)
- Recommendation engines (mixed frameworks)

### 4. Disabled Services (No Implementation Available)

**Model Registry**:
- **Purpose**: Model lifecycle management and versioning
- **Status**: ❌ Disabled - No actual implementation
- **Would Handle**: Model metadata, versioning, deployment tracking

**Data Processor**:
- **Purpose**: Stream processing for ML data pipelines
- **Status**: ❌ Disabled - No actual implementation
- **Would Handle**: Kafka event processing, feature engineering, real-time transformations

### 5. Data Infrastructure

**Apache Kafka**:
- **Status**: ✅ Running (ClusterIP - internal access only)
- **Purpose**: Event streaming for real-time data
- **Features**: User interaction logging, model training data pipelines
- **Current Use**: Available for ML Gateway event streaming

**Redis Feature Store**:
- **Status**: ✅ Running with NodePort access
- **Access**: NodePort 30379 (redis://localhost:30379)
- **Purpose**: Real-time feature serving and caching
- **Features**: Sub-millisecond feature lookup, user context caching
- **Current Use**: Connected to ML Gateway for session/feature storage

**PostgreSQL**:
- **Status**: ✅ Running with NodePort access
- **Access**: NodePort 30432 (postgresql://localhost:30432)
- **Database**: `mlplatform` with user `mluser`
- **Purpose**: ML Gateway application database
- **Features**: Model metadata, experiment tracking, system configuration
- **Current Use**: Primary database for ML Gateway application

### 6. Monitoring & Observability

**Prometheus**:
- **Status**: ✅ Running (ClusterIP - internal metrics collection)
- **Purpose**: Real-time metrics collection and storage
- **Features**: Custom ML metrics, infrastructure monitoring
- **Retention**: 15 days of metrics data

**Grafana**:
- **Status**: ✅ Running with NodePort access
- **Access**: NodePort 30301 (http://localhost:30301)
- **Credentials**: admin/admin
- **Purpose**: Metrics visualization and dashboarding
- **Features**: ML platform dashboards, alerting, incident management

**ML Dashboard (Custom)**:
- **Status**: ✅ Running with NodePort access
- **Access**: NodePort 30300 (http://localhost:30300)
- **Purpose**: Real-time ML platform overview
- **Features**: Live metrics, system health, quick access links

**Key Metrics Available**:
- Inference latency (P50, P95, P99)
- Throughput (QPS) with live updates
- Error rates and success rates
- System resource utilization (CPU, Memory)
- Service health status monitoring

## Current Deployment Status

### ✅ Working Services
- **ML Dashboard**: http://localhost:30300 (React UI with live metrics)
- **ML Gateway**: http://localhost:30080 (Spring Boot API with health check)
- **Grafana**: http://localhost:30301 (admin/admin - monitoring dashboards)
- **PostgreSQL**: localhost:30432 (ML Gateway database)
- **Redis**: localhost:30379 (Feature store and caching)
- **Prometheus**: Internal metrics collection
- **Kafka + Zookeeper**: Internal event streaming

### ⚠️ Pending Services
- **Triton Inference Server**: Enabled but pods pending startup (port 30800)

### ❌ Disabled Services
- **Model Registry**: No implementation available
- **Data Processor**: No implementation available

### 🐳 Docker Images Used
- `jkim711/ml-dashboard:1.0.2` - Custom Next.js dashboard
- `jkim711/ml-gateway:1.0.0` - Spring Boot ML API gateway
- `nvidia/tritonserver:23.10-py3` - NVIDIA Triton (pending)
- Standard Bitnami images for PostgreSQL, Redis, Kafka

## Scalability Design

### Horizontal Scaling
- **ML Gateway**: Auto-scales from 3 to 20 instances based on CPU/memory
- **Triton Servers**: Scales based on inference queue length and latency
- **Data Processing**: Kafka partitioning for parallel processing

### Performance Optimizations
- **Model Optimization**: TensorRT for GPU acceleration
- **Batching**: Dynamic batching for optimal throughput
- **Caching**: Multi-layer caching (Redis, application-level)
- **Load Balancing**: Intelligent routing based on model type and load

### High Availability
- **Multi-AZ Deployment**: Services distributed across availability zones
- **Circuit Breakers**: Fault isolation and graceful degradation
- **Data Replication**: Multi-replica setup for critical data stores
- **Backup & Recovery**: Automated backup strategies

## Security & Compliance
- **Authentication**: OAuth 2.0 / JWT tokens
- **Authorization**: Role-based access control (RBAC)
- **Network Security**: Service mesh with mTLS
- **Data Encryption**: At-rest and in-transit encryption
- **Audit Logging**: Comprehensive audit trails

## Development & Deployment

### GitOps Workflow
- **Source Control**: All configurations in Git
- **CI/CD Pipeline**: Automated testing and deployment
- **Model Deployment**: Canary deployments with automatic rollback
- **Infrastructure as Code**: Helm charts and Terraform

### Development Environment
- **Local Development**: Docker Desktop with Kubernetes
- **Testing**: Comprehensive unit, integration, and load testing
- **Staging**: Production-like environment for validation
- **Production**: Blue-green deployment strategy

## Interview Discussion Points

### Technical Leadership
1. **Architecture Decisions**:
   - Why Triton over other serving solutions?
   - Trade-offs between latency and throughput
   - Choice of Java for ML Gateway vs. other languages

2. **Scalability Challenges**:
   - Handling 10X traffic growth
   - Cost optimization strategies
   - Multi-region deployment considerations

3. **Operational Excellence**:
   - Monitoring and alerting strategies
   - Incident response procedures
   - Capacity planning methodologies

### Business Impact
- **Search & Discovery**: 50%+ of Coupang sales attributed to search/recommendations
- **Ads Growth**: GMV optimization and ROAS improvement
- **Developer Productivity**: Reduced time-to-deployment for ML models
- **Cost Efficiency**: Optimized resource utilization at scale

This architecture demonstrates the technical depth and practical experience expected for a Principal Cloud Infrastructure Engineer role, specifically focusing on the ML platform infrastructure that enables Coupang's Search & Discovery and Ads Growth teams to operate at scale.