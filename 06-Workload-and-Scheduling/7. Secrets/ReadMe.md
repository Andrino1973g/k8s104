# Secrets

- This is a K8s primitive that is completely decoupled from the lifecycle of the pod, which enables you to change configuration data values without necessarily having gto redeploy the pod. ConfigMaps and Secrets store key-value pairs, which can be injected into a container as
  **environmental variables** or can be mounted as **volumes**.
- ConfigMaps and Secrets are almost identical in purpose and structure, although Secrets are better suited for storing sensitive data like passwords, API keys etc. because they store their values encoded in Base64.
- A Secret is distributed only to the nodes running Pods that actually require access to it. Also, Secrets are stored in memory and are never written to a physical storage.


**Step-01: Creating a Secret**

https://kubernetes.io/docs/concepts/configuration/secret/#secret-types

You can create a `Secret` imperatively with a single command
```yaml
kubectl create secret
```
You will also provide a mandatory subcommand for the type of secret. The options you have are
- **generic**
- **docker-registry**
- **tls**

You also have to provide mandatory command-line flags that point to the source of the data. The four options are

- **Literal** - key -value pairs as plain text
- **file** - that contains key-value pairs and expects them to be environmental variables
- **file** - with arbitrary contents
- **directory** - with one or many files

All value you feed into the command will be stored internally BASE64 encoded.

```yaml
#From literal
kubectl create secret generic db-creds --from-literal=pwd=s3cre!

#File containing environment variables
kubectl create secret generic --from-env-file=secret.env

#SSH key file
kubectl create secret generic ssh-key --from-file=id_rsa=~/.ssh/id_rsa
```

You can create a Secret declaratively, but you will need to encode the values.
```yaml
echo -n 's3cre!' | base64
```
Then create the manifest

```yaml
# From literal
apiVersion: v1
kind: Secret
metadata:
  name: db-creds
type: Opaque
data:
  pwd: czNjcmUh
```

**Step-02: Consuming secrets as environmental variables**

This works the same as a configMap. The only difference is we use `envFrom.secretRef`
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
         - secretRef:
             name: db-creds
```
The container will make the environment variable available in a Base64-decoded value. You can confirm by running the command;
```yaml
kubectl exec configured-pod -- env
```

**Step-03: Mounting a Secret as Volume**

Assuming that you have created an SSH private key  with the secret name ssh-key with the key id_rsa, you can create a volume 
by pointing it to the name of the Secret with secret.secretName.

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
       - name: secret-volume
         mountPath: /var/app
         readOnly: true
   volumes:
   - name: secret-volume
     secret:
       secretName: ssh-key   
```

Secrets mounted as volumes will expose its value in Base64-decoded form.