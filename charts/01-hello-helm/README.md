# 01 - hello-helm

The minimum viable Helm chart. Renders a single ConfigMap so you can see how
the four required pieces of a chart fit together with no other moving parts.

## What this chart teaches

| Piece            | Role                                                    |
|------------------|---------------------------------------------------------|
| `Chart.yaml`     | Chart metadata: name, version, appVersion, maintainers. |
| `values.yaml`    | Default configuration values exposed to templates.      |
| `templates/`     | Go-templated Kubernetes manifests.                      |
| `NOTES.txt`      | Post-install message printed by `helm install`.         |

That's it. No Deployment, no Service. Once you internalise these four pieces,
every chart in the rest of the cookbook will feel familiar.

## Try it

```bash
# Render locally, no cluster required.
helm template demo charts/01-hello-helm

# Override a value at the CLI.
helm template demo charts/01-hello-helm --set greeting="Hi from the CLI"

# Install into a cluster.
helm install demo charts/01-hello-helm
kubectl get configmap demo-hello -o yaml

# Clean up.
helm uninstall demo
```

## Things to notice

1. `.Release.Name` is provided by Helm, not by you. It is whatever you typed
   after `helm install` (or `helm template`).
2. `.Chart.Name`, `.Chart.Version`, `.Chart.AppVersion` come straight out of
   `Chart.yaml`.
3. `.Values.greeting` is the value declared in `values.yaml`, overridable with
   `--set` or `-f`.
4. The label block is duplicated by hand here on purpose. Chart 2 shows how
   to stop repeating it.
