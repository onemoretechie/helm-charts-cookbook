# 04 - hooks

Lifecycle hooks that run at well-defined points during a Helm release.

## What this chart teaches

| Annotation                       | Value(s) used here                 | Effect                                  |
|----------------------------------|------------------------------------|-----------------------------------------|
| `helm.sh/hook`                   | `pre-install`, `post-install`, `post-upgrade` | When the resource runs.       |
| `helm.sh/hook-weight`            | `-10`, `0`, `10`                   | Ordering inside a phase (low first).    |
| `helm.sh/hook-delete-policy`     | `before-hook-creation`, `hook-succeeded` | When Helm deletes the hook object. |

The chart ships three hook Jobs:

1. **pre-install** (`weight: -10`) - fictional DB seeding step. Runs before
   the Deployment / Service are created.
2. **post-install** (`weight: 10`) - announcement step. Runs after the
   Deployment is rolled out.
3. **post-upgrade** (`weight: 0`) - smoke-test step. Runs only on `helm upgrade`.

## Try it

```bash
helm install demo charts/04-hooks
kubectl get jobs -n default
helm upgrade demo charts/04-hooks
kubectl logs -l app.kubernetes.io/component=hook --tail=20
```

To watch a hook actually run, drop the `hook-succeeded` policy temporarily so
the Job sticks around after success.

## Hook events Helm supports (full list)

`pre-install`, `post-install`, `pre-delete`, `post-delete`, `pre-upgrade`,
`post-upgrade`, `pre-rollback`, `post-rollback`, `test`.

Chart 7 uses the `test` hook.

## Gotchas

1. Hook resources are NOT tracked as part of the release in the same way as
   ordinary resources. `helm uninstall` will still try to clean them up, but
   relying on hooks to "own" persistent state is brittle - prefer real
   Kubernetes Job objects (no hook annotation) when state must survive.
2. A failed hook fails the whole release. If you don't want that, use
   a regular Job and a Helm subchart that depends on it instead.
3. `helm.sh/hook-delete-policy: before-hook-creation` is almost always what
   you want - without it, a second install fails with "already exists".
