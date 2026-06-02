#!/usr/bin/env bash
# Fetch a GitHub issue and its parent (if any) from the current repo.
# Usage: fetch.sh <issue-number>
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

ISSUE_NUMBER="${1:?issue-number required}"
REPO=$(knu_repo)
OWNER="${REPO%%/*}"
NAME="${REPO##*/}"

echo "=== Issue #${ISSUE_NUMBER} ==="
gh issue view "${ISSUE_NUMBER}"
echo ""

PARENT=$(gh api graphql -f query="{ repository(owner: \"${OWNER}\", name: \"${NAME}\") { issue(number: ${ISSUE_NUMBER}) { parent { number title } } } }" --jq '.data.repository.issue.parent // empty')

if [[ -n "${PARENT}" ]]; then
  PARENT_NUMBER=$(echo "${PARENT}" | jq -r '.number')
  echo "=== Parent Issue #${PARENT_NUMBER} ==="
  gh issue view "${PARENT_NUMBER}"
fi
