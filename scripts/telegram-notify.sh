#!/usr/bin/env bash
# telegram-notify.sh — Sends a Telegram notification via the Bot API
# Usage: telegram-notify.sh [--title <title>] [--parse-mode html|markdown]
#          [--chat-id <id>] [--project NAME] [--flow NAME] [--issue IDS] [message]
#      echo "message" | telegram-notify.sh [flags]
#
# Auto-prefixes 🔹 [PROJECT] · flow when the body lacks a project header.
# Credentials loaded from (priority order):
#   1. ./.codex/telegram.env (current project)
#   2. ~/.codex/flow/.codex/telegram.env (global)
#   3. Environment variables TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID

set -euo pipefail

PARSE_MODE="HTML"
TITLE=""
MESSAGE=""
CHAT_ID=""
BOT_TOKEN=""
PROJECT=""
FLOW=""
ISSUE=""

usage() {
    cat <<EOF
Usage: telegram-notify.sh [--title <title>] [--parse-mode html|markdown]
       [--chat-id <id>] [--project NAME] [--flow NAME] [--issue IDS] [message]

Sends a notification to Telegram via the Bot API.

Options:
  --title <title>       Notification title (rendered in bold)
  --parse-mode <mode>   Parse mode: html (default), markdown
  --chat-id <id>        Destination chat ID (overrides config/env)
  --project <name>      Project label (default: git toplevel basename)
  --flow <name>         Flow name (discovery|develop|develop-full|…)
  --issue <ids>         Issue id(s), e.g. 12 or 12,15
  -h, --help            Show this help

The message can be passed as an argument or via stdin.
EOF
    exit 0
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --title) TITLE="$2"; shift 2 ;;
        --parse-mode) PARSE_MODE="$2"; shift 2 ;;
        --chat-id) CHAT_ID="$2"; shift 2 ;;
        --project) PROJECT="$2"; shift 2 ;;
        --flow) FLOW="$2"; shift 2 ;;
        --issue) ISSUE="$2"; shift 2 ;;
        -h|--help) usage ;;
        --) shift; break ;;
        -*)
            echo "❌ Unknown flag: $1" >&2
            exit 1
            ;;
        *)
            MESSAGE="$1"
            shift
            ;;
    esac
done

load_env_file() {
    local env_file="$1"
    if [[ -f "$env_file" ]]; then
        # shellcheck source=/dev/null
        source "$env_file"
    fi
}

load_env_file "./.codex/telegram.env"
load_env_file "$HOME/.codex/flow/.codex/telegram.env"

BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-$BOT_TOKEN}"
CHAT_ID="${TELEGRAM_CHAT_ID:-$CHAT_ID}"

if [[ -z "$BOT_TOKEN" ]]; then
    echo "❌ TELEGRAM_BOT_TOKEN not set." >&2
    echo "   Create .codex/telegram.env or export the variable." >&2
    exit 1
fi

if [[ -z "$CHAT_ID" ]]; then
    echo "❌ TELEGRAM_CHAT_ID not set." >&2
    echo "   Pass --chat-id, create .codex/telegram.env or export the variable." >&2
    exit 1
fi

if [[ -z "$MESSAGE" ]]; then
    if [[ ! -t 0 ]]; then
        MESSAGE=$(cat)
    fi
fi

if [[ -z "$MESSAGE" ]]; then
    echo "❌ No message provided." >&2
    echo "   Pass it as an argument or via stdin." >&2
    exit 1
fi

# Detect project name when not provided
if [[ -z "$PROJECT" ]]; then
    PROJECT="$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")"
fi

# Auto-prefix project header when missing (standard: 🔹 [PROJECT])
export TN_MSG="$MESSAGE" TN_PROJECT="$PROJECT" TN_FLOW="$FLOW" TN_ISSUE="$ISSUE"
MESSAGE="$(python3 - <<'PY'
import os, re
msg = os.environ.get("TN_MSG") or ""
project = (os.environ.get("TN_PROJECT") or "?").strip() or "?"
flow = (os.environ.get("TN_FLOW") or "").strip()
issue = (os.environ.get("TN_ISSUE") or "").strip()
# Already has project header?
if re.search(r"(?m)^🔹\s*\[", msg) or re.search(r"(?m)^🔹\s+", msg):
    print(msg, end="")
else:
    header = f"🔹 [{project}]"
    if flow:
        header += f" · {flow}"
    if issue:
        ids = ",".join(f"#{p.strip()}" if not p.strip().startswith("#") else p.strip()
                       for p in issue.split(",") if p.strip())
        if ids:
            header += f" · {ids}"
    print(header + "\n" + msg.lstrip("\n"), end="")
PY
)"

FULL_MESSAGE="$MESSAGE"
if [[ -n "$TITLE" ]]; then
    if [[ "$PARSE_MODE" == "HTML" || "$PARSE_MODE" == "html" ]]; then
        FULL_MESSAGE="<b>${TITLE}</b>"$'\n\n'"${MESSAGE}"
        PARSE_MODE="HTML"
    elif [[ "$PARSE_MODE" == "markdown" || "$PARSE_MODE" == "MarkdownV2" ]]; then
        FULL_MESSAGE="*${TITLE}*"$'\n\n'"${MESSAGE}"
    else
        FULL_MESSAGE="${TITLE}"$'\n\n'"${MESSAGE}"
    fi
fi

API_URL="https://api.telegram.org/bot${BOT_TOKEN}/sendMessage"

response=$(curl -s -X POST "$API_URL" \
    -d "chat_id=${CHAT_ID}" \
    -d "parse_mode=${PARSE_MODE}" \
    --data-urlencode "text=${FULL_MESSAGE}" \
    2>&1)

if echo "$response" | grep -q '"ok":true'; then
    echo "✅ Notification sent to chat ${CHAT_ID}" >&2
    exit 0
else
    error_desc=$(echo "$response" | grep -o '"description":"[^"]*"' | head -1 | cut -d'"' -f4)
    echo "❌ Failed to send notification: ${error_desc:-$response}" >&2
    exit 1
fi
