# EKS Deployment - Troubleshooting Guide

## Pod Not Running

### Pod Status: ImagePullBackOff
```bash
# Issue: Cannot pull Docker image from ECR

# Check pod events
kubectl describe pod <pod-name> -n streaming-app

# Solutions:
1. Verify ECR image exists
   aws ecr describe-images --repository-name authservice

2. Check image tag is correct in deployment manifest

3. Verify ECR login (may have expired)
   aws ecr get-login-password --region us-east-1 | \
   docker login --username AWS --password-stdin YOUR_REGISTRY

4. Create image pull secret if using private registry
   kubectl create secret docker-registry ecr-secret \
     --docker-server=YOUR_REGISTRY \
     --docker-username=AWS \
     --docker-password=$(aws ecr get-login-password --region us-east-1) \
     -n streaming-app

5. Reference secret in deployment
   spec:
     imagePullSecrets:
     - name: ecr-secret
```

### Pod Status: CrashLoopBackOff
```bash
# Issue: Pod starts and crashes repeatedly

# Check logs
kubectl logs <pod-name> -n streaming-app
kubectl logs <pod-name> -n streaming-app --previous

# Common causes:
1. Missing environment variables
   - Check configmap and secrets
   - kubectl get configmap -n streaming-app
   - kubectl get secrets -n streaming-app

2. Database connection failing
   - Check MONGO_URI is correct
   - Verify MongoDB is running
   - Test connection: kubectl exec -it <pod> -- curl mongodb:27017

3. Port conflict
   - Check if port is already in use
   - Change PORT in deployment if needed

4. Application code error
   - Review application logs
   - Check startup script in Dockerfile

5. Health check failing too early
   - Increase initialDelaySeconds in livenessProbe
   - Check health check endpoint exists
```

### Pod Status: Pending
```bash
# Issue: Pod is waiting to be scheduled

# Check pod events
kubectl describe pod <pod-name> -n streaming-app

# Common causes:
1. Insufficient resources
   - Check node capacity
   - kubectl top nodes
   - kubectl describe node <node-name>
   - Solution: Add more nodes or reduce resource requests

2. Persistent volume not available
   - Check PVC status
   - kubectl get pvc -n streaming-app
   - Ensure storage class exists
   - kubectl get storageclass

3. Node selector not matching
   - Check nodeSelector in deployment
   - List available nodes with labels
   - kubectl get nodes --show-labels

4. Node affinity/anti-affinity preventing scheduling
   - Check pod affinity rules
   - kubectl describe pod <pod-name>
```

## Database Connection Issues

### MongoDB Connection Refused
```bash
# Check if MongoDB is running
kubectl get pods -l app=mongodb -n streaming-app

# Check MongoDB logs
kubectl logs mongodb-0 -n streaming-app

# Test connection from pod
kubectl exec -it <app-pod> -n streaming-app -- \
  mongosh "mongodb://mongoroot:password@mongodb:27017/streamingapp?authSource=admin"

# Check MongoDB service exists
kubectl get svc mongodb -n streaming-app

# Verify MongoDB StatefulSet is ready
kubectl describe statefulset mongodb -n streaming-app

# Check persistent volume
kubectl get pvc mongodb-pvc -n streaming-app

# Solutions:
1. Restart MongoDB
   kubectl delete pod mongodb-0 -n streaming-app

2. Check storage is available
   kubectl get pv

3. Verify credentials in secret
   kubectl get secret streaming-app-secrets -n streaming-app -o yaml

4. Check MongoDB logs for errors
   kubectl logs mongodb-0 -n streaming-app --tail=100
```

### Authentication Failed
```bash
# Issue: MongoDB authentication error

# Verify MongoDB credentials in secret
kubectl get secret streaming-app-secrets -n streaming-app -o jsonpath='{.data.MONGO_URI}' | base64 -d

# Check if password contains special characters
# If yes, URL encode them

# Test with mongosh
kubectl run -it --rm debug --image=mongo:latest --restart=Never -- \
  mongosh "mongodb://mongoroot:password@mongodb:27017/admin"
```

## Service & Networking Issues

