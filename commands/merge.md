---
description: Merge the PR associated with the current branch into the base branch, then switch to it, pull, and delete the feature branch locally and remotely.
---

Merge the pull request for the current branch and clean up.

Run:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/merge/pr.sh"
```

Relay the output to the user.

If the script exits non-zero, read the error message and explain to the user what is blocking the merge (failing checks, merge conflicts, wrong branch, etc.).
