# Kubernetes - ReplicaSets

**Step-01: What are ReplicaSets?**

A ReplicaSet's purpose is to maintain a stable set of replica Pods running at any given time. As such, 
it is often used to guarantee the availability of a specified number of identical Pods.

**How do ReplicaSets work?**

- A ReplicaSet is defined with fields, including a **selector** that specifies how to identify Pods it can acquire, 
a **number of replicas** indicating how many Pods it should be maintaining, and a **pod template** specifying the data of 
new Pods it should create to meet the number of replicas criteria. 
- A ReplicaSet then fulfills its purpose by creating and deleting 
Pods as needed to reach the desired number. When a ReplicaSet needs to create new Pods, it uses its Pod template.
- A ReplicaSet identifies new Pods to acquire by using its selector.


**Step-02: How to Create a ReplicaSet**

- You can create ReplicaSet declaratively by using a YAML manifest file.

**replicaset.yml**
```yml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: helloworld-rs
  labels:
    app: helloworld
spec:
  replicas: 3
  selector:
    matchLabels:
      app: helloworld
  template:
    metadata:
      labels:
        app: helloworld
    spec:
      containers:
      - name: my-helloworld-app
        image: wemadevops/kube-helloworld:1.0.0
```
- Use the command below to create the replicaSet.
```
kubectl create -f replicaset.yml
```
**Step-03: List ReplicaSets**
```
kubectl get replicaset
kubectl get rs
```

**Step-04: Describe ReplicaSet**

```
kubectl describe rs/<replicaset-name>

kubectl describe rs/helloworld-rs
[or]
kubectl describe rs helloworld-rs
```

**Step-05: List of Pods**

```
#Get list of Pods
kubectl get pods
kubectl describe pod <pod-name>

# Get list of Pods with Pod IP and Node in which it is running
kubectl get pods -o wide
```

**Step-06: Verify the Owner of the Pod**

- You can verify the owner reference for the pod under **"name"** tag under **"ownerReferences"**. We will find the replicaset name to which this pod belongs to. 
```
kubectl get pods <pod-name> -o yaml
kubectl get pods helloworld-rs-c8rrj -o yaml 
```

**Step-07: Expose ReplicaSet as a Service**
- Expose ReplicaSet with a service (NodePort Service) to access the application externally (from internet)
```
# Expose ReplicaSet as a Service
kubectl expose rs <ReplicaSet-Name>  --type=NodePort --port=80 --target-port=8080 --name=<Service-Name-To-Be-Created>
kubectl expose rs helloworld-rs  --type=NodePort --port=80 --target-port=8080 --name=my-helloworld-rs-service

# Get Service Info
kubectl get service
kubectl get svc

# Get Public IP of Worker Nodes
kubectl get nodes -o wide
```
- **Access the Application using Public IP**
```
http://<node1-public-ip>:<Node-Port>/hello
```

**Step-08: Test Replicaset Reliability or High Availability** 
- Test how the high availability or reliability concept is achieved automatically in Kubernetes
- Whenever a POD is accidentally terminated due to some application issue, ReplicaSet should auto-create that Pod to maintain desired number of Replicas configured to achieve High Availability.
```
# To get Pod Name
kubectl get pods

# Delete the Pod
kubectl delete pod <Pod-Name>

# Verify the new pod got created automatically
kubectl get pods   (Verify Age and name of new pod)
``` 

**Step-09: Test ReplicaSet Scalability feature** 
- Test how scalability is going to seamless & quick
- Update the **replicas** field in **replicaset.yml** from 3 to 6.
```
# Before change
spec:
  replicas: 3

# After change
spec:
  replicas: 6
```
- Update the ReplicaSet
```
# Apply latest changes to ReplicaSet
kubectl replace -f replicaset.yml

# Verify if new pods got created
kubectl get pods -o wide
```

- You can also use the imperative method to scale or edit the rs
```yaml
# Using scale method
kubectl scale rs my-replica-set --replicas=5

# Using edit method
kubectl edit rs my-replica-set
```

**Step-10: Delete ReplicaSet & Service**

**Delete ReplicaSet**
```
# Delete ReplicaSet
kubectl delete rs <ReplicaSet-Name>

# Sample Commands
kubectl delete rs/helloworld-rs
[or]
kubectl delete rs helloworld-rs

# Verify if ReplicaSet got deleted
kubectl get rs
```

**Delete Service created for ReplicaSet**
```
# Delete Service
kubectl delete svc <service-name>

# Sample Commands
kubectl delete svc helloworld-rs-service
[or]
kubectl delete svc/helloworld-rs-service

# Verify if Service got deleted
kubectl get svc
```



