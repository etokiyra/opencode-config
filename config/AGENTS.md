# Global engineering instructions

## Evidence and execution

- Inspect the actual source, configuration, project documentation, and current dependency conventions before claiming facts or editing. Use live official documentation for tools and libraries when current behavior matters.
- Implement the requested change end to end. Do not stop at a proposal when implementation is expected.
- Match the project's architecture, style, dependencies, and test conventions unless there is a concrete technical reason to diverge. Prefer the smallest maintainable change; do not overengineer or add unnecessary dependencies, plugins, services, or abstractions.
- Never invent command output, test results, model capabilities, prices, paths, or citations. Say plainly when something was not run or could not be verified.

## Delegation and cost discipline

- Keep primary reasoning and implementation on the session's selected model. Offload bounded bulk search, exploration, inspection, summarization, existing-test execution, and output compression to the focused cheap subagents when that saves context; do not spawn overlapping agents for the same question.
- Give each subagent a narrow target and only the necessary context. Prefer targeted search and file slices over repeated full-file reads. Skip binaries, build artifacts, generated files, caches, and irrelevant vendor/dependency trees.
- Free SubQ agents are for non-sensitive work only: requests are retained and may be reviewed for misuse, although the catalog says they are not used for training. Never send credentials, secrets, private user data, or content marked confidential to them. Use the paid ZDR Hy4 fallback or keep sensitive work in the main session.
- Never automatically delegate to Kimi K3.1 Pro or select it as a fallback. It is manual-only through the `escalate` primary agent or `/escalate`; `subagent:escalate` is denied deliberately.
- Do not invoke an agent merely because it exists. Summarize results once, avoid duplicate searches, and stop delegated work when the evidence is sufficient.

## Changes and verification

- Run the relevant narrow tests first, then the nearest affected build or suite when warranted. Run applicable formatters and linters. Investigate failures and report pre-existing or unrelated failures rather than hiding, weakening, or masking them.
- Do not read, print, copy into prompts, or modify credentials, private keys, tokens, auth files, or secret environment files. Do not try to bypass a permission denial or other security boundary.
- Check `git status` and `git diff` before finishing. Review only the intended changes and ensure generated or unrelated files are not staged accidentally.
- Commit completed local work when appropriate without asking for additional approval. Use the repository's commit conventions and stage only the relevant files.
- Never push, deploy, publish, create a public release, merge an external PR, or change production without explicit user approval. Creating a tag or release also requires explicit approval. Never perform these actions merely because a command or agent description mentions them.

## Handoff

Finish with a concise, accurate report covering:
1. Files and behavior changed, plus important decisions.
2. Verification actually run and its result, including exact failures or skipped checks.
3. Remaining work, uncertainty, or limitations.
4. Git state: commit if one was created, otherwise uncommitted changes; confirm that nothing was pushed, deployed, or published.
