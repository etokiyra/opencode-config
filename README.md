<div align="center">

# ⚙️ opencode-config

A portable, preconfigured **[OpenCode](https://opencode.ai)** setup for the
**OpenCode Go** subscription — agents, skills, commands, free MCP servers, and
a permission policy that only asks when it matters.

*Clone it, run one script, and OpenCode comes out ready to work.*

![license](https://img.shields.io/badge/license-MIT-4c9ee8?style=flat-square)
![bash](https://img.shields.io/badge/uses-bash%20%2B%20tar-121011?style=flat-square&logo=gnu-bash&logoColor=white)
![target](https://img.shields.io/badge/opencode-v2.2.x-5963fc?style=flat-square)
![provider](https://img.shields.io/badge/provider-OpenCode%20Go-90b99f?style=flat-square)

</div>

---

## ✦ Quick start

```bash
git clone git@github.com:<you>/opencode-config.git
cd opencode-config

./install.sh                        # global config + MCP layer for ~/Projects
./install.sh ~/some-other-projects  # …or point the MCP layer wherever you like
```

One-time, after installing:

```text
/connect   → OpenCode Go → paste your API key
/mcps      → github → sign in (optional, ships disabled)
```

**Safety net:** anything already in `~/.config/opencode` is copied to
`~/.config/opencode.backup-<timestamp>` first, and one `mv` puts it back.
The script is idempotent — rerun it any time after pulling updates. TUI
settings (`cli.json`) and your authentication are never touched.

## ✦ What gets installed

| Destination | Contents |
| --- | --- |
| `~/.config/opencode/opencode.jsonc` | Go-plan model assignments, permissions, agent overrides, MCP servers |
| `~/.config/opencode/agents/` | 9 agents — `quick`, `deep`, `free`, `reviewer`, `critic`, `tester`, `debugger`, `wordsmith`, `architect` |
| `~/.config/opencode/commands/` | `/review` · `/commit` · `/issue <n>` · `/design` |
| `~/.config/opencode/skills/` | `debugging` · `commits` · `tests` · `release` |
| `<workspace>/opencode.jsonc` | The workspace MCP layer — see [*Why the layer exists*](#-why-the-workspace-mcp-layer-exists) |

Everything reloads without restarting OpenCode: edit a file in
`~/.config/opencode/` and it applies immediately (or run `/reload`).

## ⚡ Model strategy — quality per allowance dollar

Go gives **each model its own monthly dollar allowance**; the 5-hour and weekly
caps are slices of that model's allowance (20% / 50% / 100%), not a single
shared pool. The goal is therefore “put each task on the strongest model whose
allowance you can afford to spend.” The config follows four rules:

1. **Housekeeping on the cheapest model.** Titles and summaries use
   MiMo-V2.6-Flash ($0.14/$0.28, $60 allowance).
2. **Daily coding on the volume king.** DeepSeek V4.1 Flash (`#high`) is the
   default driver: $100 allowance, `$0.003`/1M cached read, 1M context, ZDR, and
   strong agentic coding. Agent sessions are ~98% cached input, so its 10x
   cheaper cache dominates the bill.
3. **Repeatable heavy work on high-allowance workhorses.** DeepSeek V4.1 Flash
   ($100), Kimi K2.7 Code ($60), and GLM-5.2 ($60) absorb the work that would
   otherwise drain a premium cap.
4. **Premium reasoning is spread across different caps.** Deep work, design,
   and adversarial review sit on *different* models — Kimi K3.1 Pro ($15),
   Qwen3.8 Max ($15), and Gemini 4 Argon ($30) — so no single $15 allowance is
   the bottleneck.

| Role | Model | Allowance | Rationale |
| --- | --- | --- | --- |
| **Daily driver** | `deepseek-v4.1-flash#high` | $100 | `$0.003` cache read; 1M context; ZDR; strong agentic coding |
| Titles · summaries | `mimo-v2.6-flash` | $60 | Cheapest model — constant housekeeping is ~free |
| General · tester · debugger · compaction | `deepseek-v4.1-flash#high` | $100 | Same volume king; one large allowance for iterative work |
| Code exploration | `glm-5.3-flash` | $60 | Stronger search/read quality; uses a separate allowance |
| Planning | `glm-5.2#high` | $60 | Flagship long-horizon repo reasoning without a premium cap |
| Code review | `kimi-k2.7-code` | $60 | Coding specialist tuned for long-horizon repo work |
| Documentation | `minimax-m3.1-flash` | $20 | Competent prose; cheap and rarely invoked |
| Deep work | `kimi-k3.1-pro#max` | $15 | Strongest reasoning; deliberately rationed |
| Architecture | `qwen3.8-max#xhigh` | $15 | 2.4T flagship for design and tradeoff analysis |
| Adversarial review | `gemini-4-argon#high` | $30 | Independent model family; ZDR; catches different blind spots |
| Free unlimited | `beam-free` | Unlimited | When a cap is hit — `/models` to switch (30-day retention) |

**Why not GLM-5.3-Flash as the main?** It is slightly stronger on some agentic
benchmarks and has a $60 allowance, but its cached-read price is `$0.03`/1M —
10x DeepSeek's. At ~98% cached input that difference dominates. Keep it as the
quality fallback and exploration model.

**Deliberately excluded:** Muse Spark and Iceman Contributor train on request
data. Claude Haiku 5.5 and GPT-6 Luna are cheap but $15-capped and retain
requests for 30 days; neither is clearly better than the default for agentic
coding, and Luna is much slower. Grok 4.7 and Kimi K3 are strong but burn their
$15 cap too fast relative to K3.1 Pro.

**When a cap runs out:** fall back to `deepseek-v4.1-flash#high` (large
allowance), or switch to `glm-5.3-flash` if the DeepSeek allowance itself is
spent. Use `beam-free` only for work that can leave the machine. Full pricing,
retention, and the re-optimization checklist live in
[`docs/model-routing.md`](docs/model-routing.md).

## 🤖 The agent roster

Three layers of firepower, switched in the TUI or invoked by name:

**Primary agents** (pick with Tab / the agent picker)

| Agent | Model | Use for |
| --- | --- | --- |
| `build` *(default)* | session model (`deepseek-v4.1-flash#high`) | everyday work |
| `plan` | `glm-5.2#high` | pre-implementation planning mode |
| `quick` | `mimo-v2.6-flash` | small tasks, zero ceremony |
| `deep` | `kimi-k3.1-pro#max` | mystery bugs, gnarly refactors |
| `free` | `beam-free` | throwaway experiments at literal $0 |

**Subagents** (launched on demand)

| Agent | Model | Use for |
| --- | --- | --- |
| `reviewer` | `kimi-k2.7-code` | severity-ordered change review (read-only) |
| `critic` | `gemini-4-argon#high` | adversarial pre-merge attacks on plans and diffs |
| `tester` | `deepseek-v4.1-flash#high` | conventions-first, runner-verified test writing |
| `debugger` | `deepseek-v4.1-flash#high` | root-cause investigation without editing source |
| `wordsmith` | `minimax-m3.1-flash` | docs-only edits (denied from touching source) |
| `architect` | `qwen3.8-max#xhigh` | researches the repo, writes options + tradeoffs |

**Maintenance** (hidden, runs constantly)

`title` and `summary` on `mimo-v2.6-flash`, `compaction` on
`deepseek-v4.1-flash#high` — so housekeeping never burns premium allowance.

**Cost guardrails:** every subagent has a `steps` cap (review 15, critic 15,
wordsmith 20, explore 20, architect 25, tester 30, debugger 30, general 60). On
the final step OpenCode forces a summary, which stops runaway tool loops before
they turn into a surprise bill. Read-only agents also get free shell access to
inspection commands (`git diff`, `rg`, `find`, `sed -n`, …) while mutations
still ask.

## 🔒 Permission philosophy

**Permissive by default.** Agents work freely and interruptions are reserved
for what can actually escape or destroy:

| Category | Rules | Effect |
| --- | --- | --- |
| Publishing | `git commit` · `git push` · `git tag` · `gh pr create`/`merge`/`close` · `gh release` | ask |
| History destroys | `git reset --hard` · `git clean -f` · `git filter-branch` | ask |
| Outside the workspace | writing/editing beyond the project — **except** scratch/toolchain zones: `/tmp/*`, `~/.opencode`, `~/.local/share/opencode`, `~/.cache`, `~/.cargo`, `~/go` | ask (zones ↑ are free) |
| Secrets & OS | `sudo`, `~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.kube`, `/etc/shadow`, `/etc/sudoers`, token/credential files, OpenCode's `auth.json` | **deny** |
| Local network | `webfetch` to `localhost` / `127.0.0.1` | **deny** |

Secrets are never *asked about* — they are hard-denied outright.

## 🌐 Why the workspace MCP layer exists

In OpenCode v2.2.x, a project-level config file **replaces** the global `mcp`
map instead of merging it — servers configured only globally vanish inside any
project that has its own config. The workaround is to define the servers in a
workspace-level `opencode.jsonc` *above* your project directories, which every
project then inherits. `install.sh` writes that layer for you (and refuses to
overwrite a workspace config you already have, telling you which block to add).

Included free servers:

| Server | Purpose | Auth |
| --- | --- | --- |
| `context7` | Up-to-date library & framework docs | none |
| `deepwiki` | Q&A over a deep index of public GitHub repos | none |
| `github` | Official GitHub tools (issues, PRs, code search) | sign in once via `/mcps` |

## ✏️ Customizing

- **This repo** is the canonical source: edit `config/*`, then rerun
  `./install.sh` to re-apply.
- **Per-project tuning** (project commands like `/ci` or `/preview`) belongs in
  each project's own `.opencode/` directory, not here — OpenCode discovers and
  merges those automatically.
- **cli.json** (themes, keybinds) is TUI territory and intentionally left out.

## 📄 License

Released under the [MIT License](LICENSE) — use, modify, sell, and redistribute
freely; the only requirement is keeping the copyright notice and permission
text with copies.
