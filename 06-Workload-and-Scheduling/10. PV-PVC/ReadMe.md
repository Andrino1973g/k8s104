# State Persistence
**Volumes:**

Each container running in a pod provides a temporary filesystem. Applications running in the container can read from it and write to it. A containers temporary filesystem is isolated from any other container or Pod and is not persisted beyond a Pod restart.
- A volume is a Kubernetes capability that persists data beyond a Pod restart. It's essentially a directory that's shareable between multiple containers of aPod.
- Persistent Volumes is the resource that actually persists the data to an underlying physical storage.

**Step-01: Volume types**

Every Volume needs to define a type. The type determines the medium that backs the Volume and its runtime behaviour.

https://kubernetes.io/docs/concepts/storage/volumes/

- emptyDir
- hostPath
- configMap
- Secrets
- nfs
- persistentVolumeClaim

**Step-02: Creating and Accessing Volumes**
- Defining a Volume for a Pod requires two steps. First declare the Volume itself using the attribute `spec.volumes`. Here you provide the `name` and the `type`.
- second the volume is mounted to a path of the consuming container via `spec.containers.volumeMounts`. The mapping between the Volume and the volume mount occurs by the matching name.
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: business-app
spec:
  volumes:
    - name: logs-volume
      emptyDir: {}
  containers:
  - name: sa-container
    image: nginx:1.18.0
    volumeMounts: 
      - mountPath: /var/logs
        name: logs-volume
```
You can create the pod and see the volume type emptyDir initializes the mount path as an empty directory.

```yaml
kubectl create -f pod.yaml
kubectl exec business-app -it -- /bin/sh
cd /var/logs
pwd
touch app-logs.txt
ls
```

**Step-03: Understanding Persistent volumes**
- Data stored on Volumes outlive a container restart.
- Data persistence ensures the lifecycles of the data is decoupled from the lifecycles of the cluster resources.
- The persistentVolume or pv is the storage device in a kubernetes cluster.This is decoupled completely from the Pod and therefore has its own lifecycle.
- the persistentVolumeClaim or pvc requests the resource of a PersistentVolume e.g the size and type. In the pod, we use the type persistentVolumeClaim to mount the abstracted PersistentVolume by using the persistent VolumeClaim.

**Step-04: Static vs Dynamic provisioning**
- A PersistentVolume can be created statically or dynamically.
- For static approach, you need to create storage device first and reference it by explicitly creating an object of kind PersistentVolume.
- The dynamic approach doesn't require you to create a persistentVolume object. It will be automatically created from the PersistentVolumeClaim by setting a
storage class name using the attribute `spec.storageClassName`.
```yaml
kubectl get storageclass
```
**Step-05: Creating PersistentVolumes**

A pv can only be created using the manifest approach. Every pv needs to define the storage capacity using the `spec.capacity` and an access mode set via `spec.accessModes`.

- **ReadWriteOnce** - Read/Write access by a single node.
- **ReadOnlyMany** - Read-only access by many nodes
- **ReadWriteMany** - Read/Write access by many nodes.

```yaml
#pv.yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: db-pv
spec:
  capacity: 
     storage: 1Gi
  accessModes: 
    - ReadWriteOnce
  hostPath: 
    path: /data/db
```
You can create the pv using;
```yaml
kubectl create -f pv.yaml
```

**Step-06: Creating a PersistentVolumeClaim**

The purpose of the PersistentVolumeClaim is to bind the PersistentVolume to the Pod.

```yaml
#pvc.yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: db-pvc
spec:
  accessModes: 
    - ReadWriteOnce
  resources:
    requests: 
      storage: 512m
```

```yaml
kubectl describe pvc db-pvc
```

**Step-07: Mounting PersistentVolumeClaims in a Pod**

- To mount a pvc in a pod, we will use `spec.volumes.persistentVolumeClaim` and providing the name of the PVC.
```yaml
#pod-pv.yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-consuming-pvc
spec:
  volumes: 
    - name: app-storage
      persistentVolumeClaim:
        claimName: db-pvc
  containers:
  - image: alpine
    name: app
    command: ["/bin/sh"]
    args: ["-c", "while true; do sleep 60; done;"]
    volumeMounts: 
      - mountPath: "/mnt/data"
        name: app-storage
```

```yaml
kubectl exec app-consuming-pvc -it -- /bin/sh
cd /mnt/data
ls -l
touch test.db
ls -l
```