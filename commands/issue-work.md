---
description: Read a GitHub issue and plan how to implement it. Use when the user provides an issue number and wants to understand the work needed.
argument-hint: [issue-number] [--autonomous]
---

Read a GitHub issue from the current repository and create an implementation plan.

`$ARGUMENTS` is `<issue-number>` optionally followed by `--autonomous`. Parse it:

- `ISSUE_NUMBER` — the first whitespace-separated token.
- `AUTONOMOUS` — true if `--autonomous` appears anywhere in `$ARGUMENTS`.

Steps:

1. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/issue/fetch.sh" <ISSUE_NUMBER>
   ```

   The output contains the issue body and, if one exists, the parent issue body. Read both.

2. Determine the branch type (`feat`, `fix`, `chore`, `docs`, `test`, `refactor`) and a short 3–5 word description from the issue content.
   - **Interactive mode** (default): if ambiguous, ask the user before continuing.
   - **Autonomous mode** (`--autonomous`): never ask. Infer the best-fit type from the issue title's `<tag>:` prefix per `${CLAUDE_PLUGIN_ROOT}/rules/create-issue.md`; if missing, infer from the body.

3. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/issue/branch.sh" <TYPE> <ISSUE_NUMBER> <description>
   ```

   The script checks out the base branch, pulls, and creates the branch. It emits `BRANCH=…`.

4. Read any relevant source files to understand the current state.

5. Create a clear implementation plan. Start the plan with an **Acceptance criteria checklist**: locate the issue's `## Acceptance criteria` section (or its localized equivalent, e.g. `## 수락 기준`) and echo every item verbatim as a Markdown checkbox list (`- [ ] …`) so the plan and the issue stay in sync during implementation. If the issue has no AC section, say so explicitly in the plan — do not fabricate AC. After the checklist, cover:
   - What needs to be built or changed
   - Which files to modify or create
   - Any edge cases or open questions

6. **Final step depends on mode:**
   - **Interactive mode:** Stop after presenting the plan. Do NOT start implementing — wait for the user to explicitly ask you to proceed.
   - **Autonomous mode:** Skip the stop guard and proceed directly into implementing the plan.
