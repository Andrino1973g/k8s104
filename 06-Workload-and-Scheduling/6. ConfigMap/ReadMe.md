# ConfigMap

https://kubernetes.io/docs/concepts/configuration/configmap/
- This is a K8s primitive that is completely decoupled from the lifecycle of the pod, which enables you to change configuration data values without necessarily having gto redeploy the pod. ConfigMaps and Secrets store key-value pairs, which can be injected into a container as
  **environmental variables** or can be mounted as **volumes**.
- ConfigMaps and Secrets are almost identical in purpose and structure, although Secrets are better suited for storing sensitive data like passwords, API keys etc. because they store their values encoded in Base64.
- A Secret is distributed only to the nodes running Pods that actually require access to it. Also, Secrets are stored in memory and are never written to a physical storage.

**Step-01: Creating a ConfigMap**
You can create a ConfigMap imperatively with a single command
```yaml
kubectl create configmap
```
You also have to provide mandatory command-line flags that point to the source of the data. The four options are

- **Literal** - key -value pairs as plain text
- **file** - that contains key-value pairs and expects them to be environmental variables
- **file** - with arbitrary contents
- **directory** - with one or many files

```yaml
#Literal values
kubectl create configmap db-config --from-literal=db=staging

# Single file with environment variables
kubectl create config db-config --from-env-file=config.env

#Single file
kubectl create configmap db-config --from-file=config.txt

#Directory containing files
kubectl create configmap db-config --from-file=app-config
```

Alternatively, you can create a configmap declaratively.
```yaml
# From literal
apiVersion: v1
kind: ConfigMap
metadata:
  name: backend-config
data:
  database_url: https://wemadevops.com
  user: fred
```
**Step-02: Consuming a ConfigMap as Environment variables**
- Once a cm has been created, it can be consumed by one or more pods in the same namespace.
```yaml
apiVersion: v1
kind: Pod
metadata:
   name: configured-pod
spec:
   containers:
     - image: nginx
       name: app
       envFrom:
         - configMapRef:
             name: backend-config
```

Note that the envFrom does not automatically format the key to conform to the typical conventions used by environmental variables. The attribute simply uses the key as is.
- Inspect the pods env by running
```yaml
kubectl exec configured-pod -- env
```

- You can redefine the keys used to inject an environment variable into a pod with the `valueFrom` attribute. This will turn the `database_url` into `DATABASE_URL`
```yaml
apiVersion: v1
kind: Pod
metadata:
   name: configured-pod
spec:
   containers:
     - image: nginx
       name: app
       env:
       - name: DATABASE_URL
         valueFrom:
            configMapKeyRef:
               name: backend-config
               key: database_url
       - name: USERNAME
         valueFrom:
           configMapKeyRef:
             name: backend-config
             key: user
```
**Step-03: Mounting a ConfigMap as Volume**
- A Config Map can be mounted as Volume. The application would then read those key-value pairs from the filesystem with an expected mount path. Kubernetes represents every key in the configMap as a file. The value becomes the content of the file.
```yaml
apiVersion: v1
kind: Pod
metadata:
   name: configured-pod
spec:
   containers:
     - image: nginx
       name: app
       volumeMounts:
       - name: config-volume
         mountPath: /etc/config
   volumes:
   - name: config-volume
     configMap:
       name: backend-config   
```
