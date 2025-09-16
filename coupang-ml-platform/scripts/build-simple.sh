#!/bin/bash

# Simplified build script for demo purposes
# Creates mock JAR files and builds Docker images

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🐳 Building Coupang ML Platform Images (Demo Mode)${NC}"
echo "=================================================="

# Configuration
DOCKER_REGISTRY="localhost:5000"
VERSION="1.0.0"

# Start local Docker registry
start_local_registry() {
    echo -e "${YELLOW}Starting local Docker registry...${NC}"
    
    if ! docker ps | grep -q registry:2; then
        docker run -d -p 5000:5000 --restart=always --name registry registry:2 || true
    fi
    
    echo -e "${GREEN}✅ Local registry running at localhost:5000${NC}"
}

# Create mock JAR files for demo
create_mock_jars() {
    echo -e "${YELLOW}Creating mock JAR files for demo...${NC}"
    
    cd ../backend-services
    
    # Create build directories
    mkdir -p ml-gateway/build/libs
    mkdir -p model-registry/build/libs  
    mkdir -p data-processor/build/libs
    
    # Create a simple mock JAR file (empty JAR for demo)
    echo "public class DemoApp { public static void main(String[] args) { System.out.println(\"Coupang ML Platform Demo\"); } }" > DemoApp.java
    javac DemoApp.java
    jar cf ml-gateway/build/libs/ml-gateway-1.0.0.jar DemoApp.class
    cp ml-gateway/build/libs/ml-gateway-1.0.0.jar model-registry/build/libs/model-registry-1.0.0.jar
    cp ml-gateway/build/libs/ml-gateway-1.0.0.jar data-processor/build/libs/data-processor-1.0.0.jar
    
    # Clean up
    rm DemoApp.java DemoApp.class
    
    cd ../scripts
    echo -e "${GREEN}✅ Mock JAR files created${NC}"
}

# Build Docker images
build_docker_images() {
    echo -e "${YELLOW}Building Docker images...${NC}"
    
    # ML Gateway
    echo "Building ML Gateway image..."
    cat > ../backend-services/ml-gateway/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY build/libs/*.jar app.jar
EXPOSE 8080
CMD ["java", "-jar", "app.jar"]
EOF
    
    cd ../backend-services/ml-gateway
    docker build -t ${DOCKER_REGISTRY}/coupang/ml-gateway:${VERSION} .
    docker push ${DOCKER_REGISTRY}/coupang/ml-gateway:${VERSION}
    cd ../../scripts
    
    # Model Registry
    echo "Building Model Registry image..."
    cat > ../backend-services/model-registry/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY build/libs/*.jar app.jar
EXPOSE 8081
CMD ["java", "-jar", "app.jar"]
EOF
    
    cd ../backend-services/model-registry
    docker build -t ${DOCKER_REGISTRY}/coupang/model-registry:${VERSION} .
    docker push ${DOCKER_REGISTRY}/coupang/model-registry:${VERSION}
    cd ../../scripts
    
    # Data Processor
    echo "Building Data Processor image..."
    cat > ../backend-services/data-processor/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY build/libs/*.jar app.jar
EXPOSE 8082
CMD ["java", "-jar", "app.jar"]
EOF
    
    cd ../backend-services/data-processor
    docker build -t ${DOCKER_REGISTRY}/coupang/data-processor:${VERSION} .
    docker push ${DOCKER_REGISTRY}/coupang/data-processor:${VERSION}
    cd ../../scripts
    
    echo -e "${GREEN}✅ Java Docker images built${NC}"
}

# Build Next.js dashboard
build_dashboard() {
    echo -e "${YELLOW}Building Next.js ML Dashboard...${NC}"
    
    cd ../frontend-dashboard
    
    # Create a simple package.json if it doesn't exist
    if [ ! -f package.json ]; then
        cat > package.json << 'EOF'
{
  "name": "coupang-ml-dashboard",
  "version": "1.0.0",
  "scripts": {
    "build": "echo 'Mock build complete'",
    "start": "echo 'Mock dashboard running on port 3000'"
  }
}
EOF
    fi
    
    # Create a simple mock build
    mkdir -p .next/standalone
    echo "console.log('Coupang ML Dashboard Demo');" > .next/standalone/server.js
    
    # Create simple Dockerfile
    cat > Dockerfile << 'EOF'
FROM node:18-alpine
WORKDIR /app
COPY package.json ./
COPY .next/standalone/server.js ./
EXPOSE 3000
CMD ["node", "server.js"]
EOF
    
    docker build -t ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION} .
    docker push ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION}
    
    cd ../scripts
    echo -e "${GREEN}✅ ML Dashboard built${NC}"
}

# Update Helm values
update_helm_values() {
    echo -e "${YELLOW}Updating Helm values for local registry...${NC}"
    
    cat > ../helm/coupang-ml-platform/values-dev.yaml << EOF
# Development values with local Docker registry

global:
  imageRegistry: "${DOCKER_REGISTRY}"

mlGateway:
  image:
    registry: ${DOCKER_REGISTRY}
    repository: coupang/ml-gateway
    tag: "${VERSION}"
    pullPolicy: Always

modelRegistry:
  image:
    registry: ${DOCKER_REGISTRY}
    repository: coupang/model-registry
    tag: "${VERSION}"
    pullPolicy: Always

dataProcessor:
  image:
    registry: ${DOCKER_REGISTRY}
    repository: coupang/data-processor
    tag: "${VERSION}"
    pullPolicy: Always

mlDashboard:
  image:
    registry: ${DOCKER_REGISTRY}
    repository: coupang/ml-dashboard
    tag: "${VERSION}"
    pullPolicy: Always

# Minimal resources for demo
mlGateway:
  resources:
    requests:
      memory: "64Mi"
      cpu: "25m"
    limits:
      memory: "256Mi"
      cpu: "100m"
  replicaCount: 1

tritonInference:
  replicaCount: 1
  resources:
    requests:
      memory: "128Mi"
      cpu: "50m"
    limits:
      memory: "512Mi"
      cpu: "200m"
EOF
    
    echo -e "${GREEN}✅ Helm values updated${NC}"
}

# Main execution
main() {
    start_local_registry
    create_mock_jars
    build_docker_images
    build_dashboard
    update_helm_values
    
    echo ""
    echo -e "${GREEN}🎉 All images built successfully!${NC}"
    echo "=================================="
    echo ""
    echo "Built images:"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/ml-gateway:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/model-registry:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/data-processor:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION}"
    echo ""
    echo "Next step: cd ../helm && ./install.sh nodeport"
}

main