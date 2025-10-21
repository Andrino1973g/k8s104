# Kubernetes  - PODs

**Step-01: What is a POD ?**
  - Manages the lifecycle of a group of containers.
  - Pod is an atomic unit of scheduling, deployment, and runtime isolation for a group of containers.
  - All containers in a Pod are always scheduled to the same host, deployed together whether for scaling or host migration purposes, and can also share filesystem, networking, and process namespaces.
  - This joint lifecycle allows the containers in a Pod to interact with each other over the filesystem or through networking via localhost.
  - A pod represents a group of one or more application containers
  - Containers within a Pod share an IP address and port space and can find each other via the localhost
  - A pod always runs on a node, which is a worker machine that is managed by the master.
  - A node can have multiple pods
  - A pod therefore is a unit of deployment, placement and scaling.


**Step-02: Check node status**
- Get Worker Nodes Status
- Verify if kubernetes worker nodes are ready. 
```
# Get Worker Node Status
kubectl get nodes

# Get Worker Node Status with wide option
kubectl get nodes -o wide
```

**Step-03: Create a Pod**
- Create a Pod
```
# Template
kubectl run <desired-pod-name> --image <Container-Image> 

# Replace Pod Name, Container Image
kubectl run my-first-pod --image wemadevops/kubenginx:1.0.0 
```

**Step-04: List Pods**
- Get the list of pods
```
# List Pods
kubectl get pods

# Alias name for pods is po
kubectl get po
```

- List pods with wide option which also provide Node information on which Pod is running
```
kubectl get pods -o wide
```
**What happened in the background when above command is run?**
  1. Kubernetes created a pod
  2. Pulled the docker image from docker hub
  3. Created the container in the pod
  4. Started the container present in the pod

**Step-05: Describe Pod**
- Describe the POD, primarily required during troubleshooting. 
- Events shown will be of a great help during troubleshooting. 
```
# To get list of pod names
kubectl get pods

# Describe the Pod
kubectl describe pod <Pod-Name>
kubectl describe pod my-first-pod 
```

**Step-06: Explain Pod**
 - Built-in documentation for YAML k8s manifest files
```
kubectl explain pods
kubectl explain pods.metadata
```

**Step-07: Step-04: How to Expose Pod with a Service**
- Currently, we can access this application only inside worker nodes.
- To access it externally, we need to create a **NodePort Service**.
- Expose pod with a service (NodePort Service) to access the application externally (from internet)
- **Ports**
  - **port:** Port on which node port service listens in Kubernetes cluster internally
  - **targetPort:** We define container port here on which our application is running.
  - **NodePort:** Worker Node port on which we can access our application.
```
# Create  a Pod
kubectl run <desired-pod-name> --image <Container-Image> 
kubectl run my-first-pod --image wemadevops/kubenginx:1.0.0 

# Expose Pod as a Service
kubectl expose pod <Pod-Name>  --type=NodePort --port=80 --name=<Service-Name>
kubectl expose pod my-first-pod  --type=NodePort --port=80 --name=my-first-service

# Get Service Info
kubectl get service
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide
```
- **Access the Application using Public IP**
```
http://<node1-public-ip>:<Node-Port>
```

- **Important Note about: target-port**
  -  If target-port is not defined, by default and for convenience, the **targetPort** is set to the same value as the **port** field.

```
# Below command will fail when accessing the application, as service port (81) and container port (80) are different
kubectl expose pod my-first-pod  --type=NodePort --port=81 --name=my-first-service2     

# Expose Pod as a Service with Container Port (--taret-port)
kubectl expose pod my-first-pod  --type=NodePort --port=81 --target-port=80 --name=my-first-service3

# Get Service Info
kubectl get service
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide
```
- **Access the Application using Public IP**
```
http://<node1-public-ip>:<Node-Port>
```

**Step-08: Interact with a Pod**

 - **Verify pod logs**
```
# Get Pod Name
kubectl get po

# Dump Pod logs
kubectl logs <pod-name>
kubectl logs my-first-pod

# Stream pod logs with -f option and access application to see logs
kubectl logs <pod-name>
kubectl logs -f my-first-pod
```

**Step-09: Connect to Container in a POD**
- **Connect to a Container in POD and execute commands**
```
# Connect to Nginx Container in a POD
kubectl exec -it <pod-name> -- /bin/bash
kubectl exec -it my-first-pod -- /bin/bash

# Execute some commands in Nginx container
ls
cd /usr/share/nginx/html
cat index.html
exit
```

- **Running individual commands in a Container**
```
kubectl exec -it <pod-name> env

# Sample Commands
kubectl exec -it my-first-pod env
kubectl exec -it my-first-pod ls
kubectl exec -it my-first-pod cat /usr/share/nginx/html/index.html
```
**Step-10: Get YAML Output of Pod & Service**

```
# Get pod definition YAML output
kubectl get pod my-first-pod -o yaml
      or
kubectl get pod my-first-pod -o yaml > pod.yaml

# Get service definition YAML output
kubectl get service my-first-service -o yaml  
          or
kubectl get service my-first-service -o yaml > svc.yaml          
```

**Step-11: Delete resources**
```
# Get all Objects in default namespace
kubectl get all

# Delete Services
kubectl delete svc my-first-service
kubectl delete svc my-first-service2
kubectl delete svc my-first-service3

# Delete Pod
kubectl delete pod my-first-pod

# Get all Objects in default namespace
kubectl get all
```