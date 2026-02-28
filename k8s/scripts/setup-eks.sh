#!/bin/bash
# EKS Cluster Setup Script
# This script sets up AWS EKS cluster and prerequisites

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
AWS_REGION=${AWS_REGION:-us-east-1}
EKS_CLUSTER_NAME=${EKS_CLUSTER_NAME:-streaming-app-cluster}
NODE_TYPE=${NODE_TYPE:-t3.medium}
NODES_MIN=${NODES_MIN:-1}
NODES=${NODES:-2}
NODES_MAX=${NODES_MAX:-4}

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  EKS Cluster Setup${NC}"
echo -e "${GREEN}========================================${NC}"

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"
command -v aws >/dev/null 2>&1 || { echo -e "${RED}AWS CLI is required but not installed.${NC}"; exit 1; }
command -v eksctl >/dev/null 2>&1 || { echo -e "${RED}eksctl is required but not installed.${NC}"; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}kubectl is required but not installed.${NC}"; exit 1; }
echo -e "${GREEN}✓ All prerequisites found${NC}"

# Create EKS Cluster
echo -e "\n${YELLOW}Creating EKS cluster: $EKS_CLUSTER_NAME${NC}"
eksctl create cluster \
  --name $EKS_CLUSTER_NAME \
  --region $AWS_REGION \
  --nodegroup-name standard-nodes \
  --node-type $NODE_TYPE \
  --nodes $NODES \
  --nodes-min $NODES_MIN \
  --nodes-max $NODES_MAX \
  --managed \
  --enable-ssm \
  --with-oidc \
  --alb-ingress-access

echo -e "${GREEN}✓ EKS cluster created${NC}"

# Update kubeconfig
echo -e "\n${YELLOW}Updating kubeconfig...${NC}"
aws eks update-kubeconfig --name $EKS_CLUSTER_NAME --region $AWS_REGION
echo -e "${GREEN}✓ kubeconfig updated${NC}"

# Install AWS Load Balancer Controller
echo -e "\n${YELLOW}Installing AWS Load Balancer Controller...${NC}"
helm repo add eks https://aws.github.io/eks-charts
helm repo update

helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$EKS_CLUSTER_NAME \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller

echo -e "${GREEN}✓ AWS Load Balancer Controller installed${NC}"

# Verify cluster
echo -e "\n${YELLOW}Verifying cluster...${NC}"
kubectl get nodes
kubectl get svc -n kube-system

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  EKS Cluster Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n${YELLOW}Next steps:${NC}"
echo "1. Update your ECR registry URLs in deployment manifests"
echo "2. Configure secrets with your actual values"
echo "3. Build and push Docker images to ECR"
echo "4. Run: ./deploy.sh"

