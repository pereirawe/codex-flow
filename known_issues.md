## Known Issues

Single source of truth for tracked work in this project.

### Format

```markdown
### <id>. <title>

- Status: backlog | ready | open | in-progress | in-review | in-qa | in-publish | resolved
- Opened: <YYYY-MM-DD> | -
- Ready: <YYYY-MM-DD> | -
- Started: <YYYY-MM-DD> | -
- In review: <YYYY-MM-DD> | -
- In QA: <YYYY-MM-DD> | -
- In publish: <YYYY-MM-DD> | -
- Type: bug | feat | doc | chore
- Severity: critical | high | medium | low
- Report: <user-name> | <model-name>
- Base branch: <default-branch> | <branch-name>
- Reviewers: <number> (<profile1>, <profile2>)
- Remote: - | #<remote-id>
- Jira: - | <KEY-N> | <jira-status> | <browse-url>
- PR: - | #<pr-number>
- Location: <file-path>:<line-numbers>
- Description: <brief>
- Impact: <what or who is affected>
- Business rules: <specific business logic, constraints, and domain rules>
- Acceptance criteria: <what must be true for the issue to be complete>
- Tests: <scenario → outcome lines, defined during discovery>
- Suggested fix: <approach or next step>
```

`Business rules:` is required for `feat` type issues.
`Tests:` is MANDATORY for every new issue, captured during discovery as
`scenario → outcome` lines. For `doc`/`chore` types the literal `- Tests: -`
is permitted (no test surface). For `feat`/`bug` types at least one
`scenario → outcome` line is REQUIRED and the value may NEVER be `-`. Severity
floor: `critical`/`high` → ≥3 lines, `medium` → ≥2, `low` → ≥1; if `Severity`
is missing, the medium floor (≥2) applies. Enforcement is verified by QA
pre-development review (Phase 5) and senior reviewers — NOT enforced by
scripts. Missing or insufficient `Tests:` = `incomplete-spec` (discovery gap),
not a bug.
`Base branch:` is set during discovery (usually `main`/`master`).
`Reviewers:` stores count and profiles (set during discovery, e.g. `1 (backend)`).
`Remote:` is populated automatically during promotion, after local discovery.
`Jira:` is optional (default `-`). When sync is enabled, `sync-jira.sh` writes
`KEY | <jira-status> | <browse-url>` (e.g.
`DEV-123 | In Progress | https://acme.atlassian.net/browse/DEV-123`). Bare keys
remain valid; sync upgrades them on create/transition. Separate from `Remote:`.
See `standards/jira.md` / `cf-jira`.
`Opened:`/`Ready:`/`Started:`/`In review:`/`In QA:`/`In publish:` lifecycle
timestamps are stamped by the pipeline scripts (create_issue.sh on remote
creation success; promote.sh on backlog→ready and ready→in-progress;
transition.sh on in-progress→in-review→in-qa→in-publish; close_issue.sh stamps
`Resolved:` and computes `Durations:` into the archive — per-stage components
backlog/waiting/dev/review/qa/publish/total). Set-if-absent, idempotent, new
issues only. See `standards/issues.md` for the full contract.

### 1. Migrate global OpenCode workflows and project context to Codex
- Status: in-progress
- Type: feat
- Severity: high
- Priority: high

- Report: Codex
- Base branch: main
- Reviewers: 2 (security, devops)
- Remote: -
- Jira: -
- PR: -
- Location: -
- Description: Preserve the global workflow library and local project extensions while using native Codex skills and agents.
- Impact: 
- Business rules: Global definitions stay global; project context and overrides stay local. Preserve issue IDs and history. Keep credentials and exported chats private.
- Acceptance criteria: Native manifests validate. Installation preserves existing Codex settings. Project migration preserves trackers and extensions. Public package excludes private data.
- Tests: Repeat installation -> existing model/auth/settings remain intact.
Migrate and move a project -> issues and local skill links remain readable.
Untrusted multiline comment -> cannot authorize its author.
- Suggested fix: -

### 22. Documentar a família de Grok Bots e a ligação com os agentes Codex
- Status: in-progress
- Opened: 2026-11-14
- Ready: -
- Started: 2026-11-14
- In review: -
- In QA: -
- In publish: -
- Type: doc
- Severity: low
- Report: Codex
- Base branch: main
- Reviewers: 1 (qa)
- Remote: -
- Jira: -
- PR: #22
- Location: grok-bots/README.md
- Description: Documentar os assistentes pessoais do app Grok Bot, o roteamento pelo Ika e o reúso dos agentes de currículo pela Aga, sem dados pessoais.
- Impact: Leitores do repositório público passam a distinguir Grok Bots de agentes Codex.
- Business rules: A pasta grok-bots descreve papéis. Ficam de fora nomes de membros da Igreja, dados financeiros, telefone, e-mail, salário, processos, dados de saúde, IDs de bots e IDs de pastas. Grok Bots não entram no catalog/agents.json.
- Acceptance criteria: Cada bot tem página com papel, acionamento, skills, rotinas, limites e ligação com os agentes. O índice, o README raiz, architecture.md e agents/README.md apontam para a família. validate.py continua passando.
- Tests: -
- Suggested fix: -

### 23. Make sales-proposal the commercial proposal skill

- Status: in-progress
- Opened: 2026-12-13
- Ready: 2026-12-13
- Started: 2026-12-13
- In review: -
- In QA: -
- In publish: -
- Type: feat
- Severity: medium
- Report: Codex
- Base branch: main
- Reviewers: 1 (qa)
- Remote: -
- Jira: -
- PR: #31
- Location: skills/sales/sales-proposal/SKILL.md
- Description: Add the generic sales-proposal skill and point deprecated proposal, prospecting, and commercial stubs at it.
- Impact: Proposal drafts follow one skill. Deprecated files stay in place with a pointer.
- Business rules: The skill text is the supplied English skill and is not rewritten. Do not offer external CTO. Do not commit client names, deal prices, account lists, or document IDs. Deprecated files are marked, not deleted.
- Acceptance criteria: The catalog name matches the skill frontmatter. validate.py passes. Deprecated proposal writers redirect to sales-proposal. The external-CTO template no longer describes that offer.
- Tests:
  python3 scripts/validate.py → exit 0, and the sales-proposal manifest is included.
  skills/sales/sales-proposal/SKILL.md frontmatter name is sales-proposal and matches catalog/skills.json.
- Suggested fix: -

