# 05 - multi-env

One chart, three environments. No copies, no forks - just layered values
files.

## What this chart teaches

- `values.yaml` defines the **shape** plus safe defaults.
- `values-dev.yaml`, `values-staging.yaml`, `values-prod.yaml` override only
  the fields that differ.
- Helm merges `-f` files in order with later files winning. You can pass
  multiple files for shared overlays (e.g. `-f common.yaml -f prod.yaml`).
- A `checksum/config` annotation on the pod template forces a rollout when
  the ConfigMap content changes between environments.

## Files in this chart

| File                   | Role                                  |
|------------------------|---------------------------------------|
| `values.yaml`          | Defaults / shape.                     |
| `values-dev.yaml`      | dev overrides (1 replica, debug logs).|
| `values-staging.yaml`  | staging overrides (2 replicas).       |
| `values-prod.yaml`     | prod overrides (3 replicas, warn logs).|

## Install per environment

```bash
helm install web-dev     charts/05-multi-env -f charts/05-multi-env/values-dev.yaml
helm install web-staging charts/05-multi-env -f charts/05-multi-env/values-staging.yaml
helm install web-prod    charts/05-multi-env -f charts/05-multi-env/values-prod.yaml
```

Render-only diff between environments:

```bash
diff \
  <(helm template demo charts/05-multi-env -f charts/05-multi-env/values-dev.yaml) \
  <(helm template demo charts/05-multi-env -f charts/05-multi-env/values-prod.yaml)
```

## What sets this apart from just `--set`

`--set` is fine for one-off overrides during debugging. Values files are the
right tool when:

- the override applies across many keys (resources, ingress, config).
- the override must be reviewed and version-controlled.
- multiple humans need to keep environments in sync.

## Things to notice

1. Sensitive values do NOT live in these files. In real life,
   `values-prod.yaml` would not contain secrets - those come from
   `--set-file`, sealed-secrets, External Secrets, or a SOPS-encrypted file.
2. The `environment` value gets stamped onto every resource via the
   `app.kubernetes.io/environment` label. That makes
   `kubectl get all -l app.kubernetes.io/environment=prod` work.
3. The `checksum/config` annotation is a tiny but huge win: when the
   ConfigMap content changes during an upgrade, pods restart automatically.
   Without it, ConfigMap changes are invisible to running pods.
