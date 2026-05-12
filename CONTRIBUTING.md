# Contributing

Thanks for considering a contribution. This repo is a teaching cookbook, so
the bar for new content is:

1. Each chart teaches exactly **one** concept.
2. The chart is installable as-is on a stock Kubernetes 1.30+ cluster.
3. The chart contains a `README.md` that explains the pattern in plain words
   before any YAML.

## Local toolchain

| Tool                                            | Why                       |
|-------------------------------------------------|---------------------------|
| [Helm 3.14+](https://helm.sh/docs/intro/install/) | render / install / lint |
| [helm-unittest](https://github.com/helm-unittest/helm-unittest) | optional: unit tests |
| [yamllint](https://github.com/adrienverge/yamllint) | optional: style          |

Install the unittest plugin once:

```bash
helm plugin install https://github.com/helm-unittest/helm-unittest
```

## The three checks every PR must pass

Run these from the repo root. CI mirrors them.

### 1. Lint

```bash
helm lint charts/<chart-name>
```

Or lint everything:

```bash
./scripts/lint-all.sh
```

`helm lint` must report `0 chart(s) failed`. Warnings are tolerated only if
the PR description explains why.

### 2. Render

```bash
helm template demo charts/<chart-name>
```

This must produce valid YAML with no template errors. For charts that have
multiple values files (see `charts/05-multi-env`), render each:

```bash
for f in charts/05-multi-env/values-*.yaml; do
  echo "--- $f ---"
  helm template demo charts/05-multi-env -f "$f" >/dev/null
done
```

### 3. Unit tests (optional but encouraged)

If a chart ships a `tests/` directory with `helm-unittest` specs:

```bash
helm unittest charts/<chart-name>
```

## Style guide

- `apiVersion: v2` on every chart.
- 2-space indentation in YAML; no tabs.
- Resource names come from `{{ include "<chart>.fullname" . }}`.
- Common labels come from `{{ include "<chart>.labels" . | nindent N }}`.
- Always set `app.kubernetes.io/part-of: onemoretechie-cookbook`.
- Default image: `nginx:1.27-alpine` unless the recipe specifically requires
  something else (e.g. chart 6 pulls Redis as a dependency).
- Resource requests AND limits on every Deployment.
- `securityContext`: `runAsNonRoot: true`, `readOnlyRootFilesystem: true`,
  `allowPrivilegeEscalation: false`, drop `ALL` capabilities.
- LF line endings; see `.gitattributes`.

## Commit messages

Conventional, short subject (<= 72 chars), present tense:

```
charts/03-flow-control: add range example over .Values.extraEnv
```

## License

By contributing you agree your work is released under the [MIT license](LICENSE).
