# Kubernetes - Update Deployments

- We can update deployments using two options
  - Set Image
  - Edit Deployment

**A) Step-01: Updating Application version V1 to V2 using "Set Image" Option**
- Please Check the container name in `spec.container.name` yaml output and make a note of it and 
replace in `kubectl set image` command <Container-Name>
```
# Get Container Name from current deployment
kubectl get deployment my-first-deployment -o yaml

# Update Deployment 
kubectl set image deployment/<Deployment-Name> <Container-Name>=<Container-Image> --record=true
kubectl set image deployment/my-first-deployment kubenginx=wemadevops/kubenginx:2.0.0 --record=true
```
**Step-02: Verify Rollout Status (Deployment Status)**
- By default, rollout happens in a rolling update model, so no downtime.
```
# Verify Rollout Status 
kubectl rollout status deployment/my-first-deployment

# Verify Deployment
kubectl get deploy
```
**Step-03: Describe Deployment**
  - Verify the Events and understand that Kubernetes by default do  "Rolling Update"  for new application releases.
```
# Descibe Deployment
kubectl describe deployment my-first-deployment
```
**Step-04: Verify ReplicaSet**
- New ReplicaSet will be created for new version
```
# Verify ReplicaSet
kubectl get rs
```

**Step-05: Verify Pods**
- Pod template hash label of new replicaset should be present for PODs letting us 
know these pods belong to new ReplicaSet.
```
# List Pods
kubectl get po
```

**Step-06: Verify Rollout History of a Deployment**
- We have the rollout history, so we can switch back to older revisions using 
revision history available to us.  

```
# Check the Rollout History of a Deployment
kubectl rollout history deployment/<Deployment-Name>
kubectl rollout history deployment/my-first-deployment  
```

**Step-07: Access the Application using Public IP**
- We should see `Application Version:V2` whenever we access the application in browser
```
# Get NodePort
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide

# Application URL
http://<worker-node-public-ip>:<Node-Port>
```


**B) Step-01: Update the Application from V2 to V3 using "Edit Deployment" Option**

```
# Edit Deployment
kubectl edit deployment/<Deployment-Name> --record=true
kubectl edit deployment/my-first-deployment --record=true
```

```yml
# Change From 2.0.0
    spec:
      containers:
      - image: wemadevops/kubenginx:2.0.0

# Change To 3.0.0
    spec:
      containers:
      - image: wemadevops/kubenginx:3.0.0
```

**Step-02: Verify Rollout Status**
- Rollout happens in a rolling update model, so no downtime.
```
# Verify Rollout Status 
kubectl rollout status deployment/my-first-deployment
```
**Step-03: Verify ReplicaSets**
- We should see 3 ReplicaSets now, as we have updated our application to 3rd version 3.0.0
```
# Verify ReplicaSet and Pods
kubectl get rs
kubectl get po
```
**Step-04: Verify Rollout History**
```
# Check the Rollout History of a Deployment
kubectl rollout history deployment/<Deployment-Name>
kubectl rollout history deployment/my-first-deployment   
```

**Step-05: Access the Application using Public IP**
- We should see `Application Version:V3` whenever we access the application in browser
```
# Get NodePort
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide

# Application URL
http://<worker-node-public-ip>:<Node-Port>
```
