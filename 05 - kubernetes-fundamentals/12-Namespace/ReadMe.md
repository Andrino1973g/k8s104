# Kubernetes - Namespaces

**Step-01: What is a namespace?**
- Kubernetes Namespace is a mechanism that enables you to organize resources. 
- It is like a virtual cluster inside the cluster. 
- A namespace isolates the resources from the resources of other namespaces. For example, You need to have different names for deployments/services in a namespace but you can have the same name for deployment in two different namespaces.

**Step-02: Initial Namespaces**

- **kube-system**: System processes like Master and kubectl processes are deployed in this namespace; thus, it is advised not to create or modify the namespace.
- **kube-public**: This namespace contains publicly accessible data like a configMap containing cluster information.
- **kube-node-lease**: This namespace is the heartbeat of nodes. Each node has its associated lease object. It determines the availability of a node.
- **default**: This is the namespace that you use to create your resources by default.

**Step-03: Working with Namespaces**
```yaml
# List all namespaces defined
kubectl get namespaces
        or
kubectl get ns

#Describe namespace
kubectl describe ns my-namespace

# View number of resources present in the namespace
kubectl get pods --namespace=my-namespace
          or
kubectl get pods -n my-namespace

#Label the namespace
kubectl label namespaces my-namespace <key>=<value>
kubectl label namespaces monitoring app=jenkins

# View all labels on a namespace
kubectl get ns my-namespace --show-labels

# View all labels of all resources in all namespaces ( -A for all namespaces)
kubectl get all -A --show-labels

```

**Step-04: Create a namespace**
- You can create a namespace either imperatively or declaratively.

**Imperative**
```yaml
# Create namespace
kubectl create namespace my-namespace

#Get namespaces
kubectl get namespaces
```
**Declaratively**
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: monitoring
  labels:
    team: devops
```

**Step-05: Creating components in a Namespace**
- To create a component in a namespace, you can either give the --namespace flag or specify the namespace in the configuration file.

**Method 1: Using -namespace flag**
```yaml
kubectl apply -f config.yaml --namespace=my-namespace

kubectl get pods -n my-namespace
```

**Method 2: Using config file**
```yaml
#pod.yaml
apiVersion: v1
kind: Pod
metadata:
  namespace: monitoring
  name: myapp-pod
  labels:
    app: myapp         
spec:
  containers:
    - name: myapp
      image: wemadevops/kubenginx:1.0.0
      ports:
        - containerPort: 80
```
- Use the manifest to create the pod in the monitoring namespace
```yaml
kubectl apply -f pod.yaml
```