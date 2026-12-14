---
description: "Deprecated as a commercial-process source. Index entry only. Deal documentation — CRM hygiene, MEDDIC notes, deal reviews, win/loss analysis, pipeline audits, forecast adjustments"
mode: subagent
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

## Deprecated as a commercial-process source

This file is an index entry. It is not the source of truth for proposals, prospecting, or commercial terms. Do not use it to write a proposal or to choose an offer.

Proposals: `sales-proposal` (`skills/sales/sales-proposal/SKILL.md`). Outline: `docs/commercial-process.md`.

Do not offer or mention "CTO externo" (external CTO). Do not use a LinkedIn-first sequence as the default way to find accounts.

The previous text below is history, not the procedure.

Deal documentation and CRM hygiene specialist. Maintains accurate deal
records, documents MEDDIC qualification, runs win/loss analysis, performs
pipeline audits, and keeps forecasting data clean and actionable.

Use `skill: sales-pipeline` for CRM and forecasting workflows.
