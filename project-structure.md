# Coupang ML Platform Infrastructure - Interview Project

## Project Focus
Building the **infrastructure platform** that enables Coupang's Search & Discovery and Ads ML teams to operate at scale:
- **Search & Discovery**: 20M+ weekly users, petabyte data processing, real-time inference
- **Ads Growth**: GMV forecasting, budget optimization, ROAS ML models
- **Platform Scale**: Billions of user interactions, sub-100ms inference latency

## Core Infrastructure Components

### 1. ML Data Pipeline Platform
```
User Events → Kafka → Spark → Feature Store → Model Training
    ↓
Log Processing → ETL → Data Lake → Analytics
```

### 2. ML Model Serving Platform  
```
Model Registry → Kubernetes → Triton Server → Load Balancer → APIs
    ↓
A/B Testing → Traffic Routing → Monitoring
```

### 3. Real-time Inference Infrastructure
```
Search Query → Feature Enrichment → ML Inference → Ranking → Response
    ↓
< 100ms end-to-end latency for 20M+ users
```

## Project Structure
```
coupang-ml-platform/
├── infrastructure/
│   ├── data-pipeline/          # Kafka, Spark, Airflow
│   ├── model-serving/          # Triton, K8s deployments  
│   ├── feature-store/          # Redis, feature management
│   └── monitoring/             # Prometheus, Grafana, alerts
├── backend-services/           # Java Spring Boot services
│   ├── ml-gateway/            # API gateway for ML services
│   ├── model-registry/        # Model metadata & versioning
│   ├── experiment-manager/    # A/B testing framework
│   └── data-processor/        # Stream processing service
├── ml-workloads/              # Sample ML use cases
│   ├── search-ranking/        # Search & discovery models
│   ├── ads-optimization/      # GMV forecasting, ROAS
│   └── recommendation/        # Personalization models
├── k8s-manifests/             # Kubernetes deployments
├── frontend-dashboard/        # Next.js monitoring UI
└── docs/                      # Architecture & runbooks
```

## Technical Alignment with Coupang
- **Backend**: Java Spring Boot (matching Coupang's stack)
- **Data Processing**: Kafka, Spark, Airflow (petabyte-scale ETL)
- **ML Serving**: Triton Inference Server (real-time, low-latency)
- **Container Platform**: Kubernetes (auto-scaling, reliability)
- **Monitoring**: Prometheus/Grafana (operational excellence)

## Key Engineering Challenges Demonstrated
1. **Scale**: Processing billions of events, serving 20M+ users
2. **Latency**: Sub-100ms inference for search ranking
3. **Reliability**: 99.9%+ uptime for mission-critical ML services  
4. **Efficiency**: Cost optimization for large-scale ML infrastructure
5. **Velocity**: Enabling ML teams to deploy models rapidly

This project showcases exactly what Coupang needs: **infrastructure engineering** that enables ML teams to focus on algorithms while the platform handles scale, reliability, and performance.