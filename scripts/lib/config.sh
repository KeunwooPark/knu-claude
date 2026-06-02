#!/usr/bin/env bash
# Shared config helpers for knu workflow scripts.
#
# Source this from a script:  source "$(dirname "$0")/../lib/config.sh"
#
# Per-repo settings live in <repo-root>/.claude/knu.json, written by /knu:init:
#
#   {
#     "baseBranch": "main",
#     "prLabel": "",
#     "issueLabels": { "refined": "", "refactor": "" }
#   }
#
# Everything has a sensible fallback, so the scripts also work with no config
# file at all (repo derived from gh, base branch = the repo's default branch).

# Absolute path to the consuming repo's knu.json (may not exist).
knu_config_file() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || return 0
  echo "${root}/.claude/knu.json"
}

# Read a jq path from knu.json; print nothing if the file or key is absent.
# Usage: knu_cfg '.baseBranch'
knu_cfg() {
  local query="$1" file
  file=$(knu_config_file)
  [[ -n "${file}" && -f "${file}" ]] || return 0
  jq -r "${query} // empty" "${file}" 2>/dev/null || true
}

# owner/repo of the current repository (from gh, which auto-detects it).
knu_repo() {
  gh repo view --json nameWithOwner --jq '.nameWithOwner'
}

# The integration branch: knu.json .baseBranch, else the repo's default branch.
knu_base_branch() {
  local b
  b=$(knu_cfg '.baseBranch')
  if [[ -z "${b}" ]]; then
    b=$(gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name' 2>/dev/null || echo "main")
  fi
  echo "${b}"
}

# Optional PR label (empty when unset — callers must skip labelling then).
knu_pr_label() {
  knu_cfg '.prLabel'
}

# Optional issue label by key, e.g. knu_issue_label refined.
knu_issue_label() {
  knu_cfg ".issueLabels.\"$1\""
}
