# 02 - named-templates

Shows how to stop copy-pasting labels and resource names across every
template. Uses `_helpers.tpl` with `{{- define ... -}}` and consumed via
`{{ include "<chart>.name" . }}`.

## What this chart teaches

- `_helpers.tpl` - the conventional location for chart-scoped named templates.
- `define` / `include` - the way to declare and consume them.
- Why selector labels must be a **subset** of the full labels block and must
  never change between releases (Deployment selectors are immutable).
- The standard "fullname" pattern that produces a 63-char-safe name.
- A common `labels` block that every resource in the chart uses.

## Helpers defined here

| Template name                       | Purpose                                       |
|-------------------------------------|-----------------------------------------------|
| `named-templates.name`              | short app name (chart name, overridable).     |
| `named-templates.fullname`          | release-scoped, 63-char-safe resource name.   |
| `named-templates.chart`             | chart label value (`name-version`).           |
| `named-templates.selectorLabels`    | minimum stable label set for selectors.       |
| `named-templates.labels`            | full Kubernetes-recommended label set.        |

## Try it

```bash
helm lint charts/02-named-templates
helm template demo charts/02-named-templates | grep -E 'name:|labels:' | head -30
helm install demo charts/02-named-templates
kubectl get all -l app.kubernetes.io/instance=demo
```

## Things to notice

1. The Deployment and the Service share the same `labels` and `selector`
   blocks. Change `_helpers.tpl` once, every resource updates.
2. The `fullname` helper truncates to 63 characters because Kubernetes
   rejects names longer than that.
3. `selectorLabels` is intentionally a tiny subset of `labels`. The
   Deployment's `spec.selector.matchLabels` is immutable after creation, so
   we never put `helm.sh/chart` (which has a version in it) inside selectors.
