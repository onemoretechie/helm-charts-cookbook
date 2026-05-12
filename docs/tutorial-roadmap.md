# Tutorial Roadmap

This file maps each chart in the cookbook to its companion YouTube episode on
the OneMoreTechie channel. Episode numbers match the chart numbers so the
sequence is easy to follow.

| Ep. | Chart                                       | Title                                           | Core takeaway |
|-----|---------------------------------------------|-------------------------------------------------|---------------|
| 01  | [charts/01-hello-helm](../charts/01-hello-helm)         | Your first Helm chart in 5 minutes              | What `Chart.yaml`, `values.yaml`, `templates/`, and `NOTES.txt` actually do. |
| 02  | [charts/02-named-templates](../charts/02-named-templates) | Stop copy-pasting labels: `_helpers.tpl`        | `define` / `include`, common labels, fullname pattern, why every chart needs them. |
| 03  | [charts/03-flow-control](../charts/03-flow-control)   | `if`, `with`, `range`, `default`                | Conditional resources, safe access to nested values, looping over lists / maps. |
| 04  | [charts/04-hooks](../charts/04-hooks)                 | Lifecycle hooks without footguns                | `pre-install`, `post-install`, `post-upgrade`, hook weights, delete policies. |
| 05  | [charts/05-multi-env](../charts/05-multi-env)         | One chart, three environments                   | Layered values files, env-specific resources / ingress / replica counts. |
| 06  | [charts/06-dependencies](../charts/06-dependencies)   | Subcharts and `Chart.lock`                      | `dependencies:` block, aliases, condition keys, when to fork vs. depend. |
| 07  | [charts/07-chart-tests](../charts/07-chart-tests)     | `helm test`: built-in smoke tests               | `helm.sh/hook: test` pods, hook-delete-policy, what NOT to test here. |

## Suggested viewing order

1 -> 2 -> 3 -> 5 -> 4 -> 6 -> 7

- Charts 1-3 establish the syntax baseline.
- Chart 5 reinforces values-driven thinking before hooks add lifecycle nuance.
- Chart 4 (hooks) is easier once multi-env mental model is solid.
- Charts 6-7 are the "production polish" layer.

## What this cookbook intentionally does **not** cover

These are out of scope here and may get their own dedicated repos:

- OCI registry publishing (`helm push` to ghcr.io / ECR / Harbor).
- Signing charts with `cosign` / `helm verify`.
- Chart museums, ChartMuseum, etc.
- ArgoCD / Flux application wrapping.
- Helmfile / Helmsman orchestration.
- Operators / CRDs / kustomize-vs-helm debates.

Keeping each repo focused makes the tutorials easier to follow.
