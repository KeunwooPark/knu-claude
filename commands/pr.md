---
description: Commit all changes, push, and open a PR if one doesn't exist yet.
---

Commit all staged and unstaged changes, push the current branch, and open a pull request targeting the base branch (see `/knu:init` / `.claude/knu.json`; defaults to the repo's default branch).

Steps:

1. If there are uncommitted changes, commit them first using `/knu:commit`.

2. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/pr/prepare.sh"
   ```

   The script exits non-zero with a message if on the base branch or `main`, or if the branch name doesn't match the expected format. Relay errors to the user and stop.

   The output contains `BRANCH=`, `TYPE=`, `ISSUE=`, `EXISTING_PR_URL=`, `ISSUE_TITLE=`, `COMMIT_LOG_FILE=`. Read these values — do not recompute them.
   - If `EXISTING_PR_URL` is non-empty, print it and stop — do not create a duplicate.

3. Draft the PR:
   - **Title:** `<TYPE>: [#<ISSUE>] <short summary of the commits>` (derived from `COMMIT_LOG_FILE` and `ISSUE_TITLE`, 5–10 words)
   - **Body:**

     ```
     ## Updates
     - <bullet summary of what changed, derived from commits>

     ## Reuse considered
     <If any new shared component or utility files were added, list each one and briefly state what
     existing code was considered and why it didn't fit (see the Reuse & duplication rule). If no new
     shared files were added, omit this section entirely.>

     Closes #<ISSUE>
     ```

   Write the body to a temp file: `BODY_FILE=$(mktemp)`

4. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/pr/publish.sh" "<TITLE>" "$BODY_FILE"
   ```

   The script pushes the branch, creates the PR (or prints the existing URL if a race occurred), and prints the PR URL.

5. Print the PR URL.
