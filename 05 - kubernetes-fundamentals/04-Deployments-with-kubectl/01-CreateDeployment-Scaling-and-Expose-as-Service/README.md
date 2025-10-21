# Kubernetes - Deployment

**Step-01: What are Deployments**

A Kubernetes Deployment tells Kubernetes how to create or modify instances of the pods that hold a containerized application. 
Deployments can help to efficiently **scale** the number of replica pods, enable the **rollout** of updated code in a controlled manner, 
or **roll back** to an earlier deployment version if necessary.

Since the Kubernetes deployment controller continuously monitors the health of pods and nodes, it can make changes in real-time—like replacing 
a failed pod or bypassing down nodes—to ensure the continuity of critical applications.

**Step-02: What are Deployment strategies?**
- Kubernetes offers several deployment strategies to handle a broad range of application development and deployment needs. 
- Once you define the desired state of the application, the deployment controller goes to work. It can make changes at a controlled rate to optimize the deployment. 

**Recreate:**
- The recreate strategy terminates pods that are currently running and ‘recreates’ them with the new version. 
- This approach is commonly used in a development environment where user activity isn’t an issue.
- Because the recreate deployment entirely refreshes the pods and the state of the application, you can expect downtime due 
to the shutdown of the old deployment and the initiation of new deployment instances.

**Rolling Update**
- The rolling update deployment provides an orderly, ramped migration from one version of an application to a newer version. 
- A new ReplicaSet with the new version is launched, and replicas of the old version are terminated systematically as replicas of the new version launch. Eventually, all pods from the old version are replaced by the new version. 
- The rolling update deployment is beneficial because it provides an organized transition between versions. However, it can take time to complete.  

**Blue/Green**
- The Blue/Green strategy offers a rapid transition from the old to new version once the new version is tested in production. 
- Here the new ‘green’ version is deployed along with the existing ‘blue’ version. Once there is enough confidence that the ‘green’ version is working as designed,
the version label is replaced in the selector field of the Kubernetes Service object that performs load balancing. 
- This action immediately switches traffic to the new version.
- The Kubernetes blue/green deployment option provides a rapid rollout that avoids versioning issues. However, this strategy doubles the resource utilization since both versions run until cutover.

**Canary**
- In a canary deployment, a small group of users is routed to the new version of an application, which runs on a smaller subset of pods. 
- The purpose of this approach is to test functionality in a production environment. Once satisfied that testing is error-free, replicas of the new version are scaled up, and the old version is replaced in an orderly manner.
- Canary deployments are beneficial when you want to test new functionality on a smaller group of users. Since you can easily roll back canary deployments, this strategy helps gauge how new code will impact the overall system operation without significant risk.


**Step-03: How to Create a Deployment**
- Create Deployment to rollout a ReplicaSet
- Verify Deployment, ReplicaSet & Pods
```
# Create Deployment
kubectl create deployment <Deplyment-Name> --image=<Container-Image>
kubectl create deployment my-first-deployment --image=wemadevops/kubenginx:1.0.0 

# Verify Deployment
kubectl get deployments
kubectl get deploy 

# Describe Deployment
kubectl describe deployment <deployment-name>
kubectl describe deployment my-first-deployment

# Verify ReplicaSet
kubectl get rs

# Verify Pod
kubectl get po
```
**Step-04: Scaling a Deployment**
- Scale the deployment to increase the number of replicas (pods)
```
# Scale Up the Deployment
kubectl scale --replicas=20 deployment/<Deployment-Name>
kubectl scale --replicas=20 deployment/my-first-deployment 

# Verify Deployment
kubectl get deploy

# Verify ReplicaSet
kubectl get rs

# Verify Pods
kubectl get po

# Scale Down the Deployment
kubectl scale --replicas=10 deployment/my-first-deployment 
kubectl get deploy
```

**Step-05: Expose Deployment as a Service**
- Expose **Deployment** with a service (NodePort Service) to access the application externally (from internet)
```
# Expose Deployment as a Service
kubectl expose deployment <Deployment-Name>  --type=NodePort --port=80 --target-port=80 --name=<Service-Name-To-Be-Created>
kubectl expose deployment my-first-deployment --type=NodePort --port=80 --target-port=80 --name=my-first-deployment-service

# Get Service Info
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide
Observation: Make a note of "EXTERNAL-IP" if your Kubernetes cluster is setup on AWS EKS.
```
- **Access the Application using Public IP**
```
http://<worker-node-public-ip>:<Node-Port>
```