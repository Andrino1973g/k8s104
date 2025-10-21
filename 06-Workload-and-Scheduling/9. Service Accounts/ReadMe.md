# Service Accounts
- Using kubectl calls the API server by making an HTTP call to the exposed endpoints. Applications running inside a pod may also have to communicate with the API server.
- Pods use a Service Account to authenticate with the API server through an authentication token.
- if a service account is not explicitly assigned to a Pod, it uses the default Service Account, which has the same permissions as an unauthenticated user.
```agsl
kubectl get serviceaccounts
or
kubectl get sa
```

**Step-01: Creating a service account**

You can create a service account and bind the relevant permissions to it.
```yaml
kubectl create serviceaccount custom
```
To assign the service account to a pod, you can edit the YAML manifest and add the `serviceAccountName` attribute.
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: sa-pod
spec:
  serviceAccountName: custom
  containers:
  - name: sa-container
    image: nginx:1.18.0
```

Note that you can only set the `serviceAccountName` field when creating a pod or in the template. You cannot update the field of a Pod that already exists.
