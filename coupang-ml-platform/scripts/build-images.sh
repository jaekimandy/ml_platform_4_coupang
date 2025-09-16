#!/bin/bash

# Coupang ML Platform - Docker Image Build Script
# Builds all required Docker images for local deployment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🐳 Building Coupang ML Platform Images${NC}"
echo "======================================="

# Configuration
DOCKER_REGISTRY="localhost:5000"  # Local registry for development
DOCKERHUB_REGISTRY="docker.io"
DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:-}"  # Set via environment variable
VERSION="1.0.0"
PUSH_TO_DOCKERHUB="${PUSH_TO_DOCKERHUB:-false}"  # Set to true to push to Docker Hub

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"
    
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker not found. Please install Docker.${NC}"
        exit 1
    fi
    
    if ! command -v java &> /dev/null; then
        echo -e "${RED}❌ Java not found. Please install Java 17+.${NC}"
        exit 1
    fi
    
    if ! command -v node &> /dev/null; then
        echo -e "${RED}❌ Node.js not found. Please install Node.js 18+.${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Prerequisites check passed${NC}"
}

# Docker Hub login function
dockerhub_login() {
    if [ "$PUSH_TO_DOCKERHUB" = "true" ]; then
        echo -e "${YELLOW}Setting up Docker Hub authentication...${NC}"

        if [ -z "$DOCKERHUB_USERNAME" ]; then
            echo -e "${RED}❌ DOCKERHUB_USERNAME environment variable not set${NC}"
            echo "Please set your Docker Hub username:"
            echo "  export DOCKERHUB_USERNAME=your-username"
            exit 1
        fi

        # Check if already logged in
        if docker info 2>/dev/null | grep -q "Username: $DOCKERHUB_USERNAME"; then
            echo -e "${GREEN}✅ Already logged into Docker Hub as $DOCKERHUB_USERNAME${NC}"
            return 0
        fi

        echo "Logging into Docker Hub as: $DOCKERHUB_USERNAME"

        # Try multiple authentication methods
        if [ -n "$DOCKERHUB_PASSWORD" ]; then
            # Method 1: Environment variable (for CI/CD)
            echo "Using password from environment variable..."
            echo "$DOCKERHUB_PASSWORD" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin
        elif [ -n "$DOCKERHUB_TOKEN" ]; then
            # Method 2: Access token (recommended)
            echo "Using access token from environment variable..."
            echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin
        else
            # Method 3: Interactive prompt (most secure)
            echo "Enter your Docker Hub password (or access token):"
            docker login -u "$DOCKERHUB_USERNAME"
        fi

        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ Successfully logged into Docker Hub${NC}"
        else
            echo -e "${RED}❌ Failed to login to Docker Hub${NC}"
            exit 1
        fi
    fi
}

# Start local Docker registry for development
start_local_registry() {
    echo -e "${YELLOW}Starting local Docker registry...${NC}"
    
    if ! docker ps | grep -q registry:2; then
        docker run -d -p 5000:5000 --restart=always --name registry registry:2 || true
    fi
    
    echo -e "${GREEN}✅ Local registry running at localhost:5000${NC}"
}

# Build Java backend services
build_java_services() {
    echo -e "${YELLOW}Building Java backend services...${NC}"
    
    cd ../backend-services
    
    # Create Gradle wrapper if it doesn't exist
    if [ ! -f gradlew ]; then
        echo "Creating Gradle wrapper..."
        gradle wrapper --gradle-version 8.4
    fi
    
    # Build all services
    gradle clean build -x test  # Skip tests for faster build
    
    echo -e "${GREEN}✅ Java services built successfully${NC}"
    cd ../scripts
}

