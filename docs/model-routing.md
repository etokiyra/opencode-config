# Model routing on OpenCode Go

Verified on **2026-12-16** against:

- <https://opencode.ai/docs/console/go/>
- <https://opencode.ai/docs/console/api/models/>
- <https://opencode.ai/inference/go/v1/models>

The catalog changes over time. Re-check those sources before changing assignments.

## Allowance model

Paid Go models share one normalized allowance. The 5-hour window is 20% of the monthly allowance, the weekly window is 50% (reset Monday at 00:00 UTC), and the monthly window resets with the billing cycle. Switching paid models does not create independent pools.

Each model has a `go.monthly_usage.go` value. Usage on that model is normalized by that value:

```text
monthly allowance consumed = request cost / model monthly_usage.go
weekly allowance consumed  = 2 × monthly allowance consumed
```

For example, $1.50 of usage on a model with a $15 monthly value consumes 10% of the monthly allowance. The same normalization applies to the shared weekly and 5-hour windows.

## Verified models used here

Prices are USD per 1M tokens. “Monthly value” is `go.monthly_usage.go`, not a separate wallet.

| Model | Input | Output | Cached read | Monthly value | Privacy |
| --- | ---: | ---: | ---: | ---: | --- |
| `deepseek-v4.1-flash` (1214) | $0.15 | $0.60 | $0.003 | $100 | No training; ZDR* |
| `hy4-flash` | $0.07 | $0.281 | $0.003 | $100 | No training; 0-day retention |
| `kimi-k3.1-pro` | $2.00 | $10.00 | $0.20 | $60 | No training; 0-day retention |
| `subq-savant-1.4-free` | $0 | $0 | $0 | `null` (free) | No training; **not ZDR** |

The Go selector `opencode-go/deepseek-v4.1-flash` now resolves to canonical model `deepseek/deepseek-v4.1-flash-1214` (released December 14, 2026). The selector and `#high` variant are unchanged; the 1017 release is no longer the resolved default.

\* DeepSeek's current ZDR agreement is documented through December 31, 2026. Global regions must be enabled where required. DeepSeek has a 2× price multiplier on weekdays during 01:00–04:00 and 06:00–10:00 UTC.

SubQ Savant 1.4 Free is a limited-time beta with tool calling and `low`, `high`, and `max` reasoning variants. Its provider does not train on prompts/completions, but requests are retained and may be reviewed for misuse. It is region-limited and may have separate free-tier limits. It is therefore restricted to non-sensitive delegated work, not treated as a privacy boundary.

## Assignments

| Role | Model | Reason |
| --- | --- | --- |
| Root default / `build` / `plan` | `deepseek-v4.1-flash#high` | Main engineering model; verified `high` variant, 1M context, low cached-read cost, $100 normalization |
| `general`, `explore`, `inspector` | `subq-savant-1.4-free#high` | Free long-context exploration and codebase inspection |
| `search`, `summarizer`, `test-runner`, `compressor` | `subq-savant-1.4-free#low` | Bounded routine work with minimal reasoning |
| `reviewer`, `critic`, `architect`, `debugger`, `tester` | `subq-savant-1.4-free#high` | Free focused subagents with explicit scope and step caps |
| `wordsmith` | `subq-savant-1.4-free#low` | Documentation-only prompt and bounded scope |
| `free` primary | `subq-savant-1.4-free#low` | Manual non-sensitive free session |
| `quick` primary / paid fallback | `hy4-flash#none` | Cheapest verified paid ZDR chat option used here; `none` avoids reasoning overhead |
| `title`, `summary`, `compaction` | `hy4-flash#none` | Automatic maintenance may see sensitive sessions, so it stays on paid ZDR rather than retained free inference |
| `escalate` / `/escalate` | `kimi-k3.1-pro#max` | Manual-only premium escalation; `subagent:escalate` is denied by permission and policy |

There is no automatic fallback or model router. If SubQ is unavailable, region-blocked, rate-limited, or unsuitable for sensitive material, manually use `quick`/`build`, or temporarily set the relevant agent to `opencode-go/hy4-flash#none` (or `#high` when more reasoning is justified). No fallback ever selects Kimi automatically.

## Illustrative per-agent cost

For a comparable single model call with **1M uncached input tokens + 0.1M output tokens**:

| Assignment | Token cost | Monthly allowance | Weekly allowance |
| --- | ---: | ---: | ---: |
| Free SubQ subagents / `free` | $0 | 0% paid allowance | 0% paid allowance |
| Hy4 `quick` and maintenance | $0.0981 | 0.0981% | 0.1962% |
| DeepSeek `build`/`plan`, off-peak | $0.21 | 0.21% | 0.42% |
| DeepSeek `build`/`plan`, peak | $0.42 | 0.42% | 0.84% |
| Kimi manual `escalate` | $3.00 | 5.00% | 10.00% |

These are arithmetic examples, not measured session costs or request estimates. Real agents make multiple calls, cached input changes the input charge, reasoning can increase output tokens, and tool/context sizes vary. Check actual usage in Console rather than inferring it from step counts.

## Guardrails

- Root `model` has no `#high`, because current docs say the root catalog default does not retain a variant. `build` and `plan` select `#high` explicitly.
- Every focused subagent has a `steps` cap; the final step forces a text summary.
- Search/exploration instructions require targeted reads and exclude generated/binary/vendor bulk.
- Summarizer and compressor have all tools denied; test-runner cannot edit files; review/inspection agents are read-only.
- Free agents carry explicit non-ZDR instructions. Automatic maintenance uses ZDR Hy4.
- Kimi is primary-only, requires `/escalate` or explicit agent selection, and cannot be launched through the subagent tool.
