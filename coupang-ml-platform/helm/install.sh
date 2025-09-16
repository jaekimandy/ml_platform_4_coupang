#!/bin/bash

# Coupang ML Platform - Helm Installation Script
# This script deploys the complete ML infrastructure platform

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="ml-platform"
RELEASE_NAME="coupang-ml"
CHART_PATH="./coupang-ml-platform"

echo -e "${GREEN}🚀 Installing Coupang ML Platform${NC}"
echo "=================================="

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"
    
    # Check if kubectl is available
    if ! command -v kubectl &> /dev/null; then
        echo -e "${RED}❌ kubectl not found. Please install kubectl.${NC}"
        exit 1
    fi
    
    # Check if helm is available
    if ! command -v helm &> /dev/null; then
        echo -e "${RED}❌ helm not found. Please install Helm.${NC}"
        exit 1
    fi
    
    # Check if Kubernetes is accessible
    if ! kubectl cluster-info &> /dev/null; then
        echo -e "${RED}❌ Cannot access Kubernetes cluster. Please check your kubeconfig.${NC}"
        exit 1
    fi
    
    # Check if Docker Desktop Kubernetes is running
    CONTEXT=$(kubectl config current-context)
    if [[ "$CONTEXT" != "docker-desktop" ]]; then
        echo -e "${YELLOW}⚠️  Current context is not docker-desktop. Make sure you're using the right cluster.${NC}"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    
    echo -e "${GREEN}✅ Prerequisites check passed${NC}"
}

# Add required Helm repositories
add_helm_repos() {
    echo -e "${YELLOW}Adding Helm repositories...${NC}"
    
    helm repo add bitnami https://charts.bitnami.com/bitnami
    helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
    helm repo add grafana https://grafana.github.io/helm-charts
    helm repo update
    
    echo -e "${GREEN}✅ Helm repositories updated${NC}"
}

# Build Docker images if needed
build_images() {
    if [ "$SKIP_BUILD" != "true" ]; then
        echo -e "${YELLOW}Building Docker images...${NC}"
        cd ../scripts
        ./build-images.sh
        cd ../helm
        echo -e "${GREEN}✅ Images built successfully${NC}"
    else
        echo -e "${YELLOW}Skipping image build (SKIP_BUILD=true)${NC}"
    fi
}

# Install the platform
install_platform() {
    echo -e "${YELLOW}Installing Coupang ML Platform...${NC}"
    
    # Determine values files to use
    VALUES_FILES="--values $CHART_PATH/values.yaml"
    if [ -f "$CHART_PATH/values-dockerhub.yaml" ]; then
        VALUES_FILES="$VALUES_FILES --values $CHART_PATH/values-dockerhub.yaml"
        echo -e "${YELLOW}Using Docker Hub configuration with pushed images${NC}"
    elif [ -f "$CHART_PATH/values-dev.yaml" ]; then
        VALUES_FILES="$VALUES_FILES --values $CHART_PATH/values-dev.yaml"
        echo -e "${YELLOW}Using development configuration with local images${NC}"
    fi
    if [ -n "$VALUES_OVERRIDE" ]; then
        VALUES_FILES="$VALUES_FILES $VALUES_OVERRIDE"
        echo -e "${YELLOW}Using additional values override${NC}"
    fi
    
    # Check if namespace exists and set create-namespace flag accordingly
    echo -e "${YELLOW}Checking namespace status...${NC}"
    sleep 2  # Small delay to ensure kubectl state is stable

    CREATE_NS_FLAG=""
    NS_EXISTS=$(kubectl get namespace $NAMESPACE 2>/dev/null | wc -l)
    if [ "$NS_EXISTS" -gt 1 ]; then
        echo -e "${YELLOW}Namespace $NAMESPACE already exists, skipping namespace creation${NC}"
        CREATE_NS_FLAG=""
    else
        echo -e "${YELLOW}Namespace $NAMESPACE does not exist, will create it${NC}"
        CREATE_NS_FLAG="--create-namespace"
    fi

    # Give kubernetes time to process any pending operations
    echo -e "${YELLOW}Waiting for Kubernetes to stabilize...${NC}"
    sleep 5

    # Final check right before helm command
    echo -e "${YELLOW}Final namespace check before helm install...${NC}"
    if kubectl get namespace $NAMESPACE >/dev/null 2>&1; then
        echo -e "${YELLOW}Confirmed: Namespace $NAMESPACE exists, removing --create-namespace flag${NC}"
        CREATE_NS_FLAG=""
    else
        echo -e "${YELLOW}Confirmed: Namespace $NAMESPACE does not exist, keeping --create-namespace flag${NC}"
        CREATE_NS_FLAG="--create-namespace"
    fi

    # Final stabilization delay
    sleep 3

    # Install with custom values for local Docker Desktop
    helm upgrade --install $RELEASE_NAME $CHART_PATH \
        --namespace $NAMESPACE \
        $CREATE_NS_FLAG \
        $VALUES_FILES \
        --wait \
        --timeout 15m
    
    echo -e "${GREEN}✅ Platform installed successfully${NC}"
}

# Wait for services to be ready
wait_for_services() {
    echo -e "${YELLOW}Waiting for services to be ready...${NC}"
    
    # Wait for core infrastructure
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=postgresql -n $NAMESPACE --timeout=300s
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=redis -n $NAMESPACE --timeout=300s
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=kafka -n $NAMESPACE --timeout=300s
    
    # Wait for ML services
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/component=ml-gateway -n $NAMESPACE --timeout=300s
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/component=triton-inference -n $NAMESPACE --timeout=300s
    
    echo -e "${GREEN}✅ All services are ready${NC}"
}

