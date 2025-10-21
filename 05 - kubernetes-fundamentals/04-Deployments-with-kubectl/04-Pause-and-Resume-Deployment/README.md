# Pause & Resume Deployments

- If we want to make multiple changes to our Deployment, we can pause the deployment make all changes and resume it.  

**Step-01: Check current State of Deployment & Application**
 ```
# Check the Rollout History of a Deployment
kubectl rollout history deployment/my-first-deployment  

# Get list of ReplicaSets
kubectl get rs

# Access the Application 
http://<worker-node-ip>:<Node-Port>
```

**Step-02: Pause Deployment and make Changes**
```
# Pause the Deployment
kubectl rollout pause deployment/<Deployment-Name>
kubectl rollout pause deployment/my-first-deployment

# Update Deployment - Application Version from V3 to V4
kubectl set image deployment/my-first-deployment kubenginx=wemadevops/kubenginx:4.0.0 --record=true

# Check the Rollout History of a Deployment - no new rollout should start
kubectl rollout history deployment/my-first-deployment  

# Get list of ReplicaSets - no new replicaSets created
kubectl get rs

# Set limits to our container
kubectl set resources deployment/my-first-deployment -c=kubenginx --limits=cpu=20m,memory=30Mi
```
**Step-03: Resume Deployment** 
```
# Resume the Deployment
kubectl rollout resume deployment/my-first-deployment

# Check the Rollout History of a Deployment - new versions created
kubectl rollout history deployment/my-first-deployment  

# Get list of ReplicaSets - new replicaSets created
kubectl get rs

```
**Step-04: Access Application**
```
# Access the Application 
http://<node1-public-ip>:<Node-Port>
```


**Step-05: Delete deployment**
```
# Delete Deployment
kubectl delete deployment my-first-deployment

# Delete Service
kubectl delete svc my-first-deployment-service

# Get all Objects from Kubernetes default namespace
kubectl get all
```