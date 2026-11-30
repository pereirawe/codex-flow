---
name: flow-steward
description: >-
  Mandatory loop retrospective after discovery, develop, or develop-full finishes
  or stops. Applies one small durable improvement (tokens, skills/agents,
  permissions, integrations, or flow clarity) so the next run is cheaper or safer.
---

# Flow steward (loop retrospective)

Run in the **parent agent** after `discovery`, `develop`, or `develop-full`
reaches an outcome (success **or** stop). Do not spawn a subagent. Do not
notify. This is the continuous-improvement gate for every delivery loop.

## Mandatory retrospective (every run)

Produce a short **Loop retro** (max ~12 lines in the parent reply / ledger note)
covering these lenses. Skip empty lenses with `—`.

| Lens | Ask |
| --- | --- |
| **Outcome** | What finished / where it stopped (issue ids, PR, gate). |
| **Tokens / cost** | Extra catalog reads, needless subagents, repeated file scans, oversized context? What to cut next time? |
| **Skills / agents** | Wrong skill, stub that should deepen, agent prompt contradiction, missing router hint? |
| **Permissions** | Repeated approval prompts, sandbox blocks, secrets handled poorly? Prefer durable allowlist / skill text over asking again. |
| **Integrations** | Jira / gh / Telegram / MCP / Grok bots: flake, wrong ID, missing config, dual-home skill drift? |
| **Best practice** | One concrete practice to keep (gate order, battle card, metrics-record, delivery-route, …). |

Then execute the steps below. The retro is not optional theater — it must either
**apply one durable fix** or **record why nothing changed**.

## Steps

1. `bash ~/.codex/flow/scripts/flow-steward.sh lessons --flow <flow>`
2. If this run's class already has a `fix` or `blocked` line, apply that fix
   only when the target file still lacks it. Do not invent a second fix. Then
   `record` and stop.
3. A new edit is allowed only when this run exposed a **repeatable** defect or
   waste, for example:
   - wrong path / skipped gate / double notification / ambiguous step
   - instruction that forced re-reading catalogs, agents, or unrelated skills
   - token waste (broad greps, extra Tasks, missing `delivery-route` / preflight)
   - skill or agent text that contradicts runtime / steward / permissions
   - permission friction that a one-line skill or docs note would remove
   - integration footgun (Jira field shape, gh ID local vs remote, notify creds)
4. **One durable edit only** (pick the highest-leverage lens):
   - Prefer `~/.codex/flow/command-skills/<flow>/SKILL.md` (at most **12** added
     lines, or a deletion). Do not restyle the whole file.
   - If the defect is clearly in a **shared skill or agent** used by the loop
     (e.g. `skills/shared/flow-steward`, `create-pr.sh` docs in a command skill,
     reviewer agent denial text), you may patch **that one file** instead — still
     one edit, still ≤12 lines.
   - Do **not** edit `opencode.json`, vendor skills, unrelated flows, or
     secrets. Do not expand scope into product features.
5. Record (include the retro summary compressed into `--note`):

```bash
bash ~/.codex/flow/scripts/flow-steward.sh record \
  --flow <flow> --step <step> --result ok|fail|fix|blocked \
  --class <short-class> --note "<lens=…; what changed or why nothing changed>"
```

Optional structured artifact (fail-soft):

```bash
bash ~/.codex/flow/scripts/flow-steward.sh retro \
  --flow <flow> --step <step> --result ok|fail|fix|blocked \
  --class <short-class> --note "<same>" \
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
- Skip the retro because the run "looked fine" — still `lessons` + `record`.
