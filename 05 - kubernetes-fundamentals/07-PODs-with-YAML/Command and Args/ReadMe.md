# Command and Arguments for a container

- When you create a Pod, you can define a command and arguments for the containers that run in the Pod. 
- To define a command, include the **command** field in the configuration file. 
- To define arguments for the command, include the **args** field in the configuration file. The command and arguments that you define cannot be changed after the Pod is created.

- The command and arguments that you define in the configuration file override the default command and arguments provided by the container image.
- If you define args, but do not define a command, the default command is used with your new arguments.
- Note that the command field corresponds to entrypoint

**pod.yaml**
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: command-demo
  labels:
    purpose: demonstrate-command
spec:
  containers:
  - name: command-demo-container
    image: debian
    command: ["printenv"]
    args: ["HOSTNAME", "KUBERNETES_PORT"]
  restartPolicy: OnFailure

```

- Create a pod based on the yaml file
```yaml
kubectl apply -f pod.yaml
```
- List pods
```yaml
kubectl get pods
```

- Check the output of the command that ran
```yaml
kubectl logs command-demo
```
- In some cases you need your command to run in a shell. For example, your command might consist of several commands piped together, or it might be a shell script. 
- To run your command in a shell, wrap it like this:
```yaml
command: ["/bin/sh"]
args: ["-c", "while true; do echo hello; sleep 10;done"]
```