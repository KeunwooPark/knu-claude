---
description: Commit all staged and unstaged changes with a proper commit message. Does not push.
---

Commit all staged and unstaged changes with a concise, well-formatted commit message.

Steps:

1. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/commit/context.sh"
   ```

   The script exits non-zero (with an error) if the working tree is clean — relay that to the user and stop.

   The output contains `BRANCH=`, `TYPE=`, `ISSUE=` followed by `---` and then `git status`, recent log, and `git diff`. Read these values — do not recompute them.

2. Draft a commit message:
   - First line: `<TYPE>: [#<ISSUE>] <short summary>` (50 chars or less)
   - Omit `[#<ISSUE>]` if `ISSUE` was empty.
   - Focus on _what_ changed, not _how_.
   - End with a blank line then: `Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>`
   - Write the message to a temp file: `MESSAGE_FILE=$(mktemp)`

3. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/commit/apply.sh" "$MESSAGE_FILE"
   ```

   - **Never pass `--no-verify`** — if the pre-commit hook fails, fix the underlying issue before retrying.

4. Print the commit hash and message from the script's output.

Do NOT push. Do NOT open a PR.
