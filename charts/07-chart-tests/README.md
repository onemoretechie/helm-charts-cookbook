# 07 - chart-tests

A chart with a built-in connection test that you trigger with `helm test`.

## What this chart teaches

- `templates/tests/` is the conventional directory for `helm test` resources.
- A test resource is just a normal Pod (or Job) with two annotations:
  - `helm.sh/hook: test`
  - `helm.sh/hook-delete-policy: before-hook-creation,hook-succeeded`
- The test only fires when you run `helm test <release>` - never during
  install or upgrade.
- The test passes when the pod exits 0; it fails when the pod exits non-zero
  or hits its `activeDeadlineSeconds`.

## Try it

```bash
helm install probe charts/07-chart-tests
kubectl rollout status deploy/probe-chart-tests
helm test probe
```

Expected output:

```
NAME: probe
LAST DEPLOYED: ...
STATUS: deployed
TEST SUITE: probe-chart-tests-test-connection
Last Started: ...
Last Completed: ...
Phase: Succeeded
```

## What `helm test` is good for

- Quick post-deploy smoke test: "did the Service answer at all?"
- Verifying CRD-driven contracts that don't show up in `kubectl rollout status`.
- A safety net in CD pipelines: run `helm test` after `helm upgrade`.

## What `helm test` is **not** for

- Long integration tests. The test pod has an `activeDeadlineSeconds`; use
  a real CI job for slow tests.
- Tests of unrelated systems. Keep the scope to "is this release healthy?"
- Replacing readiness probes. The readiness probe gates traffic; the test
  pod confirms the chart's wiring is right.

## Things to notice

1. The test pod's `command` uses `wget --spider` because busybox doesn't ship
   `curl`. For more thorough probes use an image that has both.
2. Without `before-hook-creation` in the delete policy, a second `helm test`
   would fail with "pod already exists" because the previous run left one.
3. The probe image and test path are values, so callers can swap them
   without forking the chart.
