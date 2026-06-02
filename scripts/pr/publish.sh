#!/usr/bin/env bash
# Push current branch and create a PR (or print URL if one already exists).
# Usage: publish.sh <TITLE> <BODY_FILE>
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

TITLE="${1:?TITLE required}"
BODY_FILE="${2:?BODY_FILE required}"

if [[ ! -f "${BODY_FILE}" ]]; then
  echo "::error::Body file not found: ${BODY_FILE}" >&2
  exit 1
fi

BASE=$(knu_base_branch)
PR_LABEL=$(knu_pr_label)
BRANCH=$(git branch --show-current)
git push -u origin "${BRANCH}"

EXISTING=$(gh pr view --json url --jq '.url' 2>/dev/null || true)
if [[ -n "${EXISTING}" ]]; then
  [[ -n "${PR_LABEL}" ]] && gh pr edit "${EXISTING}" --add-label "${PR_LABEL}" >/dev/null 2>&1 || true
  echo "PR already exists: ${EXISTING}"
  exit 0
fi

LABEL_ARGS=()
[[ -n "${PR_LABEL}" ]] && LABEL_ARGS=(--label "${PR_LABEL}")

URL=$(gh pr create --base "${BASE}" "${LABEL_ARGS[@]}" --title "${TITLE}" --body-file "${BODY_FILE}" | tail -1)
echo "${URL}"