# Setup port forwarding
setup_port_forwarding() {
    echo -e "${YELLOW}Setting up port forwarding...${NC}"
    
    # Kill any existing port forwards
    if command -v pkill &> /dev/null; then
        pkill -f "kubectl port-forward" || true
    else
        taskkill //F //IM kubectl.exe 2>/dev/null || true
    fi
    
    # Forward ports in background
    kubectl port-forward -n $NAMESPACE svc/${RELEASE_NAME}-ml-dashboard 3000:3000 &
    kubectl port-forward -n $NAMESPACE svc/${RELEASE_NAME}-ml-gateway 8080:8080 &
    kubectl port-forward -n $NAMESPACE svc/${RELEASE_NAME}-grafana 3001:80 &
    kubectl port-forward -n $NAMESPACE svc/${RELEASE_NAME}-triton-inference 8000:8000 &
    
    sleep 5  # Give port forwards time to establish
    
    echo -e "${GREEN}✅ Port forwarding configured${NC}"
}

# Display access information
display_access_info() {
    echo ""
    echo -e "${GREEN}🎉 Coupang ML Platform is ready!${NC}"
    echo "=================================="
    echo ""
    echo "Access URLs:"
    echo "  📊 ML Dashboard:    http://localhost:3000"
    echo "  🌐 ML Gateway API:  http://localhost:8080"
    echo "  📈 Grafana:         http://localhost:3001 (admin/admin)"
    echo "  🤖 Triton Server:   http://localhost:8000"
    echo ""
    echo "Kubernetes Resources:"
    echo "  📦 Namespace:       $NAMESPACE"
    echo "  🚀 Release:         $RELEASE_NAME"
    echo ""
    echo "Useful Commands:"
    echo "  kubectl get pods -n $NAMESPACE"
    echo "  kubectl logs -f deployment/${RELEASE_NAME}-ml-gateway -n $NAMESPACE"
    echo "  helm status $RELEASE_NAME -n $NAMESPACE"
    echo ""
    echo -e "${YELLOW}Note: Keep this terminal open to maintain port forwarding${NC}"
}

# Cleanup function
cleanup() {
    echo -e "${YELLOW}Cleaning up port forwarding...${NC}"
    if command -v pkill &> /dev/null; then
        pkill -f "kubectl port-forward" || true
    else
        # Windows alternative - kill kubectl processes
        taskkill //F //IM kubectl.exe 2>/dev/null || true
    fi
}

# Set trap to cleanup on script exit
trap cleanup EXIT

# Main execution
main() {
    check_prerequisites
    add_helm_repos
    build_images
    install_platform
    wait_for_services
    setup_port_forwarding
    display_access_info
    
    # Keep script running for port forwarding
    echo "Press Ctrl+C to stop port forwarding and exit..."
    while true; do
        sleep 10
    done
}

# Handle command line arguments
case "${1:-install}" in
    "install")
        main
        ;;
    "nodeport")
        echo -e "${YELLOW}Installing with NodePort services for easy access...${NC}"
        export VALUES_OVERRIDE="--values $CHART_PATH/values-nodeport.yaml"
        check_prerequisites
        add_helm_repos
        build_images
        install_platform
        wait_for_services
        echo -e "${GREEN}🎉 Platform deployed with NodePort access!${NC}"
        echo ""
        echo "Direct access URLs (no port-forwarding needed):"
        echo "  📊 ML Dashboard:    http://localhost:30300"
        echo "  🌐 ML Gateway API:  http://localhost:30080"
        echo "  📈 Grafana:         http://localhost:30301"
        echo "  🤖 Triton Server:   http://localhost:30800"
        ;;
    "production")
        echo -e "${YELLOW}Installing with production-like configuration...${NC}"
        export VALUES_OVERRIDE="--values $CHART_PATH/values-production.yaml"
        check_prerequisites
        add_helm_repos
        build_images
        install_platform
        wait_for_services
        setup_port_forwarding
        display_access_info
        ;;
    "uninstall")
        echo -e "${YELLOW}Uninstalling Coupang ML Platform...${NC}"
        helm uninstall $RELEASE_NAME -n $NAMESPACE
        kubectl delete namespace $NAMESPACE
        echo -e "${GREEN}✅ Platform uninstalled${NC}"
        ;;
    "status")
        echo -e "${YELLOW}Platform Status:${NC}"
        helm status $RELEASE_NAME -n $NAMESPACE
        kubectl get pods -n $NAMESPACE
        kubectl get svc -n $NAMESPACE
        ;;
    "upgrade")
        echo -e "${YELLOW}Upgrading platform...${NC}"
        helm upgrade $RELEASE_NAME $CHART_PATH --namespace $NAMESPACE --reuse-values
        ;;
    *)
        echo "Usage: $0 [install|nodeport|production|uninstall|status|upgrade]"
        echo ""
        echo "Options:"
        echo "  install     - Default installation with ClusterIP + port-forwarding (production-like)"
        echo "  nodeport    - Install with NodePort services for convenient access"
        echo "  production  - Install with production-grade configuration"
        echo "  uninstall   - Remove the platform"
        echo "  status      - Check deployment status"
        echo "  upgrade     - Upgrade existing deployment"
        exit 1
        ;;
esac