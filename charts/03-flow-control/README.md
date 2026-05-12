# 03 - flow-control

How to make a chart adapt to different environments without forking it. Uses
`if`, `else`, `with`, `range`, and `default` to turn template fragments on
and off based on values.

## What this chart teaches

| Action keyword | Example in this chart                         | Why it matters                            |
|----------------|-----------------------------------------------|-------------------------------------------|
| `if` / `else`  | Whole `ingress.yaml` renders only when `ingress.enabled`. | Conditional resources.                    |
| `with`         | `configmap-extra.yaml` rebinds `.` to `.Values.extraConfig`. | Less typing in deep scopes.               |
| `range` (list) | `extraEnv` -> container env vars.             | Loop over an array.                       |
| `range` (map)  | `extraLabels` -> pod labels.                  | Loop over a map.                          |
| `default`      | `replicas: {{ .Values.replicaCount \| default 1 }}` | Safety net when callers clear a value.    |
| `required`     | Ingress TLS secret name.                      | Fail fast if a contract isn't met.        |

## Try it

```bash
# Minimum render - no ingress, no extras, no sidecar.
helm template demo charts/03-flow-control

# Turn on everything via --set.
helm template demo charts/03-flow-control \
  --set ingress.enabled=true \
  --set extraConfig.enabled=true \
  --set sidecar.enabled=true

# range over a list:
helm template demo charts/03-flow-control \
  --set 'extraEnv[0].name=GREETING' --set 'extraEnv[0].value=hi' \
  --set 'extraEnv[1].name=COLOR'    --set 'extraEnv[1].value=blue'

# range over a map:
helm template demo charts/03-flow-control \
  --set extraLabels.team=platform --set extraLabels.tier=web
```

## Things to notice

1. `{{- ... -}}` (with dashes) trims whitespace on both sides so the rendered
   YAML stays valid. Without trimming, empty templates leave blank lines that
   look ugly but parse fine.
2. Inside `with .Values.extraConfig`, the dot `.` refers to that sub-tree.
   Use `$` to escape back to the root context (for `$.Release.Name`, etc.).
3. `required` blows up at render time with a clear error - much better than a
   confusing Kubernetes API rejection later.
