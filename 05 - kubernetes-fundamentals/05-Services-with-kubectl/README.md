# Kubernetes - Services

## A. Introduction to Kubernetes Services

**Step-01: What are Services in Kubernetes?**
- A Kubernetes service is a logical abstraction for a deployed group of pods in a cluster (which all perform the same function).
- Since pods are ephemeral, a service enables a group of pods, which provide specific functions (web services, image processing, etc.) 
to be assigned a **name and unique IP address** **(clusterIP)**. As long as the service is running that IP address, it will not change. 
Services also define policies for their access

**Step-02: Components of kubernetes services**
- Kubernetes services connect a set of pods to an abstracted service name and IP address. Services provide discovery and routing between pods. 
- For example, services connect an application front-end to its backend, each of which running in separate deployments in a cluster. 
- Services use **labels** and **selectors** to match pods with other applications. The core attributes of a Kubernetes service are:

    - A label selector that locates pods
    - The clusterIP IP address and assigned port number
    - Port definitions
    - Optional mapping of incoming ports to a targetPort
  
Services can be defined without pod selectors. For example, to point a service to another service in a different namespace or cluster.

**Step-03: Types of Kubernetes Services**

**1. ClusterIp**
- ClusterIP is the default type of service, which is used to expose a service on an IP address internal to the cluster. 
- Access is only permitted from within the cluster.

**2. NodePort**
- NodePorts are open ports on every cluster node. Kubernetes will route traffic that comes into a NodePort to the service, even if the service is not running on that node.
- NodePort is intended as a foundation for other higher-level methods of ingress such as load balancers and are useful in development.
- NodePort exposes the service on each Node's IP at a static port. A clusterIP service, to which the NodePort routes is automatically created. You can reach the service from outside the cluster. <nodeIP>:<NodePort>30000 - 32767 = challenge is we need to access it via IP/DNS:Port

**3. LoadBalancer**
- For clusters running on public cloud providers like AWS or Azure, creating a load LoadBalancer service provides an equivalent to a clusterIP service, 
extending it to an external load balancer that is specific to the cloud provider. 
- Kubernetes will automatically create the load balancer, provide firewall rules if needed, and populate the service with the external IP address assigned by the cloud provider.
- NodePort and clusterIP service to which the external load balancer routes are automatically created.

**4.ExternalName**
- ExternalName services are similar to other Kubernetes services; however, instead of being accessed via a clusterIP address, 
it returns a CNAME record with a value that is defined in the externalName: parameter when creating the service.
- Note that ExternalName doesn't have Imperative commands hence we need to write YAML definition for the same. 

**5.Headless service**
- Services that do not need load balancing and only expose a single IP can create a ‘headless’ service by specifying “none” as the clusterIP.
- Headless services can be defined with selectors, in which case endpoint records are created in the API that modify the DNS to return addresses that point to pods that are exposing the service. Headless services without selectors don’t create endpoint records. The DNS system configures either the CNAME record or a record for endpoints with the same name as the service.

## B. How to create Kubernetes Services

**Step-01: ClusterIP Service - Backend Application Setup**
- Create a deployment for Backend Application (Spring Boot REST Application)
- Create a ClusterIP service for load balancing backend application. 
```
# Create Deployment for Backend Rest App
kubectl create deployment my-backend-rest-app --image=wemadevops/kube-helloworld:1.0.0 
kubectl get deploy

# Create ClusterIp Service for Backend Rest App
kubectl expose deployment my-backend-rest-app --port=8080 --target-port=8080 --name=my-backend-service
kubectl get svc

Note that We don't need to specify "--type=ClusterIp" because the default setting is to create ClusterIp Service. 
```
- **Note:** If backend application port (Container Port: 8080) and Service Port (8080) are same we don't need to use **--target-port=8080**. We have used it in our case. 

**Step-02: NodePort Service - Frontend Application Setup**
- Create a deployment for Frontend Application (Nginx acting as Reverse Proxy)
- Create a NodePort service for load balancing frontend application. 
- **Important Note:** In Nginx reverse proxy, ensure backend service name `my-backend-service` is updated when you are building the frontend container. 
- **Nginx Conf File**
```conf
server {
    listen       80;
    server_name  localhost;
    location / {
        proxy_pass http://my-backend-service:8080;
    }
    error_page   500 502 503 504  /50x.html;
    location = /50x.html {
        root   /usr/share/nginx/html;
    }
}
```

```
# Create Deployment for Frontend Nginx Proxy
kubectl create deployment my-frontend-nginx-app --image=wemadevops/kube-frontend-nginx:1.0.0 
kubectl get deploy

# Create ClusterIp Service for Frontend Nginx Proxy
kubectl expose deployment my-frontend-nginx-app  --type=NodePort --port=80 --target-port=80 --name=my-frontend-service
kubectl get svc

# Capture IP and Port to Access Application
kubectl get svc
kubectl get nodes -o wide
http://<node1-public-ip>:<Node-Port>/hello

# Scale backend with 10 replicas
kubectl scale --replicas=10 deployment/my-backend-rest-app

# Test again to view the backend service Load Balancing
http://<node1-public-ip>:<Node-Port>/hello
```


