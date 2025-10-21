# Resource Quota

- Namespaces do not enforce any quotas for computing resources like CPU, memory, or disk space, nor do they limit the number of Kubernetes objects that can be created.
- As a result, k8s objects can consume unlimited resources until the maximum available capacity is reached.

**Creating a ResourceQuota**

The ResourceQuota establishes the usable, maximum amount of resources per namespace.The scheduler takes care of enforcing the rules set.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: my-quota
  namespace: quota
spec:
  hard: 
     pods: 2
     requests.cpu: "1"
     requests.memory: 1024m
     limits.cpu: "4"
     limits.memory: 4096m
```
You can create the resource quota in a specified namespace and create pods in the namespace.
- After pod creation, you can describe the resouceQuota object.
```yaml
kubectl describe resourcequota -n quota
```