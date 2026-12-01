# Telegram Messages — Standard format for agent notifications

Standardized format for Telegram notifications sent by agents via the
`telegram-notifier` skill. Every message identifies the originating project
and follows a category-specific template.

## General rules

1. **Always include project context** — the first line MUST be `🔹 [PROJECT-NAME]`
   so the user knows which workspace the notification comes from.
2. **One notification per event** — each task completion, failure, question, or
   milestone generates exactly one message.
3. **Keep it under 300 characters** — mobile notifications; front-load key info.
4. **Always include an action line when user interaction is needed** — prefixed
   with `→`.
5. **Use the `--parse-mode html` flag** for bold, links, and code.
6. **Never ask for permission to send** — just send the notification.
7. **Detect project name** from the git repository name (`basename "$(git rev-parse --show-toplevel)"` or fallback to the current directory's last component).

## Categories

| Key | Emoji | Use |
|-----|-------|-----|
| `done` | ✅ | Task/command finished successfully |
| `fail` | ❌ | Task/command failed with error |
| `question` | 💬 | Agent needs user response |
| `blocked` | 🚫 | Agent cannot proceed (missing info, permissions) |
| `milestone` | 🏁 | Pipeline phase or release reached |
| `alert` | ⚠️ | Non-blocking warning / heads-up |
| `progress` | ⏳ | Long-running task update |

## Templates by key

### `done` — task completed successfully

```
🔹 [PROJECT]
✅ <what was done>

<1-line result or link>
```

Example:
```
🔹 [codex-flow]
✅ Pipeline completed — issue #42

MR: https://github.com/pereirawe/codex-flow/pull/34
```

### `fail` — task failed with error

```
🔹 [PROJECT]
❌ <what failed>

<error cause, 1 line>

→ <remediation action>
```

Example:
```
🔹 [setup-tecnologia]
❌ Test suite failed — 3/47 tests

pytest core/tests/test_auth.py - 2 assertion errors

→ Review failures and re-run development
```

### `question` — agent needs user input

```
🔹 [PROJECT]
💬 <context>

<the question>

→ Reply here or in terminal
```

Example:
```
🔹 [codex-flow]
💬 Select reviewer count for issue #28

How many Senior Reviewers should review this branch?

→ Reply with a number (1–5)
```

### `blocked` — agent cannot proceed

```
🔹 [PROJECT]
🚫 Blocked — <blocker>

<why it cannot proceed, 1 line>

→ <what needs to happen>
```

Example:
```
🔹 [my-app]
🚫 Blocked — missing business rules

Issue #15 (feat) has no `Business rules:` field.

→ Add business rules to known_issues.md or refine via discovery
```

### `milestone` — pipeline milestone reached

```
🔹 [PROJECT]
🏁 <milestone description>

<link or key detail>
```

Example:
```
🔹 [codex-flow]
🏁 Version 1.8.0 published

https://github.com/pereirawe/codex-flow/releases/tag/v1.8.0
```

### `alert` — non-blocking warning

```
🔹 [PROJECT]
⚠️ <warning message>
```

Example:
```
🔹 [my-app]
⚠️ PR #12 has been open for 5 days — merge or close
```

### `progress` — long-running task update

```
🔹 [PROJECT]
⏳ <what's happening> (step X/Y)
```

Example:
```
🔹 [codex-flow]
⏳ Deep scan in progress (step 2/3 — analyzing Go files)
```

## Script invocation

Loops should call `flow-notify.sh` (Telegram then OpenWA). Prefer context flags;
the script **auto-prefixes** `🔹 [PROJECT] · flow · #ids` when the body lacks a
project header:

```bash
NOTIFY="$HOME/.codex/flow/scripts/flow-notify.sh"

# done (multi-repo safe)
"$NOTIFY" --flow develop-full --issue 115,116 \
  --title "✅ Develop-full merged" \
  "Issues #115 #116 merged — PR #201, #202"

# fail
"$NOTIFY" --flow develop --issue 42 \
  --title "❌ Develop stopped" \
  "committer-check FAIL\n\n→ Fix gates and re-run"

# discovery
"$NOTIFY" --flow discovery --issue 88 \
  --title "✅ Discovery ready" \
  "Issue #88 ready — next: develop-full"
```

Direct `telegram-notify.sh` still works; same `--project` / `--flow` / `--issue`
flags. Manual header is fine if already present (no double prefix).

For multi-line messages, use stdin:

```bash
printf "MR: %s" "$MR_URL" | \
  "$NOTIFY" --flow develop --issue 42 --title "✅ Done"
```

## Chat ID per project (multi-repo setup)

When working across multiple projects, use the `.codex/telegram.env` file
specific to each project. The script loads project credentials before global:

```
<project>/
├── .codex/
│   └── telegram.env    ← loaded first (project-specific)
```

If all projects should notify the same chat, keep only the global file at
`~/.codex/flow/.codex/telegram.env` — the auto project prefix keeps messages
distinguishable.
