---
description: Check that the knu workflow prerequisites are satisfied — GitHub CLI installed and authenticated, a connected GitHub repo, jq, and a valid .claude/knu.json.
---

Diagnose whether the `/knu:*` commands are ready to run in this repository. This command is **read-only** — it inspects and reports, it does not change anything.

Run the checks below, then print a results table with a ✓/✗ for each and a short fix hint for any failure. End with an overall verdict and, if anything failed, the single most important next step.

```bash
echo "## knu doctor"

# 1. GitHub CLI installed
command -v gh >/dev/null && echo "gh installed: OK ($(gh --version | head -1))" || echo "gh installed: FAIL — install from https://cli.github.com/"

# 2. jq installed (the scripts parse JSON with it)
command -v jq >/dev/null && echo "jq installed: OK" || echo "jq installed: FAIL — install jq"

# 3. GitHub CLI authenticated
if gh auth status >/dev/null 2>&1; then echo "gh auth: OK"; else echo "gh auth: FAIL — run: gh auth login"; fi

# 4. Inside a git repo
if git rev-parse --show-toplevel >/dev/null 2>&1; then echo "git repo: OK ($(git rev-parse --show-toplevel))"; else echo "git repo: FAIL — not inside a git repository"; fi

# 5. Connected to a GitHub repo (remote resolvable by gh)
REPO=$(gh repo view --json nameWithOwner --jq '.nameWithOwner' 2>/dev/null || true)
if [[ -n "$REPO" ]]; then echo "github repo: OK ($REPO)"; else echo "github repo: FAIL — no GitHub remote; add one or run inside the repo. gh repo view failed"; fi

# 6. Config file present + valid JSON
ROOT=$(git rev-parse --show-toplevel 2>/dev/null || echo .)
CFG="$ROOT/.claude/knu.json"
if [[ -f "$CFG" ]]; then
  if jq empty "$CFG" >/dev/null 2>&1; then
    echo "knu.json: OK ($CFG)"
    echo "  baseBranch=$(jq -r '.baseBranch // "(unset → repo default)"' "$CFG")"
    echo "  prLabel=$(jq -r '.prLabel // ""' "$CFG")"
    echo "  issueLabels.refined=$(jq -r '.issueLabels.refined // ""' "$CFG")"
  else
    echo "knu.json: FAIL — invalid JSON at $CFG"
  fi
else
  echo "knu.json: MISSING — run /knu:init (commands still work using the repo's default branch)"
fi

# 7. Base branch exists on the remote
BASE=$(jq -r '.baseBranch // empty' "$CFG" 2>/dev/null || true)
[[ -z "$BASE" && -n "$REPO" ]] && BASE=$(gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name' 2>/dev/null || true)
if [[ -n "$BASE" ]]; then
  if git ls-remote --exit-code --heads origin "$BASE" >/dev/null 2>&1; then echo "base branch: OK ($BASE)"; else echo "base branch: FAIL — '$BASE' not found on origin"; fi
fi
```

Notes on reading the output:

- `gh installed`, `jq installed`, `gh auth`, and `github repo` are hard prerequisites — every command needs them.
- `knu.json: MISSING` is **not fatal**: the commands fall back to the repo's default branch and skip optional labels. Run `/knu:init` to customize (e.g. a non-default base branch like `staging`, or a PR label).
- `base branch: FAIL` means the configured `baseBranch` doesn't exist on `origin` — fix it with `/knu:init`, or push/rename the branch.
