#!/usr/bin/env bash
# Fetch a GitHub Actions run summary and failed logs, and download all artifacts.
# Usage: fetch.sh <run-id-or-url>
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

ARG="${1:?run-id-or-url required}"
REPO=$(knu_repo)
SLUG="${REPO//\//-}"

# Extract numeric run ID from a full URL or plain number.
if [[ "${ARG}" == *"/runs/"* ]]; then
  RUN_ID="${ARG##*/runs/}"
  RUN_ID="${RUN_ID%%/*}"
else
  RUN_ID="${ARG}"
fi

echo "=== Run summary (run ${RUN_ID}) ==="
gh run view "${RUN_ID}"
echo ""

echo "=== Failed logs ==="
gh run view "${RUN_ID}" --log-failed || true
echo ""

BASE_DIR="${HOME}/Downloads/knu-action/${SLUG}/${RUN_ID}"
mkdir -p "${BASE_DIR}"

echo "=== Downloading artifacts → ${BASE_DIR} ==="
# No --name: downloads every artifact attached to the run, each into its own subdir.
gh run download "${RUN_ID}" --dir "${BASE_DIR}" 2>/dev/null \
  && echo "  OK" \
  || echo "  (no artifacts, or none downloadable — skipped)"

echo ""
echo "Artifacts saved to ${BASE_DIR}/. Inspect logs and any artifacts before diagnosing."
