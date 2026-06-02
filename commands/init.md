---
description: Connect the knu workflow commands to the current repository by writing .claude/knu.json (base branch, optional labels).
---

Set up `.claude/knu.json` in the current repository so the other `/knu:*` commands know this repo's base branch and label conventions. Re-running this command updates the existing config.

Steps:

1. **Preflight.** Confirm the tooling is ready before writing anything. Run:

   ```bash
   command -v gh >/dev/null && echo "gh: ok" || echo "gh: MISSING"
   command -v jq >/dev/null && echo "jq: ok" || echo "jq: MISSING"
   gh auth status 2>&1 | head -1
   gh repo view --json nameWithOwner,defaultBranchRef --jq '"repo=\(.nameWithOwner) default=\(.defaultBranchRef.name)"'
   ```

   - If `gh` or `jq` is missing, or `gh auth status` is not logged in, or `gh repo view` fails (not a GitHub repo / no remote), stop and tell the user to run `/knu:doctor` for details. Do not write the config.

2. **Read any existing config.** If `.claude/knu.json` already exists at the repo root (`git rev-parse --show-toplevel`), read it and use its values as the defaults below.

3. **Gather settings via `AskUserQuestion`** (offer the detected/existing value as the recommended first option):
   - **Base branch** — the integration branch feature branches start from and target. Default to the existing `baseBranch`, else the detected default branch. Offer the default branch and common alternatives (e.g. `develop`, `staging`).
   - **PR label** (optional) — a label automatically added to every PR opened by `/knu:pr` (e.g. `need-human-check`). Offer "none" as a recommended option; empty string means no labelling.
   - **Refined-issue label** (optional) — a label `/knu:issue-critic` applies when it writes a refined issue back. Offer "none"; empty string means no labelling.

   For the label questions, if the user picks a non-empty label, verify it exists in the repo (`gh label list --search "<label>"`); if it doesn't, offer to create it (`gh label create`) or proceed without it.

4. **Write the config** to `<repo-root>/.claude/knu.json` (create `.claude/` if needed):

   ```json
   {
     "baseBranch": "main",
     "prLabel": "",
     "issueLabels": { "refined": "" }
   }
   ```

   Fill in the gathered values. Use `""` for any optional label the user left unset.

5. **Confirm.** Print the resolved config and a one-line summary (e.g. "knu connected to `owner/repo`, base branch `main`, no PR label"). Suggest the user commit `.claude/knu.json`, and run `/knu:doctor` to verify.
