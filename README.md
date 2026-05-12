# Helm Charts Cookbook

A curated set of small, self-contained Helm chart recipes that each illustrate
**one** core Helm concept. Built as the companion repo for the OneMoreTechie
YouTube tutorial series on Helm.

Every chart is installable as-is and is intentionally minimal so the pattern
being taught stays in the foreground.

## Prerequisites

| Tool       | Minimum version | Notes                                |
|------------|-----------------|--------------------------------------|
| Helm       | 3.14            | Uses `apiVersion: v2` chart format.  |
| Kubernetes | 1.30            | API versions targeted by templates.  |
| kubectl    | 1.30            | Required for `helm test` & install.  |
| helm-unittest (optional) | 0.5+ | For local unit tests under `tests/`. |

A working cluster (kind, minikube, k3d, or a real cluster) is required for the
install / test recipes. `helm template` and `helm lint` work without a cluster.

## Chart index

| # | Chart                                       | Concept taught                                            |
|---|---------------------------------------------|-----------------------------------------------------------|
| 1 | [charts/01-hello-helm](charts/01-hello-helm)         | The minimum viable chart: `Chart.yaml`, `values.yaml`, one template, `NOTES.txt`. |
| 2 | [charts/02-named-templates](charts/02-named-templates) | `_helpers.tpl` with `define` / `include`, common labels, fullname pattern. |
| 3 | [charts/03-flow-control](charts/03-flow-control)   | `if` / `else`, `with`, `range`, `default`, conditional resources. |
| 4 | [charts/04-hooks](charts/04-hooks)                 | `pre-install`, `post-install`, `post-upgrade` hooks with weights & delete policies. |
| 5 | [charts/05-multi-env](charts/05-multi-env)         | Single chart, multiple environment values files (dev / staging / prod). |
| 6 | [charts/06-dependencies](charts/06-dependencies)   | Subchart dependencies, `Chart.lock`, aliases, condition keys. |
| 7 | [charts/07-chart-tests](charts/07-chart-tests)     | `helm test` connection probes via `helm.sh/hook: test`. |

## Quick start

Clone the repo and pick a chart:

```bash
git clone https://github.com/onemoretechie/helm-charts-cookbook.git
cd helm-charts-cookbook

# Lint and render any chart locally (no cluster needed)
helm lint charts/01-hello-helm
helm template demo charts/01-hello-helm

# Install into a cluster
helm install demo charts/01-hello-helm

# Override a value
helm install demo charts/01-hello-helm --set replicaCount=3
```

Multi-environment chart (chart 5):

```bash
helm install web-dev     charts/05-multi-env -f charts/05-multi-env/values-dev.yaml
helm install web-staging charts/05-multi-env -f charts/05-multi-env/values-staging.yaml
helm install web-prod    charts/05-multi-env -f charts/05-multi-env/values-prod.yaml
```

Chart with a built-in test pod (chart 7):

```bash
helm install probe charts/07-chart-tests
helm test probe
```

## Lint everything at once

```bash
./scripts/lint-all.sh
```

The script walks `charts/` and runs `helm lint` plus `helm template` on each
chart, failing fast on the first error.

## Conventions used across every chart

- `apiVersion: v2`, `type: application`.
- Default image is `nginx:1.27-alpine` so charts are safe to install anywhere.
- Every Deployment carries resource requests / limits and a hardened
  `securityContext` (`runAsNonRoot`, `readOnlyRootFilesystem`,
  `allowPrivilegeEscalation: false`, drops `ALL` Linux capabilities).
- Common labels are emitted by the chart-local `"<chart>.labels"` template and
  always include `app.kubernetes.io/part-of: onemoretechie-cookbook` so
  resources from this cookbook are easy to find with `kubectl get ... -l`.
- LF line endings everywhere (enforced via `.gitattributes`).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for local dev setup, lint / template /
unittest commands, and the PR checklist.

## License

[MIT](LICENSE). Copyright (c) 2026 OneMoreTechie.
