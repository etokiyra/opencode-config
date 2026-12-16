# opencode-config

A portable global [OpenCode](https://opencode.ai) V2 setup for **OpenCode Go**, focused on practical autonomous engineering, bounded permissions, and low allowance consumption.

![license](https://img.shields.io/badge/license-MIT-4c9ee8?style=flat-square)
![target](https://img.shields.io/badge/target-OpenCode%20V2-5963fc?style=flat-square)
![provider](https://img.shields.io/badge/provider-OpenCode%20Go-90b99f?style=flat-square)

## Install

```bash
git clone <this-repository> opencode-config
cd opencode-config
./install.sh
# Or choose a different parent for the inherited MCP layer:
./install.sh ~/some-projects-directory
```

The installer timestamps a backup under `~/.config/opencode.bak-*`, then installs the global config, `AGENTS.md`, agents, commands, and skills. It does not install or print authentication files. Existing workspace MCP files are not overwritten.

Connect through OpenCode when needed:

```text
/connect → OpenCode → sign in
```

Configuration normally reloads automatically. Use `/reload` to force a full configuration reload; do not restart merely for an ordinary config edit.

## Installed files

| Destination | Purpose |
| --- | --- |
| `~/.config/opencode/opencode.jsonc` | Models, permissions, policies, built-in agent overrides, preserved MCP integrations |
| `~/.config/opencode/AGENTS.md` | Global execution, verification, delegation, Git, and handoff rules |
| `~/.config/opencode/agents/` | Focused cheap subagents, utility primaries, and manual Kimi escalation |
| `~/.config/opencode/commands/` | `/review`, `/commit`, `/issue`, `/design`, `/escalate` |
| `~/.config/opencode/skills/` | `debugging`, `commits`, `tests`, `release` |
| `~/.config/opencode-unlimited/opencode/` | Isolated allow-all config and instructions for unlimited mode |
| `~/.local/bin/opencode-unlimited` | Standalone unlimited launcher |
| `<workspace>/opencode.jsonc` | Existing inherited MCP layer for projects below that directory |

The canonical source is `config/`; edit it and rerun the installer when you want to reproduce the setup.

## Model architecture

The paid Go models share a normalized monthly allowance; the weekly cap is 50% of it. They are **not** independent per-model wallets. See [`docs/model-routing.md`](docs/model-routing.md) for the verified 2026-12-16 catalog values, privacy details, and cost arithmetic.

| Role | Assignment |
| --- | --- |
| Root default / `build` | `opencode-go/deepseek-v4.1-flash` root; `build` selects `#high` |
| `plan` | `opencode-go/deepseek-v4.1-flash#high` |
| `general`, `explore`, `inspector` | `opencode-go/subq-savant-1.4-free#high` |
| `search`, `summarizer`, `test-runner`, `compressor` | `opencode-go/subq-savant-1.4-free#low` |
| `reviewer`, `critic`, `architect`, `debugger`, `tester` | `opencode-go/subq-savant-1.4-free#high` |
| `wordsmith` | `opencode-go/subq-savant-1.4-free#low` |
| `quick` / paid fallback | `opencode-go/hy4-flash#none` |
| `title`, `summary`, `compaction` | `opencode-go/hy4-flash#none` |
| `free` manual primary | `opencode-go/subq-savant-1.4-free#low` |
| `escalate` / `/escalate` | `opencode-go/kimi-k3.1-pro#max` |
| Unlimited standalone profile | `opencode-go/deepseek-v4.1-flash#high` |

The root model deliberately has no variant: current OpenCode docs say the root default does not retain one. The `build` agent applies `#high` explicitly.

### Optional Sable provider

The Sable provider is preserved as a separate manual choice: select `sable/deepseek-v4.1-flash-1214-uncensored` through `/models`. Its original endpoint, environment variable, and external file-based credential reference are unchanged; the model ID and limits now match Sable's live 1214 catalog. It does not replace the Go default, and its separate pricing/privacy terms are outside the Go catalog verification in `docs/model-routing.md`.

### Focused delegation

- **`search`** performs narrow symbol/text/path searches and returns `file:line` evidence.
- **`inspector`** traces implementation and conventions without editing.
- **`summarizer`** condenses supplied non-sensitive text without tools.
- **`test-runner`** runs existing checks without editing and reports exact results.
- **`compressor`** reduces supplied output into a loss-aware handoff without tools.
- Built-in **`explore`** and **`general`** use the same verified free model with bounded steps.
- Existing reviewer, critic, debugger, tester, architect, and wordsmith customizations remain, now with explicit cheap routing and narrower instructions.

### Privacy and fallback

SubQ Savant 1.4 Free is verified at zero token price and no training, but it is **not ZDR**: requests are retained and may be reviewed for misuse. It is a limited-time, region-limited beta. Free agents therefore carry non-sensitive-only instructions.

For sensitive material, free-model unavailability, or free-tier rate limits, manually use `quick` or `build`, or set the affected agent temporarily to `opencode-go/hy4-flash#none` (`#high` when justified). Hy4 Flash is paid and ZDR. There is no silent fallback mechanism.

Automatic title/summary/compaction work uses Hy4 rather than a retained free endpoint because it can see arbitrary session content.

### Manual-only Kimi

Kimi K3.1 Pro is available only as the explicitly selected `escalate` primary or through:

```text
/escalate <the hard problem and relevant prior evidence>
```

`escalate` is not in the subagent catalog. Both a permission and a global policy deny `subagent:escalate`, preventing automatic child delegation. `/escalate` runs in the current session, so switch back to `build` afterward for routine work. No configuration routes to Kimi automatically.

## Unlimited standalone mode

Launch the isolated full-access profile with:

```bash
opencode-unlimited
```

This is intentionally a separate OpenCode process, not an agent that normal sessions can delegate to. Its global and agent-specific configurations contain only allow rules and no local hard policies, so there are no OpenCode approval prompts. This includes sudo, system files, destructive commands, and sensitive paths when requested.

The wrapper sets `OPENCODE_DISABLE_PROJECT_CONFIG=1`, preventing project-level config or instructions from reintroducing restrictions, and uses `--standalone` because the shared background service owns the normal configuration. Normal `opencode` sessions and all their guardrails remain unchanged.

**This mode is genuinely dangerous.** It grants the model the same host authority as the invoking user, and sudo may elevate that authority further. OpenCode cannot make sudo passwordless or override OS permissions, system/Console-managed policies, or authentication requirements. Use normal `opencode` for routine work and launch unlimited only when unrestricted execution is intentional.

The installer backs up any existing unlimited profile/wrapper alongside the normal backup and installs this mode by default.

## Permissions

OpenCode's base policy already allows normal reads, searches, edits, shells, compilers, tests, package managers, formatters, linters, debuggers, and local Git operations. This configuration adds exceptions rather than replacing that base with a brittle allowlist.

- **External navigation:** `external_directory` is allowed, so leaving the current directory does not itself prompt. Reads and `cd /etc` remain distinct from sensitive reads/writes.
- **External edits:** home/system locations ask unless they are recognized development, scratch, or toolchain areas. Current exceptions cover `~/Projects`, this config repo, the other existing development directories, `~/go`, `/tmp`, and selected caches/toolchains.
- **Local Git:** status, diff, log, branch, checkout/switch, add, commit, merge, rebase, stash, and fetch remain allowed. Push, destructive reset/clean/restore/history operations, force deletion, and tags ask.
- **GitHub:** ordinary inspection and issue/PR updates remain allowed. PR creation/merge, repository publication/edit/deletion, releases, arbitrary `gh api`, workflow changes, and secrets ask. Release/workflow inspection is explicitly re-allowed.
- **Privilege/system/deploy:** sudo and privilege escalation, system package/service changes, global language-package installs, deployment mutations, and production-impacting operations ask.
- **Deletion:** `rm` asks; recursive deletion against critical system paths is denied.
- **Secrets:** credential directories/files, auth files, private keys, secret environment files, and common shell attempts to access them are denied. Example env templates are explicitly readable/editable.
- **Kimi:** `subagent:escalate` is denied by both permissions and a policy that project config cannot relax.

Global `policies` harden Kimi delegation, SSH/auth access, OpenCode auth management, and selected critical recursive deletions. Policies only tighten permissions and cannot grant access.

### Enforcement limits

Shell commands execute with the host user's authority. OpenCode's scanner handles common Bash/Zsh/POSIX/PowerShell forms and extracted subcommands, but command-text inspection cannot reliably identify every obfuscated secret read, destructive action, deployment, or semantic permission bypass. Path and shell rules are guardrails, not an OS sandbox. Agent instructions prohibit evasion. Use actual OS/container isolation for untrusted work.

The same `external_directory` check covers reads and edits, so it cannot by itself allow all external reads while asking for all external edits. This setup allows the boundary and applies path-specific `edit` rules instead. Agent-specific permissions append after global rules; review custom agents before adding broad `allow` rules that could weaken a global `ask` or `deny`.

## Global working agreement

`AGENTS.md` requires source/doc inspection before claims, implementation rather than suggestion-only responses, minimal convention-preserving changes, targeted cheap delegation, real test/build/lint verification, `git status`/`git diff` review, appropriate local commits without another prompt, and accurate handoffs. It forbids automatic Kimi escalation and requires explicit approval before push, deploy, publish, tag/release, external merge, or production changes.

For substantial sessions, agents also use the Obsidian brain at `~/AI`: locate context through `Projects Map.md` and targeted project notes, then write verified durable knowledge back using the vault's existing note and linking conventions. Normal agents may edit `~/AI/` without an external-directory prompt. Private brain content must stay off retained free-model routes unless it is known to be non-sensitive.

## Customizing

- Keep machine-independent global behavior in `config/`.
- Put project-specific commands and instructions in that project's own `.opencode/` or `AGENTS.md`.
- Keep terminal themes/keybinds in `cli.json`; this repository does not manage them.
- Re-check live docs and `https://opencode.ai/inference/go/v1/models` before changing models, variants, prices, or privacy assumptions.

## License

MIT; see [LICENSE](LICENSE).
