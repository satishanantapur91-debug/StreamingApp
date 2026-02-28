#!/bin/bash

echo "- $ECR_REGISTRY/frontend:latest"
echo "- $ECR_REGISTRY/chatservice:latest"
echo "- $ECR_REGISTRY/adminservice:latest"
echo "- $ECR_REGISTRY/streamingservice:latest"
echo "- $ECR_REGISTRY/authservice:latest"
echo -e "\n${YELLOW}Images pushed to ECR:${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Build and Push Complete!${NC}"
echo -e "\n${GREEN}========================================${NC}"

echo -e "${GREEN}✓ frontend pushed${NC}"
docker push $ECR_REGISTRY/frontend:latest
  -t $ECR_REGISTRY/frontend:latest $APP_ROOT/frontend
  --build-arg REACT_APP_CHAT_SOCKET_URL=wss://api.your-domain.com/chat \
  --build-arg REACT_APP_CHAT_API_URL=https://api.your-domain.com/chat \
  --build-arg REACT_APP_ADMIN_API_URL=https://api.your-domain.com/admin \
  --build-arg REACT_APP_STREAMING_API_URL=https://api.your-domain.com/streaming \
  --build-arg REACT_APP_AUTH_API_URL=https://api.your-domain.com/auth \
docker build \
echo -e "\n${YELLOW}Building frontend...${NC}"
# Build and push Frontend

echo -e "${GREEN}✓ chatservice pushed${NC}"
docker push $ECR_REGISTRY/chatservice:latest
docker build -t $ECR_REGISTRY/chatservice:latest $APP_ROOT/backend/chatService
echo -e "\n${YELLOW}Building chatservice...${NC}"
# Build and push Chat Service

echo -e "${GREEN}✓ adminservice pushed${NC}"
docker push $ECR_REGISTRY/adminservice:latest
docker build -t $ECR_REGISTRY/adminservice:latest $APP_ROOT/backend/adminService
echo -e "\n${YELLOW}Building adminservice...${NC}"
# Build and push Admin Service

echo -e "${GREEN}✓ streamingservice pushed${NC}"
docker push $ECR_REGISTRY/streamingservice:latest
docker build -t $ECR_REGISTRY/streamingservice:latest $APP_ROOT/backend/streamingService
echo -e "\n${YELLOW}Building streamingservice...${NC}"
# Build and push Streaming Service

echo -e "${GREEN}✓ authservice pushed${NC}"
docker push $ECR_REGISTRY/authservice:latest
docker build -t $ECR_REGISTRY/authservice:latest $APP_ROOT/backend/authService
echo -e "\n${YELLOW}Building authservice...${NC}"
# Build and push Auth Service

echo -e "${GREEN}✓ Logged in to ECR${NC}"
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_REGISTRY
echo -e "\n${YELLOW}Logging in to ECR...${NC}"
# Login to ECR

echo "AWS Region: $AWS_REGION"
echo "ECR Registry: $ECR_REGISTRY"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Building and Pushing Docker Images${NC}"
echo -e "${GREEN}========================================${NC}"

APP_ROOT=${APP_ROOT:-..}
ECR_REGISTRY=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
AWS_ACCOUNT_ID=${AWS_ACCOUNT_ID:-$(aws sts get-caller-identity --query Account --output text)}
AWS_REGION=${AWS_REGION:-us-east-1}
# Configuration

NC='\033[0m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
# Color codes

set -e

# This script builds all Docker images and pushes them to AWS ECR
# Build and Push Docker Images to ECR
