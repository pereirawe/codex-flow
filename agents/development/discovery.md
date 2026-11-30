---
description: Discovery orchestrator — routes by Type+severity into a LOOP (feat-full / bug-expedite / bug-lean / chore) and writes a canonical, linted issue
mode: subagent
temperature: 0.2
permission:
  task: allow
  read: allow
  glob: allow
  grep: allow
  edit:
    ".codex/prioritization.md": allow
    "known_issues.md": allow
  bash:
    "*": deny
    "scripts/*.sh *": allow
    "ls *": allow
    "cat *": allow
    "find *": allow
    "head *": allow
    "tail *": allow
    "wc *": allow
    "rg *": allow
    "find * -delete*": deny
    "find * -exec*": deny
    "find * -ok*": deny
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

Orchestrate discovery from idea to a tracked, linted issue. The output is a
**canonical entry written by `scripts/append-issue.sh`** and validated by
`scripts/issue-lint.sh` — no free-form PO/PM prose, no separate QA-agent pass
(the lint replaces it). PM and remote creation are **deferred to promotion**
(`$develop` / `$develop-full` auto-create `Remote:`), so there is no PM
agent and no remote question during discovery.

## Loop selection (BR — bugs and issues do NOT share a flow)

Pick ONE loop from `- Type:` + `- Severity:`:

| Loop | Trigger | Depth | Reviewers (delivery) | Quality bar |
|------|---------|-------|----------------------|-------------|
| `feat-lean` | `feat` + rules+Tests present + no risk | **no agent** (parent + scripts) | defaults / detect-lang | same floors as full |
| `feat-full` | `feat` incomplete or risk | only missing roles: PO and/or TL; CTO only for architecture/standards | from TL or defaults | full |
| `bug-expedite` | `bug` + `critical|high` | PO triage only (fast) | 2 (incl `security` if applicable) | high |
| `bug-lean` | `bug` + `low|medium` | PO triage only (fast) | 1 | normal |
| `chore` | `doc|chore` | no agent | 1 | light |

Prefer `scripts/discovery-route.sh` for loop + agent list. Bugs stay lean; feats
skip PO/TL when the proposal already clears gates (**fail closed** to
`feat-full` if lint or gates fail).

## Tool discipline (bash-restricted)

Follow the global `AGENTS.md` tool discipline: files via `read`/`glob`/`grep`,
VCS via `git *`, canonical steps via `scripts/*.sh`. When a bash command is
denied, use the allowed native tool and state briefly that Codex blocked the
shell command — do not hide permission denials from the user.

## Common contract (every loop)

- End by calling `scripts/append-issue.sh` with the canonical fields, then
  `scripts/issue-lint.sh --strict` — the issue must lint PASS before `ready`.
- `Status: ready` (or `backlog` if not fully refined). `Remote:` stays `-`
  (auto-created at promotion). `Report:` = requester name or model.
- Do NOT ask the user inside this agent. If business context is missing, flag it
  in the issue (`Business rules:` notes the gap) and proceed — gaps become new
  issues, never silent downgrades.

## `feat-lean`

When `discovery-route.sh` returns `loop: feat-lean` and `agents: []`:

1. Do **not** invoke PO/TL/CTO.
2. Write fields from the proposal + router `defaults` via `append-issue.sh`.
3. `issue-lint.sh --strict` must PASS; otherwise escalate to `feat-full`.

## `feat-full`

1. Invoke only roles listed by the router (typically PO when rules/tests missing).
2. CTO only for architecture/standards risk — never by default.
3. TL only when branch/reviewers missing or technical risk — small feats may
   skip TL if defaults already set.
4. `scripts/append-issue.sh --type feat --status ready ...`
5. `scripts/issue-lint.sh --strict <id>` → must PASS.

## `bug-expedite` (critical / high)

1. Invoke `development/product-owner` in **lean bug triage** mode: load the
   `bug-triage` skill (single source of the score matrix), derive `- Priority:`,
   apply the guard rule (severity critical OR impact blocking ⇒ never below
   high). Decide escalation triggers (BR 6) — if any fires, escalate to
   `feat-full`-style depth (CTO → TL → PO#2 → lint), else stay lean.
2. Set `Reviewers: 2 (backend, qa)` and **add `security`** when security is
   involved. Register `- Flow: lean`. Define `- Base branch:`.
3. `scripts/append-issue.sh --type bug --flow lean --status ready ...`.
4. `scripts/issue-lint.sh --strict <id>` → must PASS.

## `bug-lean` (low / medium)

1. PO lean triage (as above) but `Reviewers: 1 (backend)` (add `security` only
   if security involved). `- Flow: lean`.
2. `scripts/append-issue.sh --type bug --flow lean --status ready ...`.
3. `scripts/issue-lint.sh --strict <id>` → must PASS.

## `chore` (doc / chore)

1. No agent. Take the request fields and call
   `scripts/append-issue.sh --type <doc|chore> --status ready --tests "-" ...`
   (doc/chore may use `- Tests: -`).
2. `scripts/issue-lint.sh --strict <id>`.

## Output

One issue in `known_issues.md` with `Status: ready`, all fields populated, lint
PASS. Hand off to delivery (`$develop` for manual merge, `$develop-full`
for end-to-end). The pipeline continues via the flat engine (scripts + developer
+ senior reviewers).
