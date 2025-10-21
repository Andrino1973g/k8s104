# Kubernetes - Taints and Tolerations

Step-01: You can taint a node using the below command.
```
kubectl taint nodes <kubeadm-worker-01> key=value:NoSchedule

kubectl describe node kubeadm-worker-01

kubectl run nginx --image=nginx
```

- To un-taint a node, run the same command with a - at the end.
```
kubectl taint nodes <kubeadm-worker-01> key=value:NoSchedule -
```

- The default value for operator is Equal
- A toleration **"matches"** a taint if the keys are the same and the effects are the same, and:

   - the operator is **Exists** (in which case no value should be specified), or
   - the operator is **Equal** and the values are equal.

**Note:**
There are two special cases:

- An empty key with operator Exists matches all keys, values and effects which means this will tolerate everything.
- An empty effect matches all effects with key key1.

The above example used effect of NoSchedule. Alternatively, you can use effect of **PreferNoSchedule**. This is a "preference" or "soft" version of NoSchedule -- the system will try to avoid placing a pod that does not tolerate the taint on the node, but it is not required. The third kind of effect is **NoExecute**,.
```
tolerations:
- key: "key1"
  operator: "Equal"
  value: "value1"
  effect: "NoSchedule"

tolerations:
- key: "key1"
  operator: "Exists"
  effect: "NoSchedule"
```
```
  apiVersion: v1
  kind: Pod
  metadata:
    name: nginx
    labels:
      env: test
  spec:
    containers:
    - name: nginx
      image: nginx
      imagePullPolicy: IfNotPresent
    tolerations:
    - key: "example-key"
      operator: "Exists"
      effect: "NoSchedule"
```