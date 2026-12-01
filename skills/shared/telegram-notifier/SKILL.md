---
name: cf-telegram-notifier
description: Sends Telegram notifications via the Bot API for Codex and Cursor
  flows. Credentials come from .codex/telegram.env. Use when discovery, develop,
  or develop-full finishes, or when the user asks for Telegram.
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

# Telegram Notifier

Response language: user's input language → `.codex/locale` (project → global) → EN.

Sends Telegram notifications using the Bot API.
The script is at `$HOME/.codex/flow/scripts/telegram-notify.sh`.

## Configuration

Credentials are loaded from (priority order):
1. `./.codex/telegram.env` (current project)
2. `~/.codex/flow/.codex/telegram.env` (global)
3. Environment variables `TELEGRAM_BOT_TOKEN` / `TELEGRAM_CHAT_ID`

## When to use

Codex and Cursor flows send one message with
`$HOME/.codex/flow/scripts/flow-notify.sh`. That script calls
`telegram-notify.sh` and loads `.codex/telegram.env`. Subagents do not notify.

## How to send notifications

Prefer `flow-notify.sh` from loops (Telegram → OpenWA). Always pass `--flow`
and `--issue` when known so multi-repo chats stay readable. The script
auto-prefixes `🔹 [project]` when missing (see `standards/telegram-messages.md`).

### Loop-style message

```bash
$HOME/.codex/flow/scripts/flow-notify.sh \
  --flow develop-full --issue 42 \
  --title "✅ Develop-full merged" \
  "Issue #42 merged — MR: https://github.com/..."
```

### Simple message (via argument)

```bash
$HOME/.codex/flow/scripts/telegram-notify.sh --flow develop --issue 42 \
  "Development finished. MR: https://github.com/..."
```

### Message with a title

```bash
$HOME/.codex/flow/scripts/telegram-notify.sh --title "⚠️ Action Needed" \
  --flow develop --issue 28 \
  "Issue #28 needs business review. The 'max discount' field is not defined."
```

### Message via stdin (for long texts)

```bash
cat <<EOF | $HOME/.codex/flow/scripts/telegram-notify.sh --title "📋 Review Report"
Review finished:
- 2 critical issues found
- 5 warnings
- Test coverage: 87%
EOF
```

### Markdown mode

```bash
$HOME/.codex/flow/scripts/telegram-notify.sh --parse-mode markdown \
  "*Review finished*\n\n✅ Tests: passing\n🔒 Security: ok"
```

## Message template

Always use this pattern:

```
Context: <project>/<branch>
<message body>

Action: <what the user needs to do, if applicable>
```

Example:

```
Context: setup-tecnologia/issue-28-close-issue
Implementation finished. MR created:
https://github.com/pereirawe/setup-tecnologia/pull/15

Action: Review and approve the MR.
```

⚠️ **Do not ask the user whether they want a notification** — just send it.
If the credentials are not configured, the script will fail with a clear
message and you continue normally.
