# Deployments with YAML

**Step-01: Copy templates from ReplicaSet**

https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#deployment-v1-apps
- Copy templates from ReplicaSet and change the `kind: Deployment` 
- Update Container Image version to `3.0.0`
- Update NodePort service `nodePort: 31233`
- Change all names to Deployment
- Change all labels and selectors to `myapp3`

```
# Create Deployment
kubectl apply -f deployment.yml
kubectl get deploy
kubectl get rs
kubectl get po
```
**Step-02: Create NodePort service**
```
# Create NodePort Service
kubectl apply -f deployment-nodeport-service.yml

# List Service
kubectl get svc

# Get Public IP
kubectl get nodes -o wide

# Access Application
http://<Worker-Node-Public-IP>:31233
```