### Service Not Accessible
```bash
# Check service exists
kubectl get svc <service-name> -n streaming-app

# Check endpoints
kubectl get endpoints <service-name> -n streaming-app

# Test connectivity
kubectl run -it --rm debug --image=alpine --restart=Never -- \
  wget -O- http://<service-name>:3001/health

# Check if pods are running
kubectl get pods -n streaming-app

# Check DNS resolution
kubectl run -it --rm debug --image=alpine --restart=Never -- \
  nslookup <service-name>.streaming-app.svc.cluster.local
```

### Ingress Not Working
```bash
# Check ingress exists
kubectl get ingress -n streaming-app

# Check ingress status
kubectl describe ingress streaming-app-ingress -n streaming-app

# Check ALB is created
aws elbv2 describe-load-balancers

# Check ingress controller logs
kubectl logs -f -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller

# Common issues:
1. AWS Load Balancer Controller not installed
   helm repo add eks https://aws.github.io/eks-charts
   helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
     -n kube-system --set clusterName=streaming-app-cluster

2. Missing annotations in ingress
   - Add: kubernetes.io/ingress.class: alb
   - Add health check annotations

3. Domain not pointing to ALB
   - Get ALB DNS: aws elbv2 describe-load-balancers
   - Update Route53 or DNS provider

4. Security group blocking traffic
   - Check security group inbound rules
   - Allow port 80 and 443 from 0.0.0.0/0
```

## Resource & Scaling Issues

### Node Running Out of Memory
```bash
# Check memory usage
kubectl top nodes
kubectl top pods -n streaming-app

# List memory-consuming pods
kubectl top pods -n streaming-app --sort-by=memory

# Solutions:
1. Increase node size
   - Edit node group in EKS console
   - Or use cluster autoscaling

2. Reduce pod memory limits
   - Edit deployment
   - Reduce memory request/limit
   - Restart deployment

3. Enable HPA to scale pods
   kubectl autoscale deployment auth-deployment \
     --min=1 --max=5 --cpu-percent=80 \
     -n streaming-app
```

### Node Running Out of Disk Space
```bash
# Check disk usage
kubectl describe node <node-name>

# Check pod logs and temporary files
kubectl exec -it <pod-name> -n streaming-app -- du -sh /tmp

# Solutions:
1. Increase volume size
   - Modify EBS volume in EC2 console

2. Enable cluster autoscaling
   - Add new nodes automatically

3. Clean up old data
   - Delete old MongoDB backups
   - Clear temporary files
```

### Horizontal Pod Autoscaler Not Scaling
```bash
# Check HPA status
kubectl get hpa -n streaming-app
kubectl describe hpa <hpa-name> -n streaming-app

# Check metrics server is running
kubectl get deployment metrics-server -n kube-system

# Common issues:
1. Metrics not available
   - Install metrics server
   - kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

2. CPU/memory metrics missing
   - Ensure resource requests are set in deployment
   - Wait 2-3 minutes for metrics to populate

3. HPA created before metrics available
   - Delete and recreate HPA

# View HPA metrics
kubectl get hpa <hpa-name> -n streaming-app --watch
```

## Deployment & Update Issues

### Deployment Not Updating
```bash
# Check deployment history
kubectl rollout history deployment/auth-deployment -n streaming-app

# Check current status
kubectl rollout status deployment/auth-deployment -n streaming-app

# Force new rollout
kubectl rollout restart deployment/auth-deployment -n streaming-app

# Or update image directly
kubectl set image deployment/auth-deployment \
  auth-service=YOUR_REGISTRY/authservice:new-tag \
  -n streaming-app

# Common issues:
1. Image pull policy not set to Always
   - Add imagePullPolicy: Always to deployment

2. Image tag not updated
   - Use versioned tags (not just 'latest')
   - Or delete old pods to trigger new pull

3. Deployment selector not matching pods
   - Check labels match selector
   - kubectl get pods --show-labels
```

### Rollout Stuck
```bash
# Check deployment status
kubectl describe deployment <deployment-name> -n streaming-app

# Check pod status
kubectl get pods -n streaming-app

# Manual rollback
kubectl rollout undo deployment/auth-deployment -n streaming-app

# Check what revision to rollback to
kubectl rollout history deployment/auth-deployment -n streaming-app

# Rollback to specific revision
kubectl rollout undo deployment/auth-deployment --to-revision=2 -n streaming-app
```