# Build Docker images for Java services
build_java_docker_images() {
    echo -e "${YELLOW}Building Docker images for Java services...${NC}"

    # Determine target registry
    if [ "$PUSH_TO_DOCKERHUB" = "true" ]; then
        TARGET_REGISTRY="docker.io"
        TARGET_REPO_PREFIX="${DOCKERHUB_USERNAME}"
    else
        TARGET_REGISTRY="${DOCKER_REGISTRY}"
        TARGET_REPO_PREFIX="coupang"
    fi

    # ML Gateway
    echo "Building ML Gateway image..."
    cat > ../backend-services/ml-gateway/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
VOLUME /tmp
COPY build/libs/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","/app.jar"]
EOF

    cd ../backend-services/ml-gateway
    docker build -t ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/ml-gateway:${VERSION} .
    docker push ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/ml-gateway:${VERSION}
    cd ../../scripts
    
    # Model Registry (using same JAR structure)
    echo "Building Model Registry image..."
    mkdir -p ../backend-services/model-registry/build/libs
    cp ../backend-services/ml-gateway/build/libs/*.jar ../backend-services/model-registry/build/libs/ || echo "Using placeholder JAR"
    
    cat > ../backend-services/model-registry/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
VOLUME /tmp
COPY build/libs/*.jar app.jar
EXPOSE 8081
ENTRYPOINT ["java","-jar","/app.jar"]
EOF
    
    cd ../backend-services/model-registry
    docker build -t ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/model-registry:${VERSION} .
    docker push ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/model-registry:${VERSION}
    cd ../../scripts

    # Data Processor
    echo "Building Data Processor image..."
    mkdir -p ../backend-services/data-processor/build/libs
    cp ../backend-services/ml-gateway/build/libs/*.jar ../backend-services/data-processor/build/libs/ || echo "Using placeholder JAR"

    cat > ../backend-services/data-processor/Dockerfile << 'EOF'
FROM openjdk:17-jdk-slim
VOLUME /tmp
COPY build/libs/*.jar app.jar
EXPOSE 8082
ENTRYPOINT ["java","-jar","/app.jar"]
EOF

    cd ../backend-services/data-processor
    docker build -t ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/data-processor:${VERSION} .
    docker push ${TARGET_REGISTRY}/${TARGET_REPO_PREFIX}/data-processor:${VERSION}
    cd ../../scripts
    
    echo -e "${GREEN}✅ Java Docker images built and pushed${NC}"
}

# Push images to Docker Hub
push_to_dockerhub() {
    if [ "$PUSH_TO_DOCKERHUB" = "true" ]; then
        echo -e "${YELLOW}Pushing images to Docker Hub...${NC}"

        # Tag and push ML Gateway
        echo "Tagging and pushing ML Gateway..."
        docker tag ${DOCKER_REGISTRY}/coupang/ml-gateway:${VERSION} ${DOCKERHUB_USERNAME}/ml-gateway:${VERSION}
        docker push ${DOCKERHUB_USERNAME}/ml-gateway:${VERSION}

        # Tag and push Model Registry
        echo "Tagging and pushing Model Registry..."
        docker tag ${DOCKER_REGISTRY}/coupang/model-registry:${VERSION} ${DOCKERHUB_USERNAME}/model-registry:${VERSION}
        docker push ${DOCKERHUB_USERNAME}/model-registry:${VERSION}

        # Tag and push Data Processor
        echo "Tagging and pushing Data Processor..."
        docker tag ${DOCKER_REGISTRY}/coupang/data-processor:${VERSION} ${DOCKERHUB_USERNAME}/data-processor:${VERSION}
        docker push ${DOCKERHUB_USERNAME}/data-processor:${VERSION}

        echo -e "${GREEN}✅ All images pushed to Docker Hub${NC}"

        # Update Helm values to use Docker Hub
        echo -e "${YELLOW}Updating Helm values to use Docker Hub images...${NC}"

        cat > ../helm/coupang-ml-platform/values-dockerhub.yaml << EOF
# Docker Hub configuration - using pushed images

mlGateway:
  image:
    registry: docker.io
    repository: ${DOCKERHUB_USERNAME}/ml-gateway
    tag: "${VERSION}"
    pullPolicy: Always

modelRegistry:
  image:
    registry: docker.io
    repository: ${DOCKERHUB_USERNAME}/model-registry
    tag: "${VERSION}"
    pullPolicy: Always

dataProcessor:
  image:
    registry: docker.io
    repository: ${DOCKERHUB_USERNAME}/data-processor
    tag: "${VERSION}"
    pullPolicy: Always

# Note: Dashboard image needs to be built separately with Next.js
EOF

        echo -e "${GREEN}✅ Created values-dockerhub.yaml for Helm deployment${NC}"
    fi
}

# Build Next.js dashboard
build_dashboard() {
    echo -e "${YELLOW}Building Next.js ML Dashboard...${NC}"
    
    cd ../frontend-dashboard
    
    # Install dependencies and build
    npm install
    npm run build
    
    # Build Docker image
    docker build -t ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION} .
    docker push ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION}
    
    cd ../scripts
    
    echo -e "${GREEN}✅ ML Dashboard built and pushed${NC}"
}

# Update Helm values for local registry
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

# Use smaller resources for development
mlGateway:
  resources:
    requests:
      memory: "128Mi"
      cpu: "50m"
    limits:
      memory: "512Mi"
      cpu: "250m"
  replicaCount: 1

tritonInference:
  replicaCount: 1
  resources:
    requests:
      memory: "256Mi"
      cpu: "100m"
    limits:
      memory: "1Gi"
      cpu: "500m"
EOF
    
    echo -e "${GREEN}✅ Helm values updated for local development${NC}"
}

# Display next steps
display_next_steps() {
    echo ""
    echo -e "${GREEN}🎉 All images built successfully!${NC}"
    echo "=================================="
    echo ""
    echo "Next steps:"
    echo "  1. Deploy the platform:"
    echo "     cd helm && ./install.sh --values values-dev.yaml"
    echo ""
    echo "  2. Or deploy manually:"
    echo "     helm install coupang-ml helm/coupang-ml-platform \\"
    echo "       --values helm/coupang-ml-platform/values-dev.yaml \\"
    echo "       --namespace ml-platform --create-namespace"
    echo ""
    echo "Built images:"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/ml-gateway:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/model-registry:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/data-processor:${VERSION}"
    echo "  📦 ${DOCKER_REGISTRY}/coupang/ml-dashboard:${VERSION}"
}

# Main execution
main() {
    check_prerequisites
    dockerhub_login

    # Only start local registry if not pushing to Docker Hub
    if [ "$PUSH_TO_DOCKERHUB" != "true" ]; then
        start_local_registry
    fi

    build_java_services
    build_java_docker_images
    build_dashboard
    update_helm_values
    display_next_steps
}

# Handle command line arguments
case "${1:-build}" in
    "build")
        main
        ;;
    "clean")
        echo -e "${YELLOW}Cleaning up images and registry...${NC}"
        docker stop registry || true
        docker rm registry || true
        docker image prune -f
        echo -e "${GREEN}✅ Cleanup complete${NC}"
        ;;
    "registry")
        start_local_registry
        ;;
    *)
        echo "Usage: $0 [build|clean|registry]"
        exit 1
        ;;
esac