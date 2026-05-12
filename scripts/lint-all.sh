#!/usr/bin/env bash
# lint-all.sh
# Walks charts/ and runs `helm lint` + `helm template` on every chart.
# Fails fast on the first chart that does not lint or render cleanly.
#
# Usage:
#   ./scripts/lint-all.sh            # lint + template every chart
#   ./scripts/lint-all.sh --no-deps  # skip `helm dependency update` step
#
# Exit codes:
#   0  every chart linted and rendered
#   1  one or more charts failed
#   2  helm binary not found

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CHARTS_DIR="${REPO_ROOT}/charts"

SKIP_DEPS=0
for arg in "$@"; do
  case "$arg" in
    --no-deps) SKIP_DEPS=1 ;;
    -h|--help)
      sed -n '2,15p' "$0"
      exit 0
      ;;
  esac
done

if ! command -v helm >/dev/null 2>&1; then
  echo "ERROR: helm is not installed or not on PATH." >&2
  exit 2
fi

HELM_VER="$(helm version --short 2>/dev/null || true)"
echo "Using ${HELM_VER}"
echo "Repo: ${REPO_ROOT}"
echo

if [[ ! -d "${CHARTS_DIR}" ]]; then
  echo "ERROR: charts directory not found at ${CHARTS_DIR}" >&2
  exit 1
fi

failed=()
ok=()

for chart in "${CHARTS_DIR}"/*/; do
  chart="${chart%/}"
  name="$(basename "${chart}")"
  echo "==> ${name}"

  if [[ -f "${chart}/Chart.yaml" ]] && grep -q '^dependencies:' "${chart}/Chart.yaml" && [[ "${SKIP_DEPS}" -eq 0 ]]; then
    echo "    helm dependency update"
    if ! helm dependency update "${chart}" >/dev/null 2>&1; then
      echo "    (warn) dependency update failed; continuing in offline mode"
    fi
  fi

  if ! helm lint "${chart}"; then
    failed+=("${name} (lint)")
    continue
  fi

  if ! helm template "release-${name}" "${chart}" >/dev/null; then
    failed+=("${name} (template)")
    continue
  fi

  ok+=("${name}")
  echo
done

echo "============================================="
echo "Charts OK     : ${#ok[@]}"
for c in "${ok[@]:-}"; do
  [[ -n "$c" ]] && echo "  - ${c}"
done
echo "Charts FAILED : ${#failed[@]}"
for c in "${failed[@]:-}"; do
  [[ -n "$c" ]] && echo "  - ${c}"
done
echo "============================================="

if [[ "${#failed[@]}" -gt 0 ]]; then
  exit 1
fi
