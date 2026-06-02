#!/usr/bin/env bash
# Stage all changes and commit using the message in a file.
# Usage: apply.sh <MESSAGE_FILE>
set -euo pipefail

MESSAGE_FILE="${1:?MESSAGE_FILE required}"

if [[ ! -f "${MESSAGE_FILE}" ]]; then
  echo "::error::Message file not found: ${MESSAGE_FILE}" >&2
  exit 1
fi

git add -A
git commit -F "${MESSAGE_FILE}"

HASH=$(git rev-parse --short HEAD)
echo "Committed ${HASH}: $(git log -1 --format='%s')"
