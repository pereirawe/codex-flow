---
name: flow-steward
description: >-
  Mandatory loop retrospective after every discovery, develop, or develop-full
  finish or stop. Ledgers feedback in ~/.codex/flow/.local/steward/ and may
  apply one small durable fix. Do not dump a Loop retro block into the product
  project chat.
---

# Flow steward (loop retrospective)

Run in the **parent agent** after `discovery`, `develop`, or `develop-full`
reaches an outcome (success **or** stop). Do not spawn a subagent. Do not
notify. Continuous improvement for the **global flow** (`~/.codex/flow`), not
product-chat prose.

## Quiet in the product chat

| Situation | Product project reply | Ledger under `~/.codex/flow/.local/steward/` |
| --- | --- | --- |
| Clean `ok` (no durable fix) | Loop result only (issues, PR, next step). **No** “Loop retro” section | `lessons` + `retro` required |
| `fix` / `fail` / `blocked` / gate stop | Loop result + optional one line “flow note recorded” | `retro` + markdown artifact; prefer patching flow skills/scripts |

**Never** end the product conversation with a multi-lens “Loop retro” table.
Durable fixes belong in `~/.codex/flow` (≤12 lines in one file).

## Lenses (ledger via `retro` flags)

| Lens | Ask |
| --- | --- |
| **Outcome** | What finished / where it stopped (issue ids, PR, gate). |
| **Tokens / cost** | Extra catalog reads, needless subagents, repeated scans? |
| **Skills / agents** | Wrong skill, contradiction, missing router hint? |
| **Permissions** | Repeated approvals, sandbox blocks? |
| **Integrations** | Jira / gh / Telegram / MCP / CI footguns? |
| **Best practice** | One practice to keep (gates, metrics-span, delivery-route, …). |

## Steps

1. `bash ~/.codex/flow/scripts/flow-steward.sh lessons --flow <flow>`
2. If this run's class already has a `fix` or `blocked` line, apply that fix
   only when the target file still lacks it. Do not invent a second fix. Then
   `retro` and stop.
3. A new edit is allowed only when this run exposed a **repeatable** defect or
   waste (wrong path, skipped gate, token waste, skill contradiction, CI dep).
4. **One durable edit only** (pick the highest-leverage lens):
   - Prefer `~/.codex/flow/command-skills/<flow>/SKILL.md` (at most **12** added
     lines, or a deletion). Do not restyle the whole file.
   - Or one shared skill/script used by the loop — still ≤12 lines.
   - Do **not** edit `opencode.json`, vendor skills, unrelated flows, or secrets.
5. Ledger with **`retro`** (not bare `record`):

```bash
bash ~/.codex/flow/scripts/flow-steward.sh retro \
  --flow <flow> --step <step> --result ok|fail|fix|blocked \
  --class <short-class> --note "<lens=…; what changed or why nothing changed>" \
  --tokens "<cut|—>" --skills "<fix|—>" --perms "<fix|—>" \
  --integrations "<fix|—>" --practice "<keep|—>"
```

Use `ok` when nothing in the flow should change. Use `fix` after a patch.
Use `blocked` when the same class already has two fixes. Use `fail` for a
product or environment error that is not a flow defect.

## Do not

- Dump “Loop retro” lenses into the product chat reply.
- Load whole agent or skill catalogs (one path: `flow-resolve.py`).
- Send Telegram or OpenWA from this skill.
- Lengthen a flow to "be safer" without removing repeated failure or waste.
- Skip `lessons` + `retro` because the run "looked fine".
- Use bare `record` as a substitute for `retro` on discovery/develop/develop-full.
