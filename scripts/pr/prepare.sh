#!/usr/bin/env bash
# Gather context for opening a PR: parse branch, check for existing PR, fetch issue title and commit log.
# Emits: BRANCH=, TYPE=, ISSUE=, EXISTING_PR_URL=, ISSUE_TITLE=, COMMIT_LOG_FILE=
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

BASE=$(knu_base_branch)
PR_LABEL=$(knu_pr_label)
BRANCH=$(git branch --show-current)

if [[ "${BRANCH}" == "${BASE}" || "${BRANCH}" == "main" ]]; then
  echo "::error::Run this from a feature branch, not '${BRANCH}'." >&2
  exit 1
fi

TYPE=""
ISSUE=""
if [[ "${BRANCH}" =~ ^([a-z]+)/([0-9]+)- ]]; then
  TYPE="${BASH_REMATCH[1]}"
  ISSUE="${BASH_REMATCH[2]}"
else
  echo "::error::Branch '${BRANCH}' does not match <type>/<issue>-<description>." >&2
  exit 1
fi

EXISTING_PR_URL=$(gh pr view --json url --jq '.url' 2>/dev/null || true)

if [[ -n "${EXISTING_PR_URL}" && -n "${PR_LABEL}" ]]; then
  gh pr edit "${EXISTING_PR_URL}" --add-label "${PR_LABEL}" >/dev/null 2>&1 || true
fi

ISSUE_TITLE=$(gh issue view "${ISSUE}" --json title --jq '.title' 2>/dev/null || echo "")

COMMIT_LOG_FILE=$(mktemp)
git log "${BASE}..HEAD" --oneline > "${COMMIT_LOG_FILE}"

cat <<EOF
BRANCH=${BRANCH}
TYPE=${TYPE}
ISSUE=${ISSUE}
EXISTING_PR_URL=${EXISTING_PR_URL}
ISSUE_TITLE=${ISSUE_TITLE}
COMMIT_LOG_FILE=${COMMIT_LOG_FILE}
EOF
