#!/usr/bin/env bash
# Merge the PR for the current branch into the base branch, then clean up.
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

BASE=$(knu_base_branch)
BRANCH=$(git branch --show-current)

if [[ "${BRANCH}" == "${BASE}" || "${BRANCH}" == "main" ]]; then
  echo "::error::Already on ${BRANCH}. Run this from a feature branch." >&2
  exit 1
fi

PR_JSON=$(gh pr view --json number,title,state,mergeable 2>&1) || {
  echo "::error::No PR found for branch '${BRANCH}'." >&2
  exit 1
}

STATE=$(echo "${PR_JSON}" | jq -r '.state')
MERGEABLE=$(echo "${PR_JSON}" | jq -r '.mergeable')
PR_NUMBER=$(echo "${PR_JSON}" | jq -r '.number')

if [[ "${STATE}" != "OPEN" ]]; then
  echo "::error::PR #${PR_NUMBER} is not open (state: ${STATE})." >&2
  exit 1
fi

if [[ "${MERGEABLE}" == "CONFLICTING" ]]; then
  echo "::error::PR #${PR_NUMBER} has merge conflicts. Resolve them before merging." >&2
  exit 1
fi

FAILING=$(gh pr checks "${PR_NUMBER}" --json name,state --jq '.[] | select(.state != "SUCCESS" and .state != "SKIPPED" and .state != "NEUTRAL") | "\(.name): \(.state)"' 2>/dev/null || true)
if [[ -n "${FAILING}" ]]; then
  echo "::error::The following checks are not passing:" >&2
  echo "${FAILING}" >&2
  exit 1
fi

PREFIX="${BRANCH%%/*}"
if [[ "${PREFIX}" == "docs" || "${PREFIX}" == "test" ]]; then
  MERGE_FLAG="--merge"
else
  MERGE_FLAG="--squash"
fi

gh pr merge "${PR_NUMBER}" ${MERGE_FLAG} --delete-branch
git checkout "${BASE}"
git pull origin "${BASE}"
git branch -d "${BRANCH}" 2>/dev/null || true

echo "Merged PR #${PR_NUMBER} into ${BASE} and deleted branch '${BRANCH}'."
