# Model routing on OpenCode Go

Reference for the assignments in `config/opencode.jsonc` and `config/agents/`.
Prices and allowances are the **Go plan** values published at
<https://opencode.ai/v2/docs/console/go> and captured on **2026-11-02**. The
lineup changes often — re-check the source before re-optimizing.

## The key idea

Go charges each model against its **own monthly dollar allowance**. The
5-hour and weekly caps are **slices of that model's monthly allowance** (20% and
50%), not a separate shared pool — so a $100 model gives $20 per 5 hours and $50
per week. A model with a large allowance and cheap tokens can absorb far more
work than a $15 premium model, even when its sticker price is higher. Route by
*quality per allowance dollar*, not by the cheapest headline token price.

Second rule: **spread premium work across different caps.** Four roles on one
$15 model share one $15 budget. The same four roles on four different premium
models get four separate budgets and better family diversity.

Third rule: **cached input dominates agentic bills.** Long coding sessions are
usually ~95–99% cached input. A `$0.003`/1M cached-read price (DeepSeek V4.1
Flash) is 10x cheaper than `$0.03`/1M (GLM-5.3-Flash) on the same session, which
is why the default driver is DeepSeek.

## Prices and allowances

All prices are USD per 1M tokens. “Allowance” is the Go-plan monthly limit for
that model. Request estimates are the official typical-agent estimates.

| Model | Input | Output | Cached read | Allowance | ≈ req/mo | Retention | Used for |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| GLM-5.3-Flash | 0.15 | 0.50 | 0.03 | $60 | 31,580 | 0 days | Explore, quality fallback |
| GLM-5.3 | 1.40 | 4.40 | 0.26 | $15 | 1,080 | 0 days | — |
| GLM-5.2 | 1.40 | 4.40 | 0.26 | $60 | 4,300 | 0 days | Planning |
| Kimi K3.1 Pro | 2.00 | 10.00 | 0.20 | $15 | 735 | 0 days | Deep work |
| Kimi K3 | 3.00 | 15.00 | 0.30 | $15 | 490 | 0 days | — |
| Kimi K2.7 Code | 0.95 | 4.00 | 0.19 | $60 | 6,750 | 0 days | Review |
| MiniMax M3.1 Flash | 0.15 | 0.60 | 0.015 | $20 | 19,380 | 0 days | Documentation |
| MiniMax M3 | 0.30 | 1.20 | 0.06 | $60 | 16,000 | 0 days | — |
| MiMo-V2.6-Flash | 0.14 | 0.28 | 0.0028 | $60 | 150,400 | 0 days | Titles, summaries |
| MiMo-V2.6-Pro | 0.435 | 0.87 | 0.0036 | $15 | 16,300 | 0 days | — |
| DeepSeek V4.1 Flash (off-peak) | 0.15 | 0.60 | 0.003 | $100 | 216,670 | 0 days* | Default, general, tester, debugger, compaction |
| DeepSeek V4.1 Flash (peak) | 0.30 | 1.20 | 0.006 | $100 | — | 0 days* | (2× during UTC peak) |
| DeepSeek V4 Pro (off-peak) | 0.66 | 1.98 | 0.022 | $15 | 5,200 | 0 days* | — |
| Qwen3.8 Max | 2.00 | 6.00 | 0.25 | $15 | 810 | 0 days | Architecture |
| Qwen3.8 Flash | 0.15 | 0.47 | 0.016 | $30 | 27,000 | 0 days | — |
| Gemini 4 Argon | 2.00 | 10.00 | 0.10 | $30 | 2,120 | 0 days | Adversarial review |
| Grok 4.7 | 2.00 | 6.00 | 0.50 | $15 | 845 | 30 days | — |
| GPT 6 Luna | 0.10 | 0.50 | 0.01 | $15 | 21,130 | 30 days | — |
| Claude Haiku 5.5 | 0.10 | 0.50 | 0.01 | $15 | 19,230 | 30 days | — |
| Beam Free | 0 | 0 | 0 | Unlimited | Unlimited | 30 days | Throwaway / free agent |
| Iceman Contributor Free | 0 | 0 | 0 | Unlimited | Unlimited | **trains** | Excluded |
| Muse Spark 1.3 / 1.2 | 0.10 | 0.20 | 0.002 | $60 | 226,600 | **trains** | Excluded |

