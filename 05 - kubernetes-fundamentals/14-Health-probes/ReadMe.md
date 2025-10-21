# Kubernetes - Probes
**StartUp -> Liveness -> Readiness**

Probes supply Kubernetes with an in-depth grasp of your application’s health, granting the context necessary for informed decision-making and appropriate actions. With probes, Kubernetes gains insights not merely at the pod or container level but also regarding the specific state of individual applications housed within those containers.

Probes enhance Kubernetes’ self-repair features and are categorized into three types: liveness probes, readiness probes, and startup probes. The following is a list of configuration options applicable to each probe:

```
Configuration Option	                Description                                                                                                       Default value

initialDelaySeconds	      Specifies the number of seconds to wait before a probe is initiated.	                                                               0
periodSeconds	            Defines the frequency (seconds) of performing probes	                                                                               10
timeoutSeconds	          Defines the maximum time (seconds) a probe should take to complete       	                                                           1
successThreshold	        Minimum consecutive successes for the probe to be considered successful after having failed                                      	   1
failureThreshold	        Defines the number of probe failures before Kubernetes gives up; in the case of liveness probes, this means restarting the pod       3
```

Each probe performs one of the following actions at the container level in the pod specification:

- **httpGet**: This action executes an HTTP request for a health check. The response code should be within the 200 to 399range.
- **tcpSocket**: This action opens a TCP socket for a health check. The pod is healthy if a connection can be established.
- **exec:** This action executes a command inside the container for a health check. The pod is healthy if the command returns with exit code 0, otherwise unhealthy.

**Step-01: How to configure a liveness Probe**

The Liveness Probe is a mechanism employed by Kubernetes to determine if an application within a container is still running. If the liveness probe fails, Kubernetes will automatically restart the container. This feature is particularly beneficial for applications such as web servers, microservices, messaging, and database systems, where a simple restart can rectify many issues that may otherwise cause the application to crash.

To implement the Liveness Probe, we define a liveness command, a TCP socket, or an HTTP request that Kubernetes can use to check the health of the application.

```yaml
livenessProbe:
  exec:
    command:
    - cat
    - /tmp/health
  initialDelaySeconds: 5
  periodSeconds: 5
```
The liveness probe in the above example operates as follows:

- Executes the `cat /tmp/health` command inside the container.
- Uses the `initialDelaySeconds` field to specify the duration to wait before conducting the first check.
- Defines the frequency of the health checks of the application with the `periodSeconds` field.

An example manifest of a pod using a liveness probe is;
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: node-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: node-app
  template:
    metadata:
      labels:
        app: node-app
    spec:
      containers:
      - name: nodejs-app
        image: wemadevops/memory-leak
        ports:
        - containerPort: 3000
        livenessProbe:
          httpGet:
            path: /health-check
            port: 3000
          initialDelaySeconds: 15
          periodSeconds: 5
```

The liveness probe associated with each pod sends `HTTP GET` requests to the `“health-check” `endpoint on port 3000 of the container, starting 15 seconds after the pod launches and repeating every 5 seconds thereafter.

Should the Node.js application become unresponsive (and hence, the liveness probe fails), Kubernetes will take a corrective action by automatically restarting the container which will temporarily handle the memory leak until a permanent fix is implemented in the application’s code.

We need to expose the “node-app” deployment via a Kubernetes service object to facilitate HTTP GET requests to the pods.
```yaml
# service.yaml
apiVersion: v1
kind: Service
metadata:
  name: nodejs-service
spec:
  selector:
    app: node-app
  type: NodePort
  ports:
    - port: 3000
      targetPort: 3000
      nodePort: 30000
```

We can use a load testing tool to direct a large volume of HTTPS GET requests to the /health-check route.
https://www.joedog.org/siege-home/

```yaml
# siege.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: siege
spec:
  replicas: 1
  selector:
    matchLabels:
      app: siege
  template:
    metadata:
      labels:
        app: siege
    spec:
      containers:
      - name: siege
        image: dockersec/siege
        command: ["siege", "-c", "40", "-t", "1M", "http://10.245.221.142:3000/"]
```

The command specified in the command field tells Siege to run a load test with **40 concurrent users (-c 40)** for **1 minute (-t 1M)** against the specified URL (http://10.245.221.142:3000/) 
which is in this case the NodePort service exposing our Node.js deployment.

In situations where a pod running in Kubernetes crashes frequently after restarting, Kubernetes smartly transitions the pod into a `CrashLoopBackOff` state. 
This intelligent mechanism allows Kubernetes to impose a delay before attempting to restart the pod again, preventing a rapid, inefficient cycle of restarts and crashes.

**Step-02: How to configure the Readiness Probe**

- The readiness probe is a functionality provided by Kubernetes to determine if a pod is ready to accept requests or, in other words, ready to serve traffic. 
- When a pod is not ready, it is temporarily removed from the service load balancers to prevent it from receiving traffic.
- This feature is particularly useful for applications that have a significant initialization time or for applications that dynamically manage their readiness based on internal factors.
```yaml
# cache.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: node-cache-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: node-cache-app
  template:
    metadata:
      labels:
        app: node-cache-app
    spec:
      containers:
      - name: nodejs-app
        image: mercybassey/cache  
        ports:
        - containerPort: 3000
        readinessProbe:
          httpGet:
            path: /ready  
            port: 3000
          initialDelaySeconds: 10
          periodSeconds: 5
```
- The readiness probe is configured to make an HTTP GET request to the /ready endpoint of the application every 5 seconds `(periodSeconds: 5)`, but it will wait for 10 seconds `(initialDelaySeconds: 10)` before performing the first probe.
- Kubernetes will only start sending traffic to this pod once the readiness probe gets a successful response from the /ready endpoint.
- If the readiness probe fails, Kubernetes will stop sending traffic to that pod until it becomes ready again.

**Step-03: How to configure a Startup Probe**

This probe checks if an application within a container has successfully started. If the startup probe fails, Kubernetes assumes that your application is still starting and waits for a while. 
If the startup probe passes, then any configured liveness and readiness probes will come into effect.

```yaml
# startup.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: node-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: node-app
  template:
    metadata:
      labels:
        app: node-app
    spec:
      containers:
      - name: nodejs-app
        image: wemadevops/startup
        ports:
        - containerPort: 3000
        startupProbe:
          httpGet:
            path: /
            port: 3000
          failureThreshold: 30
          periodSeconds: 1
        livenessProbe:
          httpGet:
            path: /health
            port: 3000
          initialDelaySeconds: 45
          periodSeconds: 5
```

For each pod, a startup probe is defined that sends an HTTP GET request to the path / on port 3000 of the pod. This probe is sent every 1 second (periodSeconds: 1) until a success response is returned. If the probe does not get a success response within 30 attempts (failureThreshold: 30), 
Kubernetes will consider the startup probe as failed and will kill the container and start it again.

After the application has started and the startup probe has passed, the liveness probe kicks in. 
The liveness probe also sends an HTTP GET request, but it sends it to the “/health” endpoint on port 3000. 
However, this probe does not start until 45 seconds after the container has started (initialDelaySeconds: 45) and then continues to check the health of the application every 5seconds (periodSeconds: 5).

If the “/health” endpoint returns a non-success response, Kubernetes will consider the liveness probe as failed. By default, if the liveness probe fails 3 times in a row (which is the failureThreshold, defaulted to 3), 
Kubernetes will consider the pod to be unhealthy and will kill and restart it.
