#!/usr/bin/env bash
# Create and checkout a feature branch from the base branch.
# Usage: branch.sh <TYPE> <ISSUE_NUMBER> <DESCRIPTION>
# Example: branch.sh feat 123 add-book-filter
set -euo pipefail

source "$(dirname "$0")/../lib/config.sh"

TYPE="${1:?TYPE required (feat|fix|chore|docs|test|refactor)}"
ISSUE_NUMBER="${2:?ISSUE_NUMBER required}"
DESCRIPTION="${3:?DESCRIPTION required (lowercase-hyphenated, 3-5 words)}"

BASE=$(knu_base_branch)
BRANCH="${TYPE}/${ISSUE_NUMBER}-${DESCRIPTION}"

CURRENT=$(git branch --show-current)
if [[ "${CURRENT}" != "${BASE}" ]]; then
  git checkout "${BASE}"
fi
git pull --ff-only origin "${BASE}"

git checkout -b "${BRANCH}"

echo "BRANCH=${BRANCH}"
echo "Created and checked out branch '${BRANCH}' from ${BASE}."