## Log & Debugging Issues

### Cannot Access Pod Logs
```bash
# Check pod exists
kubectl get pod <pod-name> -n streaming-app

# Check pod status
kubectl describe pod <pod-name> -n streaming-app

# Get previous logs (if pod crashed)
kubectl logs <pod-name> -n streaming-app --previous

# If container hasn't started yet
kubectl logs <pod-name> -n streaming-app -c init-container

# Get all logs for deployment
kubectl logs -l app=auth-service -n streaming-app --all-containers=true
```

### MongoDB Not Initializing
```bash
# Check init job status
kubectl get job -n streaming-app

# View init job logs
kubectl logs job/mongodb-init -n streaming-app

# Describe job
kubectl describe job mongodb-init -n streaming-app

# Rerun initialization
kubectl delete job mongodb-init -n streaming-app
kubectl apply -f k8s/mongodb-init-job.yaml -n streaming-app

# Check MongoDB has data
kubectl exec -it mongodb-0 -n streaming-app -- \
  mongosh -u mongoroot -p <password> \
  --eval "show databases; use streamingapp; show collections"
```

## Security Issues

### Permission Denied Errors
```bash
# Check RBAC roles
kubectl get roles -n streaming-app
kubectl get rolebindings -n streaming-app

# Describe role
kubectl describe role <role-name> -n streaming-app

# Check service account
kubectl get serviceaccount <sa-name> -n streaming-app

# Check if pod can access secrets
kubectl exec -it <pod> -n streaming-app -- \
  cat /var/run/secrets/kubernetes.io/serviceaccount/token
```

### Pod Security Policy Violations
```bash
# Check pod security violations
kubectl logs -f <pod-name> -n streaming-app

# Disable security context temporarily for debugging
kubectl patch deployment <deployment> -n streaming-app \
  -p '{"spec":{"template":{"spec":{"securityContext":null}}}}'

# Check pod security standards enforced
kubectl label namespace streaming-app \
  pod-security.kubernetes.io/enforce=baseline
```

## Performance Issues

### High Latency
```bash
# Check network policies
kubectl get networkpolicies -n streaming-app

# Check pod-to-pod connectivity
kubectl exec -it <pod1> -n streaming-app -- \
  wget -O- http://<pod2-service>:3001

# Check node performance
kubectl top nodes
kubectl top pods -n streaming-app

# Check DNS resolution time
kubectl run -it --rm debug --image=alpine --restart=Never -- \
  time nslookup auth-service.streaming-app.svc.cluster.local
```

### Slow Database Queries
```bash
# Enable MongoDB profiling
kubectl exec -it mongodb-0 -n streaming-app -- \
  mongosh -u mongoroot -p <password> \
  --eval "db.setProfilingLevel(1)"

# View slow queries
kubectl exec -it mongodb-0 -n streaming-app -- \
  mongosh -u mongoroot -p <password> \
  --eval "db.system.profile.find().pretty()"

# Rebuild indexes if needed
kubectl exec -it mongodb-0 -n streaming-app -- \
  mongosh -u mongoroot -p <password> \
  --eval "db.users.reIndex()"
```

## Getting Help

### Useful Information to Collect

```bash
# Cluster info
kubectl cluster-info
kubectl version

# Node information
kubectl get nodes -o wide
kubectl describe nodes

# Deployment status
kubectl describe deployment <name> -n streaming-app
kubectl get events -n streaming-app --sort-by='.lastTimestamp'

# Pod details
kubectl describe pod <name> -n streaming-app
kubectl logs <pod> -n streaming-app

# Resources
kubectl api-resources
kubectl get all -n streaming-app -o wide
```

### Resources for Help

- **Kubernetes docs**: https://kubernetes.io/docs/
- **AWS EKS docs**: https://docs.aws.amazon.com/eks/
- **Kubectl cheatsheet**: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- **Stack Overflow**: Tag with `kubernetes` and `amazon-eks`
- **Kubernetes Slack**: https://kubernetes.slack.com/

