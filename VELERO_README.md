# Velero Usage in the Project

Velero is an open-source tool that enables backup and restore operations for Kubernetes clusters. It provides the ability to take backups of your cluster's resources, such as deployments, services, and persistent volumes, and restore them when needed.

Copy the following commands and configurations for common Velero operations:

```shell
# Create a Backup
velero backup create [backup_name] --include-namespaces="[namespaces_to_include_comma_separated]" --ttl 350h

# Example:
velero backup create int-cluster-19072023 --include-namespaces="default,ingress,twistlock,velero,yscq-integration,yscq-qa" --ttl 350h

# Restore using a Backup
velero restore create [restore_name] --from-backup [name_of_available_backup]

# Example:
velero restore create qa-test-bkp-19072023 --from-backup velero-daily-qa-20230719050004

# List Available Backups
velero backup get

# Check Details and Resources within a Backup
velero backup describe [backup_name] --details

# Example:
velero backup describe velero-daily-qa-20230719050004 --details

# List Restores
velero restore get
```

# WARNING

Velero by default is not restoring the secret for the default service account. To solve this issue, re-create the secret and associate it with the service account.

Sample YAML to restore a secret for the SA in the `yscq-qa` namespace:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: secret-default
  namespace: yscq-qa
  annotations:
    kubernetes.io/service-account.name: default
type: kubernetes.io/service-account-token
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: rb-default-admin-on-yscq-qa
  namespace: yscq-qa
subjects:
  - kind: ServiceAccount
    name: default
    namespace: yscq-qa
roleRef:
  kind: ClusterRole
  name: cluster-admin
  apiGroup: rbac.authorization.k8s.io
```

# Apply the YAML file and edit the ServiceAccount

`kubectl -n yscq-qa apply -f [secret_yaml_file_name]`
`kubectl -n yscq-qa edit serviceaccount default`

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  creationTimestamp: "2023-07-17T08:38:35Z"
  name: default
  namespace: yscq-qa
  resourceVersion: "142226547"
  uid: 24158062-31c4-42cc-a008-fa7f231ab54e
secrets:
  - name: secret-default
```

# Retrieve the secret details

`kubectl get secret secret-default -n yscq-qa -o json`

Finally, update the connection in Azure DevOps accordingly. Please remember to later correct the service connection in Azure DevOps.