\* DeepSeek models need **Global** enabled under Settings › Privacy to be
available in all regions. Peak hours are 01:00–04:00 and 06:00–10:00 UTC,
Monday–Friday; usage outside those windows (and all weekend) is off-peak.

Notes:
- **Gemini 4 Argon** is 50% off through 2026-11-30. After that the token price
  doubles, so the same `$30` allowance buys roughly half the requests.
- **Beam Free** is free for a limited time and may disappear from regions.
- **Claude Haiku 5.5 / GPT Luna** are useful cheap models, but they are
  $15-capped and retain requests for 30 days. The config prefers ZDR models
  with larger allowances.

## Routing decisions

| Role | Model | Why this model, not the obvious alternative |
| --- | --- | --- |
| Default / build | DeepSeek V4.1 Flash `#high` | Volume king: $100 allowance, `$0.003`/1M cached read, 1M context, ZDR, strong agentic coding. Agent sessions are ~98% cached input, so the 10x cache discount dominates. GLM-5.3-Flash is only slightly stronger on some benches but costs 10x more per cached token. |
| Quality fallback | GLM-5.3-Flash | Stronger on some agentic benchmarks and has a separate $60 allowance. Use it if DeepSeek's allowance is spent or you want a different family. |
| Titles, summaries | MiMo-V2.6-Flash | Cheapest tokens and 150k requests/month. Quality is irrelevant here. |
| Compaction | DeepSeek V4.1 Flash `#high` | 1M context, reasoning, $100 allowance. Compaction must not compete with coding models for budget. |
| Explore | GLM-5.3-Flash | Explore is input-heavy; DeepSeek would be cheaper on cache, but GLM is stronger at finding the right code and uses a separate $60 allowance, keeping the main $100 allowance for coding. |
| Plan | GLM-5.2 `#high` | A $60-allowance flagship built for long-horizon repo work. Strong planning without spending a $15 cap. |
| General subagent | DeepSeek V4.1 Flash `#high` | Multi-step research and execution on the $100 allowance. |
| Reviewer | Kimi K2.7 Code | Coding specialist with “less overthinking” behavior and a $60 allowance; strong on long-horizon repo review. |
| Tester | DeepSeek V4.1 Flash `#high` | Test writing is iterative and tool-heavy; the $100 allowance matters more than the last point of reasoning. |
| Debugger | DeepSeek V4.1 Flash `#high` | Root-cause investigation is read-heavy and iterative; run it on the $100 allowance instead of spending the premium `deep` cap. |
| Wordsmith | MiniMax M3.1 Flash | Competent prose, $20 allowance, rarely invoked. Docs do not need a premium reasoning model. |
| Deep work | Kimi K3.1 Pro `#max` | Strongest reasoning in the lineup. Rationed to $15 — use it for problems that actually need it. |
| Architect | Qwen3.8 Max `#xhigh` | 2.4T flagship for design/tradeoff work; uses a separate $15 cap from deep work. |
| Critic | Gemini 4 Argon `#high` | Independent model family from the Kimi/Qwen authors, ZDR, strong software-engineering reasoning. A different family catches different blind spots. |
| Free | Beam Free | Literal $0 for throwaway work. Never send secrets: 30-day retention. |

## Cost guardrails in the config

- **`steps` caps** stop runaway tool loops and force a summary: review 15,
  critic 15, explore 20, wordsmith 20, architect 25, tester 30, debugger 30,
  general 60, plan 50.
- **Read-only agents** (reviewer, critic, architect, wordsmith) can run
  inspection commands without a prompt (`git diff`, `rg`, `find`, `sed -n`,
  `head`, `tail`, `wc`, `ls`, `tree`, `file`) but anything mutating still asks.
- **Documentation agent** can only edit `*.md` and `docs/**`.
- **Premium models are single-role**: each $15/$30 cap has exactly one owner, so
  a busy role cannot starve the others.

## Re-optimizing when the lineup changes

1. Pull the current table from <https://opencode.ai/v2/docs/console/go>.
2. Fetch machine-readable metadata (context, reasoning efforts, prices):
   `curl -s https://opencode.ai/inference/go/v1/models`.
3. For each role, compare **quality × allowance**, not raw token price. Prefer a
   model with a large allowance unless the role genuinely needs frontier
   reasoning.
4. Keep premium roles on **different model families** so their caps do not
   collide.
5. Exclude any model whose privacy row says **trains on request data**.
6. Update `config/opencode.jsonc`, the agent frontmatter, this table, and the
   README roster together, then run `./install.sh`.
