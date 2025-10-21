# Security contexts

- By default, containers run with root privileges, which provide supreme access to all processes and the containers filesystem.
- As best practice, Dockerfiles should be written in such a way that the container will be run with a user ID other than 0 with the help of the USER instruction.
- Kubernetes can apply additional configuration to increase container security.
- A security context defines privilege and access control settings for a Pod or container. The list includes;
```yaml
- The user ID that should be used to run the pod and /or container
- The group ID that should be used for the filesystem access
- Granting a running process inside the container some privileges of the root user but not all of them.
```

Security settings defined on the Pod level apply to all containers running in the pod; however, container-level settings take precedence.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: non-root
spec:
  containers:
  - name: secured-container
    image: nginx
    securityContext:
      runAsNonRoot: true
```

Some images however, must be run as root as per above, and hence the container fails during the startup process. You can use the bitnami/nginx that runs with the user ID 1001.

To set the access control for files and directories such that whenever a file is created on the filesystem, the owner of the file should be the arbitrary group ID 3500, you can use;

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: fs-secured
spec:
  securityContext:
    fsGroup: 3500
  containers:
  - name: secured-container
    image: nginx:1.18.0
    volumeMounts: 
      - name: data-volume
        mountPath: /data/app
  volumes: 
    - name: data-volume
      emptyDir: {}
```
Open an interactive shell to the container, navigate to the mounted Volume and create a file.
```yaml
kubectl exec -it fs-secured -- /bin/sh
cd /data/app
touch logs.txt
ls -l
```