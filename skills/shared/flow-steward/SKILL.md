---
name: flow-steward
description: >-
  Mandatory loop retrospective after every discovery, develop, or develop-full
  finish or stop. Evaluates the run and applies one small durable improvement
  (tokens, skills/agents, permissions, integrations, or flow clarity) so the
  next loop is cheaper, clearer, and safer.
---

# Flow steward (loop retrospective)

Run in the **parent agent** after `discovery`, `develop`, or `develop-full`
reaches an outcome (success **or** stop). Do not spawn a subagent. Do not
notify. This is the continuous-improvement gate for every delivery loop — not
optional wrap-up prose.

## Mandatory retrospective (every run)

End the parent reply with a short **Loop retro** (max ~12 lines) and ledger it
with `flow-steward.sh retro` (required — not `record` alone). Cover every lens
below; use `—` only when that lens had nothing actionable.

| Lens | Ask (aim: improve the next loop) |
| --- | --- |
| **Outcome** | What finished / where it stopped (issue ids, PR, gate). |
| **Tokens / cost** | Extra catalog reads, needless subagents, repeated scans, oversized context? Name one cut for next time. |
| **Skills / agents** | Wrong skill, stub to deepen, agent prompt contradiction, missing router hint, dual-home drift? Patch the skill/agent text when that is the highest leverage. |
| **Permissions** | Repeated approvals, sandbox blocks, secrets handled poorly? Prefer one durable allowlist / skill note over asking again. |
| **Integrations** | Jira / gh / Telegram / MCP / Grok / CI: flake, wrong ID, missing config, brittle contract? Prefer a one-line contract fix. |
| **Best practice** | One concrete practice to keep (gate order, battle card, metrics-record, delivery-route, fail-closed CI, …). |

Then execute the steps below. The retro must either **apply one durable fix** or
**record why nothing changed** — evaluation without a ledger entry is incomplete.

## Steps

1. `bash ~/.codex/flow/scripts/flow-steward.sh lessons --flow <flow>`
2. If this run's class already has a `fix` or `blocked` line, apply that fix
   only when the target file still lacks it. Do not invent a second fix. Then
   `retro` and stop.
3. A new edit is allowed only when this run exposed a **repeatable** defect or
   waste, for example:
   - wrong path / skipped gate / double notification / ambiguous step
   - instruction that forced re-reading catalogs, agents, or unrelated skills
   - token waste (broad greps, extra Tasks, missing `delivery-route` / preflight)
   - skill or agent text that contradicts runtime / steward / permissions
   - permission friction that a one-line skill or docs note would remove
   - integration footgun (Jira field shape, gh ID local vs remote, notify creds,
     CI missing a required pip/apt dep for a `--core` suite)
4. **One durable edit only** (pick the highest-leverage lens):
   - Prefer `~/.codex/flow/command-skills/<flow>/SKILL.md` (at most **12** added
     lines, or a deletion). Do not restyle the whole file.
   - If the defect is clearly in a **shared skill or agent** used by the loop
     (e.g. `skills/shared/flow-steward`, `create-pr.sh` docs in a command skill,
     reviewer agent denial text), you may patch **that one file** instead — still
     one edit, still ≤12 lines.
   - Do **not** edit `opencode.json`, vendor skills, unrelated flows, or
     secrets. Do not expand scope into product features.
5. Ledger with **`retro`** (includes `record` + structured lenses under
   `.local/steward/retros/`):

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

- Load whole agent or skill catalogs (one path: `flow-resolve.py`).
- Send Telegram or OpenWA from this skill.
- Lengthen a flow to "be safer" without removing repeated failure or waste.
- Skip the retro because the run "looked fine" — still `lessons` + `retro`.
- Use bare `record` as a substitute for `retro` on discovery/develop/develop-full.
