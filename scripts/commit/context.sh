#!/usr/bin/env bash
# Print branch context and working-tree diff for Claude to draft a commit message.
# Emits: BRANCH=, TYPE=, ISSUE=, then a --- separator, then git status + diff.
set -euo pipefail

BRANCH=$(git branch --show-current)

if [[ -z "$(git status --short)" ]]; then
  echo "::error::Nothing to commit — working tree is clean." >&2
  exit 1
fi

TYPE=""
ISSUE=""
if [[ "${BRANCH}" =~ ^([a-z]+)/([0-9]+)- ]]; then
  TYPE="${BASH_REMATCH[1]}"
  ISSUE="${BASH_REMATCH[2]}"
fi

cat <<EOF
BRANCH=${BRANCH}
TYPE=${TYPE}
ISSUE=${ISSUE}
---
EOF

echo "=== git status ==="
git status --short
echo ""
echo "=== git log (recent 3) ==="
git log --oneline -3
echo ""
echo "=== git diff (staged + unstaged) ==="
git diff HEAD
