---
description: Stage the relevant changes and create a conventional local commit without pushing
agent: build
---

Commit the completed current changes.

1. Run `git status`, `git diff`, and `git diff --staged` to understand the change set.
2. Load the `commits` skill and follow it for the commit message.
3. Stage only files that belong to this change; never stage unrelated files blindly.
4. Create the local commit without asking again, then report its hash and summary.
5. Never push, tag, publish, or create a release without separate explicit user approval.
