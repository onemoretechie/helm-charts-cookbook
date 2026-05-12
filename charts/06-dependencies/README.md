# 06 - dependencies

Pull a published chart in as a subchart, with a condition key, an alias, a
tag, and an `import-values` mapping.

## What this chart teaches

| Concept                 | Where to look                                      |
|-------------------------|----------------------------------------------------|
| `dependencies:` block   | `Chart.yaml`                                       |
| `condition:`            | `redis.enabled` toggles the subchart on/off.       |
| `alias:`                | Renders `redis` as `cache` (changes Service names).|
| `tags:`                 | `tags.storage=true/false` groups deps.             |
| `import-values:`        | Maps subchart values up to the parent scope.       |
| `Chart.lock`            | Pinned dependency resolution; reproducible installs.|

The parent chart deploys an nginx pod that, if the Redis subchart is enabled,
gets `CACHE_HOST` / `CACHE_PORT` env vars pointing at the subchart's Service.

## Important: this chart needs `helm dependency update` first

The actual Redis chart is **not** committed - subchart `.tgz` files live in
`charts/06-dependencies/charts/` and are gitignored. To install for real:

```bash
# Bitnami chart repo (only needed once on your workstation)
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# Resolve and download the subchart
helm dependency update charts/06-dependencies

# Now you can render / install
helm template demo charts/06-dependencies --set redis.enabled=true
helm install demo charts/06-dependencies --set redis.enabled=true
```

## Without Internet access

`helm template` and `helm lint` still work on the parent chart's own
templates without resolving deps, as long as `redis.enabled` stays `false`
(no subchart references get rendered).

## Things to notice

1. **Alias changes service names.** Because `alias: cache` is set, the Redis
   master Service is `release-cache-master`, not `release-redis-master`. The
   helper `dependencies.redisHost` encodes that so callers don't have to.
2. **Condition keys live in `Chart.yaml`, values live in `values.yaml`.** The
   string `redis.enabled` in `Chart.yaml`'s `condition:` field is a dotted
   path *into* `values.yaml` - they must agree.
3. **Tag toggles are coarser-grained.** A tag turns on/off a whole group of
   deps. Use tags for "the entire storage layer is off in CI"; use conditions
   for "this one optional dep is off".
4. **Chart.lock is reproducibility.** Commit it alongside `Chart.yaml` so a
   future `helm dependency build` (note: build, not update) fetches the same
   versions you tested with.
