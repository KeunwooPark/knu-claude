---
description: Read GitHub Actions run logs, find the failure reason, and fix it. Use when the user provides a GitHub Actions run number or URL and wants the failure diagnosed and fixed.
argument-hint: [run-number-or-url]
---

Investigate a failing GitHub Actions run and fix the error.

Steps:

1. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/action/fetch.sh" "$ARGUMENTS"
   ```

   The script accepts a plain run number or a full Actions URL. It prints the run summary and failed logs, and downloads all of the run's artifacts to a run-scoped directory under `~/Downloads/knu-action/`. Read the full output carefully — the exact base directory is printed at the end.

2. **Analyze and identify the root cause**:
   - Categorize the failure: type error, test failure, lint error, build error, missing env var, infra/flaky issue, etc.
   - Read the relevant source files referenced in the logs.
   - If the run produced artifacts (screenshots, traces, server logs, coverage, etc.), inspect them in the printed base directory — they usually pinpoint the failure faster than the raw logs. For UI/E2E failures, open any failure screenshots and traces and locate the target element before editing code; a visibility failure is often an offscreen element (add a scroll in the test) or an unmet precondition (the page never reached the state that mounts the element), not a bug in the page.
   - If the failure is clearly an infra or flaky issue (not a code problem), describe it to the user and stop — do not guess at a code fix.

3. **Create an issue, branch, and fix the error**:
   - Create a GitHub issue describing the bug (the current repo is used automatically):
     ```bash
     gh issue create --title "fix: <short summary>" --body "<root cause and fix plan>"
     ```
     Note the issue number from the output.
   - Create a branch off the base branch using that issue number:
     ```bash
     bash "${CLAUDE_PLUGIN_ROOT}/scripts/issue/branch.sh" fix <issue-number> <short-description>
     ```
   - Apply the minimal fix needed to resolve the root cause.
   - Follow all project conventions from CLAUDE.md.
   - Do not refactor surrounding code or add features beyond what the fix requires.

4. **Verify locally**:

   Run the check that matches the failure type, using this repo's own tooling (infer the exact command from `package.json` scripts, `Makefile`, CI config, etc.):
   - Type error → the repo's typecheck command
   - Test failure → the specific failing test file
   - Lint error → the repo's lint command
   - Build error → the repo's build command

   Confirm the check passes before proceeding.

5. **Open a PR**:

   After the local check passes, open a PR so reviewers can see the fix:
   - Commit the change via `/knu:commit`.
   - Open the PR via `/knu:pr` (see `commands/pr.md` for the title/body format).
   - Note the PR number from the resulting URL.

6. **Report**: Summarize what the root cause was, what you changed, which check confirmed the fix, and the PR URL.
