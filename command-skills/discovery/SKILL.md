---
name: discovery
description: Refine an idea or existing issue into a canonical, linted local issue.
  Use for discovery before delivery.
---

## Codex runtime contract

This workflow was migrated to Codex. Read `~/.codex/flow/docs/runtime.md`
before its first use. Resolve scripts from `~/.codex/flow/scripts/` and run
them with CWD set to the intended project. Read the project's root AGENTS.md,
then `.codex/AGENTS.md` and relevant local context. Project definitions take
precedence over global definitions with the same legacy identifier.

Legacy `Task(role)` means a Codex subagent using the role in the agent catalog;
if that role cannot be selected natively, read its instructions and include
them in the subagent task. Never run OpenCode. Legacy read/glob/grep/skill
names mean the equivalent available Codex file/search/skill tools. Read a
referenced skill by resolving its legacy name in `catalog/skills.json`.
Shell snippets using OpenCode's !`...` notation are examples, not executable
directives: run the corresponding reviewed command with native shell tools.

Inherit Codex permissions and model settings. Old permission YAML is source
metadata, not an enforcement mechanism. Stop on failed gates; never claim
unperformed tests/reviews passed. Only send external notifications/comments
when the user explicitly invokes a workflow that includes them or separately
authorizes them. Mere migration, file reading, or implicit skill selection
does not authorize sending. Do not hide approval rejections from the user.

## $discovery [proposal | id]

Transform a raw idea or existing issue id into a tracked, typed, linted issue.
Discovery is the ONLY phase with user interaction — put business context in the
argument; do not prompt mid-flow.

### Arguments

```
$discovery "Add CSV export to reports screen"
$discovery 12
$discovery "Bug: login fails when token expires"
```

### Flow

1. **Resolve `known_issues.md`** (project `.codex/` first, global fallback).
2. **Classify** via script (do not invent the loop):

```bash
printf '%s' "<proposal or existing issue text>" \
  | bash ~/.codex/flow/scripts/discovery-route.sh --text -
```

Metrics: read `~/.codex/flow/skills/shared/flow-metrics/SKILL.md`. Set
`FLOW_METRICS_BATCH` once. `$discovery <id>` → use that id (never 0). New
proposal → `metrics-span begin/end` with `--issue 0 --step route --batch …`,
then `refine`/`complete` with the real id + same batch.

```bash
export FLOW_METRICS_BATCH="${FLOW_METRICS_BATCH:-$(date -u +%Y%m%dT%H%M%SZ)-$$}"
SPAN=$(bash ~/.codex/flow/scripts/metrics-span.sh begin \
  --flow discovery --issue "${ID:-0}" --step route --batch "$FLOW_METRICS_BATCH")
# ... discovery-route.sh ...
bash ~/.codex/flow/scripts/metrics-span.sh end --span "$SPAN" --result ok
```

3. **Follow the JSON**:
   - `agents: []` (`chore` or `feat-lean`): in **this** agent, fill fields from the
     proposal + `defaults`, including a short `- Work plan:` (3–8 steps with
     `→` outcomes from rules/Tests/Suggested fix), run `scripts/append-issue.sh`
     (supports `--work-plan`) then `scripts/issue-lint.sh --strict <id>`.
     **No** `Task(development/discovery)` and **no** PO/TL Tasks. If lint FAIL →
     escalate: re-run router is not enough; invoke the agents that `feat-full`
     would need (PO and/or TL) and fix — never leave a weak `ready`.
   - `agents` non-empty: invoke **only** those roles (in order), each via
     `Task(<role>)` with the proposal + router JSON. Prefer not wrapping in
     `Task(development/discovery)` when the list is already explicit. Then
     `append-issue.sh` + `issue-lint.sh --strict` (Work plan still required for
     ready feat/bug — warn if missing).
     `--reviewers` MUST be `<n> (profiles)` e.g. `4 (security, architecture,
     frontend, performance)` — comma-only lists fail `issue-lint`.
4. **Verify** lint PASS. On FAIL, report gaps; do not mark ready.
5. **Notify** once via `flow-notify.sh` (auto-prefixes `🔹 [project]`):

```bash
bash ~/.codex/flow/scripts/flow-notify.sh \
  --flow discovery --issue "<id>" \
  --title "✅ Discovery ready" \
  "Issue #<id> ready — <one-line summary; hours; next: develop|develop-full>"
```

6. **Metrics** after refine/append — span `complete` (or `fail`) with real id +
   batch; `--agents product-owner,tech-lead` or `parent`. Direct
   `metrics-record.sh` still valid.

7. **Steward (mandatory, quiet)**: read
   `~/.codex/flow/skills/shared/flow-steward/SKILL.md`. Always
   `flow-steward.sh lessons` + `retro` (ledger under `~/.codex/flow/.local/steward/`).
   **Do not** paste a Loop retro block into the project chat — result only.

### Quality bar (fail closed)

Same floors as `issue-lint` (feat rules; Tests by severity). `feat-lean` is
allowed only when the router reports empty `gate_failures`. Delivery reviewers
and `committer-check` are unchanged.

### Notes

- Remote is created at promotion (`$develop` / `$develop-full`).
- After discovery: `$develop-full <id>` or `$develop <id>`.
