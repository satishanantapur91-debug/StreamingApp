#!/bin/bash
# Deploy Application to EKS
# This script deploys all Kubernetes manifests to the EKS cluster

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
AWS_REGION=${AWS_REGION:-us-east-1}
EKS_CLUSTER_NAME=${EKS_CLUSTER_NAME:-streaming-app-cluster}
NAMESPACE=${NAMESPACE:-streaming-app}
KUBE_DIR=${KUBE_DIR:-.}

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Deploying to EKS${NC}"
echo -e "${GREEN}========================================${NC}"
echo "Cluster: $EKS_CLUSTER_NAME"
echo "Region: $AWS_REGION"
echo "Namespace: $NAMESPACE"

# Verify kubeconfig
echo -e "\n${YELLOW}Verifying cluster connection...${NC}"
kubectl cluster-info
echo -e "${GREEN}✓ Connected to cluster${NC}"

# Create namespace
echo -e "\n${YELLOW}Creating namespace...${NC}"
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -
echo -e "${GREEN}✓ Namespace ready${NC}"

# Apply configurations
echo -e "\n${YELLOW}Applying configurations...${NC}"
kubectl apply -f $KUBE_DIR/namespace.yaml
kubectl apply -f $KUBE_DIR/storage-class.yaml
echo -e "${GREEN}✓ Storage classes created${NC}"

# Apply secrets (WARNING: Edit secrets.yaml first!)
echo -e "\n${YELLOW}Applying secrets...${NC}"
echo -e "${RED}WARNING: Make sure you've updated secrets.yaml with your actual values!${NC}"
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  kubectl apply -f $KUBE_DIR/secrets.yaml -n $NAMESPACE
  echo -e "${GREEN}✓ Secrets applied${NC}"
else
  echo -e "${RED}Aborted${NC}"
  exit 1
fi

# Apply ConfigMap
echo -e "\n${YELLOW}Applying ConfigMap...${NC}"
kubectl apply -f $KUBE_DIR/configmap.yaml -n $NAMESPACE
echo -e "${GREEN}✓ ConfigMap applied${NC}"

# Deploy MongoDB
echo -e "\n${YELLOW}Deploying MongoDB...${NC}"
echo -e "${YELLOW}Choose MongoDB deployment option:${NC}"
echo "1) Self-hosted MongoDB (StatefulSet) - Requires manual management"
echo "2) MongoDB Atlas (Managed) - Skip MongoDB deployment"
read -p "Select option (1 or 2): " mongo_option

if [ "$mongo_option" = "1" ]; then
  kubectl apply -f $KUBE_DIR/mongodb-statefulset.yaml -n $NAMESPACE
  echo -e "${YELLOW}Waiting for MongoDB to be ready...${NC}"
  kubectl wait --for=condition=ready pod -l app=mongodb -n $NAMESPACE --timeout=300s || true
  echo -e "${GREEN}✓ MongoDB StatefulSet deployed${NC}"

  # Run initialization job
  echo -e "\n${YELLOW}Running MongoDB initialization job...${NC}"
  kubectl apply -f $KUBE_DIR/mongodb-init-job.yaml -n $NAMESPACE
  kubectl wait --for=condition=complete job/mongodb-init -n $NAMESPACE --timeout=60s || true
  echo -e "${GREEN}✓ MongoDB initialized${NC}"
elif [ "$mongo_option" = "2" ]; then
  echo -e "${YELLOW}Skipping MongoDB deployment. Make sure MONGO_URI in secrets points to MongoDB Atlas.${NC}"
else
  echo -e "${RED}Invalid option${NC}"
  exit 1
fi

# Deploy backend services
echo -e "\n${YELLOW}Deploying backend services...${NC}"
kubectl apply -f $KUBE_DIR/auth-deployment.yaml -n $NAMESPACE
kubectl apply -f $KUBE_DIR/streaming-deployment.yaml -n $NAMESPACE
kubectl apply -f $KUBE_DIR/admin-deployment.yaml -n $NAMESPACE
kubectl apply -f $KUBE_DIR/chat-deployment.yaml -n $NAMESPACE
echo -e "${GREEN}✓ Backend services deployed${NC}"

# Deploy frontend
echo -e "\n${YELLOW}Deploying frontend...${NC}"
kubectl apply -f $KUBE_DIR/frontend-deployment.yaml -n $NAMESPACE
echo -e "${GREEN}✓ Frontend deployed${NC}"

# Deploy ingress
echo -e "\n${YELLOW}Deploying ingress...${NC}"
kubectl apply -f $KUBE_DIR/ingress.yaml -n $NAMESPACE
echo -e "${GREEN}✓ Ingress deployed${NC}"

# Wait for deployments
echo -e "\n${YELLOW}Waiting for deployments to be ready...${NC}"
kubectl wait --for=condition=available --timeout=300s \
  deployment/auth-deployment \
  deployment/streaming-deployment \
  deployment/admin-deployment \
  deployment/chat-deployment \
  deployment/frontend-deployment \
  -n $NAMESPACE || echo -e "${YELLOW}Some deployments may still be starting...${NC}"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  Deployment Complete!${NC}"
echo -e "${GREEN}========================================${NC}"

# Show status
echo -e "\n${YELLOW}Cluster Status:${NC}"
kubectl get all -n $NAMESPACE
echo -e "\n${YELLOW}Services:${NC}"
kubectl get svc -n $NAMESPACE
echo -e "\n${YELLOW}Ingress:${NC}"
kubectl get ingress -n $NAMESPACE

echo -e "\n${YELLOW}Useful commands:${NC}"
echo "View logs:       kubectl logs -f deployment/auth-deployment -n $NAMESPACE"
echo "Describe pod:    kubectl describe pod <pod-name> -n $NAMESPACE"
echo "Port forward:    kubectl port-forward svc/frontend-service 8080:80 -n $NAMESPACE"
echo "Check events:    kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp'"

