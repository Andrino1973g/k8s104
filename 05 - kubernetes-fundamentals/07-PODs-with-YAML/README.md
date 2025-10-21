# PODs with YAML
**Step-01: Kubernetes YAML Top level Objects**

**definition.yml**
```yml
apiVersion:
kind:
metadata:
  
spec:
```

**Step-02: Create Simple Pod Definition using YAML**
https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#pod-v1-core
- You can create a simple pod definition using YAML.
- To use the Kubernetes API to determine the fields, use 
```
 kubectl explain pods
```
- **pod.yml**
```yml
apiVersion: v1 
kind: Pod  
metadata: 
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
**Step-03: Create a pod using the YAML manifest**
```
# Create Pod
kubectl create -f pod.yml
[or]
kubectl apply -f pod.yml

# List Pods
kubectl get pods
```

**Step-03: Create a NodePort Service**

https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#service-v1-core
- Create a nodePort service using a YAML definition
- To use the Kubernetes API to determine the fields, use
```
 kubectl explain service 
      or 
 kubectl explain svc.spec
```

**nodeport-service.yml**
```yml
apiVersion: v1
kind: Service
metadata:
  name: nodeport-service  # Name of the Service
spec:
  type: NodePort
  selector:
  # LoadBalance traffic across Pods matching this label selector
    app: myapp
  # Accept traffic sent to port 80    
  ports: 
    - name: http
      port: 80    # Service Port
      targetPort: 80 # Container Port
      nodePort: 31231 # NodePort
```
**Step-04: Create NodePort Service for Pod**
```
# Create Service
kubectl apply -f nodeport-service.yml

# List Service
kubectl get svc

# Get Public IP
kubectl get nodes -o wide

# Access Application
http://<WorkerNode-Public-IP>:<NodePort>
http://<WorkerNode-Public-IP>:31231
```


