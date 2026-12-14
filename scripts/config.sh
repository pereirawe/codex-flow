# Shared configuration for opencode scripts.
# Source this file from any script to get absolute global paths.
#
# Usage:
#   source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="$(dirname "$SCRIPT_DIR")"
SCRIPTS_DIR="$CONFIG_DIR/scripts"

# Resolve the checkout root before choosing the project tracker.
ISSUES_FILE="$CONFIG_DIR/known_issues.md"
CWD_ABS="$(pwd -P)"
# Prefer an explicit tracker in CWD (test fixtures / nested workdirs). Do this
# before walking up to a parent git toplevel — CI often puts TMPDIR under the
# workspace, which would otherwise steal the fixture's known_issues.md.
if [[ -f "$CWD_ABS/.codex/known_issues.md" ]]; then
  FLOW_PROJECT_ROOT="$CWD_ABS"
  PROJECT_ISSUES_FILE="$CWD_ABS/.codex/known_issues.md"
  PROJECT_ISSUES_DIR="$CWD_ABS/.codex"
  RESOLVED_FILE="$PROJECT_ISSUES_DIR/resolved_issues.md"
else
  FLOW_PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  [[ -n "$FLOW_PROJECT_ROOT" ]] || FLOW_PROJECT_ROOT="$CWD_ABS"
  if [[ "$FLOW_PROJECT_ROOT" == "$CONFIG_DIR" ]]; then
    PROJECT_ISSUES_FILE="$ISSUES_FILE"
    PROJECT_ISSUES_DIR="$CONFIG_DIR"
    RESOLVED_FILE="$CONFIG_DIR/resolved_issues.md"
  elif [[ -f "$FLOW_PROJECT_ROOT/.codex/known_issues.md" ]]; then
    PROJECT_ISSUES_FILE="$FLOW_PROJECT_ROOT/.codex/known_issues.md"
    PROJECT_ISSUES_DIR="$FLOW_PROJECT_ROOT/.codex"
    RESOLVED_FILE="$PROJECT_ISSUES_DIR/resolved_issues.md"
  elif git rev-parse --git-dir >/dev/null 2>&1; then
    # Reusable helpers do not require an issue tracker. Never fall back to the
    # global tracker for a Git project: issue scripts fail on the missing file.
    PROJECT_ISSUES_DIR="$FLOW_PROJECT_ROOT/.codex"
    PROJECT_ISSUES_FILE="$PROJECT_ISSUES_DIR/known_issues.md"
    RESOLVED_FILE="$PROJECT_ISSUES_DIR/resolved_issues.md"
  else
    PROJECT_ISSUES_FILE="$ISSUES_FILE"
    PROJECT_ISSUES_DIR="$CONFIG_DIR"
    RESOLVED_FILE="$CONFIG_DIR/resolved_issues.md"
  fi
fi

# Reviewer count for branch/PR reviews (default: 1)
# Projects can override by setting REVIEWER_COUNT in their own config
REVIEWER_COUNT="${REVIEWER_COUNT:-1}"

# --- Jira Cloud sync (issue #48) -------------------------------------------
#
# Jira sync is ENABLED only when a valid configuration exists: base URL,
# project key, email, and API token are all present. The token is read
# EXCLUSIVELY from the environment (JIRA_API_TOKEN) — never from jira.json,
# never committed, never logged. Without valid config the sync is disabled and
# pipeline scripts behave exactly as before (zero Jira API calls).
#
# Config sources (per-field, env wins over project file over global defaults):
#   - env vars: JIRA_BASE_URL, JIRA_PROJECT_KEY, JIRA_EMAIL, JIRA_AUTH_MODE,
#     JIRA_STATUS_MAP (JSON), JIRA_API_TOKEN (required, env only)
#   - `.codex/jira.json` (project) — {baseUrl, email, projectKey,
#     statusMap?, authMode?}
#   - `config/jira/defaults.json` (flow global) — baseUrl/email/statusMap/
#     authMode only (never a portfolio-wide projectKey)
# Product key map: gitignored `config/jira/registry.local.json`
# (fallback `registry.json`, then committed `registry.example.json`).
# See `scripts/jira-init.sh`, `standards/jira.md`, skill `cf-jira`.
#
# Default status map (statusMap in jira.json overrides, else these —
# standards/jira-delivery-workflow.md):
#   backlog → "Backlog", ready → "To Do", in-progress → "In Progress",
#   in-review/in-qa → "In Review", in-publish → "Done", resolved → "Published"
#
# Usage: jira_config_load && echo "enabled"; or check `sync-jira.sh config`.

# jira_config_load — resolve Jira config into globals
#   JIRA_BASE_URL, JIRA_PROJECT_KEY, JIRA_EMAIL, JIRA_AUTH_MODE, JIRA_STATUS_MAP
# Returns 0 when fully configured (token included), 1 otherwise.
jira_config_load() {
  # Capture env first — the function must NOT clobber caller-provided env vars
  local env_base="${JIRA_BASE_URL:-}" env_key="${JIRA_PROJECT_KEY:-}"
  local env_email="${JIRA_EMAIL:-}" env_auth="${JIRA_AUTH_MODE:-}" env_map="${JIRA_STATUS_MAP:-}"
  JIRA_BASE_URL=""
  JIRA_PROJECT_KEY=""
  JIRA_EMAIL=""
  JIRA_AUTH_MODE=""
  JIRA_STATUS_MAP=""
  local file_base="" file_key="" file_email="" file_auth="" file_status_map=""
  local glob_base="" glob_key="" glob_email="" glob_auth="" glob_status_map=""
  local cfg="${JIRA_CONFIG_FILE:-}"
  if [[ -z "$cfg" ]]; then
    for c in .codex/jira.json "$FLOW_PROJECT_ROOT/.codex/jira.json" "$CONFIG_DIR/.codex/jira.json"; do
      if [[ -f "$c" ]]; then cfg="$c"; break; fi
    done
  fi
  if [[ -n "$cfg" && -f "$cfg" ]]; then
    if command -v python3 >/dev/null 2>&1; then
      local base_b64="" key_b64="" email_b64="" auth_b64="" status_map_b64=""
      eval "$(JIRA_CFG="$cfg" python3 -c '
import json, os, sys, base64
try:
    d = json.load(open(os.environ["JIRA_CFG"]))
except Exception:
    sys.exit(0)
def b64(s):
    return base64.b64encode(s.encode("utf-8")).decode("ascii")
out = []
for k, envk in (("baseUrl", "base"), ("email", "email"),
                ("projectKey", "key"), ("authMode", "auth")):
    v = d.get(k, "")
    if isinstance(v, str) and v:
        out.append("%s_b64=%s" % (envk, b64(v)))
m = d.get("statusMap")
if isinstance(m, dict) and m:
    out.append("status_map_b64=%s" % b64(json.dumps(m)))
print("; ".join(out))')" 2>/dev/null || true
      file_base="$([[ -n "$base_b64" ]] && printf '%s' "$base_b64" | base64 -d 2>/dev/null || true)"
      file_email="$([[ -n "$email_b64" ]] && printf '%s' "$email_b64" | base64 -d 2>/dev/null || true)"
      file_key="$([[ -n "$key_b64" ]] && printf '%s' "$key_b64" | base64 -d 2>/dev/null || true)"
      file_auth="$([[ -n "$auth_b64" ]] && printf '%s' "$auth_b64" | base64 -d 2>/dev/null || true)"
      file_status_map="$([[ -n "$status_map_b64" ]] && printf '%s' "$status_map_b64" | base64 -d 2>/dev/null || true)"
    else
      # No python3: flat scalar fallback (statusMap not loaded — defaults apply)
      file_base="$(sed -n 's/.*"baseUrl"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$cfg" | head -1)"
      file_email="$(sed -n 's/.*"email"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$cfg" | head -1)"
      file_key="$(sed -n 's/.*"projectKey"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$cfg" | head -1)"
    fi
  fi
  # Global defaults fill baseUrl/email/statusMap/authMode only (never projectKey).
  local gcfg="$CONFIG_DIR/config/jira/defaults.json"
  if [[ -f "$gcfg" ]] && command -v python3 >/dev/null 2>&1; then
    local base_b64="" key_b64="" email_b64="" auth_b64="" status_map_b64=""
    eval "$(JIRA_CFG="$gcfg" python3 -c '
import json, os, sys, base64
try:
    d = json.load(open(os.environ["JIRA_CFG"]))
except Exception:
    sys.exit(0)
def b64(s):
    return base64.b64encode(s.encode("utf-8")).decode("ascii")
out = []
for k, envk in (("baseUrl", "base"), ("email", "email"), ("authMode", "auth")):
    v = d.get(k, "")
    if isinstance(v, str) and v:
        out.append("%s_b64=%s" % (envk, b64(v)))
m = d.get("statusMap")
if isinstance(m, dict) and m:
    out.append("status_map_b64=%s" % b64(json.dumps(m)))
print("; ".join(out))')" 2>/dev/null || true
    glob_base="$([[ -n "$base_b64" ]] && printf '%s' "$base_b64" | base64 -d 2>/dev/null || true)"
    glob_email="$([[ -n "$email_b64" ]] && printf '%s' "$email_b64" | base64 -d 2>/dev/null || true)"
    glob_auth="$([[ -n "$auth_b64" ]] && printf '%s' "$auth_b64" | base64 -d 2>/dev/null || true)"
    glob_status_map="$([[ -n "$status_map_b64" ]] && printf '%s' "$status_map_b64" | base64 -d 2>/dev/null || true)"
  fi
  # env > project file > global defaults; token is env-only (BR 1)
  JIRA_BASE_URL="${env_base:-${file_base:-$glob_base}}"
  JIRA_PROJECT_KEY="${env_key:-$file_key}"
  JIRA_EMAIL="${env_email:-${file_email:-$glob_email}}"
  JIRA_AUTH_MODE="${env_auth:-${file_auth:-$glob_auth}}"
  JIRA_AUTH_MODE="${JIRA_AUTH_MODE:-basic}"
  JIRA_STATUS_MAP="${env_map:-${file_status_map:-$glob_status_map}}"
  [[ -n "$JIRA_BASE_URL" && -n "$JIRA_PROJECT_KEY" && -n "$JIRA_EMAIL" && -n "${JIRA_API_TOKEN:-}" ]]
}

# --- Secret redaction (issue #209, BR 3) -----------------------------------
#
# redact_secret <text> — masks credential-like patterns so secrets never reach
# outputs, logs, or fingerprints. Centralized helper: every script that can
# touch secrets MUST route its user-facing output through this function.
# Idempotent — safe to apply to already-masked text.
#
# Masked patterns:
#   - URL userinfo:  https://user:secret@host  →  https://user:****@host
#   - Known token env assignments: GITLAB_TOKEN=secret → GITLAB_TOKEN=****
#   - Generic secret-ish key=value / key:value (TOKEN/PASSWORD/SECRET/API_KEY),
#     case-insensitive
#
# Rule order matters: the generic rule runs FIRST so its value terminator
# (which stops at `@`) never swallows an already-masked `****@host` — the URL
# userinfo rule runs LAST and restores the canonical `user:****@host` form with
# the host preserved. The generic value also stops at whitespace so a spaced
# value (`TOKEN: glpat-abc`) is fully consumed with no leaked remainder.
redact_secret() {
  local s="$1"
  [[ -n "$s" ]] || return 0
  # Generic secret-ish assignments, case-insensitive (bare keys like PASSWORD/
  # TOKEN/SECRET anywhere in the text, or prefixed like DB_PASSWORD / API_KEY —
  # the prefix must end in `_`/`-` so the keyword alternation can match itself).
  # The value stops at whitespace, `=`, `:`, or `@` — so `TOKEN: glpat-abc`
  # masks fully (no ` glpat-abc` leak) and `x-access-token:ghp_123@github.com`
  # keeps `@github.com` for the URL rule below.
  s="$(printf '%s' "$s" | sed -E 's#\b([A-Za-z0-9_]*[_-])?(TOKEN|PASSWORD|PASSWD|SECRET|API[_-]?KEY)[=:][[:space:]]*[^[:space:]=:@]*#\1\2=****#gi')"
  # Known token environment variables (also covers export KEY=... prefix)
  s="$(printf '%s' "$s" | sed -E 's#((GITLAB_TOKEN|GITLAB_ACCESS_TOKEN|GH_TOKEN|GITHUB_TOKEN|CI_JOB_TOKEN|JIRA_API_TOKEN))=[^[:space:]]*#\1=****#g')"
  # URL userinfo LAST (git credential store lines, basic-auth URLs, ...).
  # Accepts `:` or `=` separators (the generic rule rewrites
  # `x-access-token:ghp_123@github.com` to `x-access-token=****@github.com`
  # first; this rule normalizes it back to `x-access-token:****@github.com`).
  # The token class is a greedy non-whitespace run that may itself contain `/`
  # (e.g. https://user:tok/en@host.com) AND `@` — it anchors to the LAST `@`
  # before the host, so `https://user:tok@en@host.com` masks the whole token
  # (`tok@en`) instead of leaking `en@` as part of the "host" (security F4).
  # The host is captured separately (`[^/[:space:]]+`) so a path after the
  # host (`/repo.git`) is preserved, never swallowed.
  s="$(printf '%s' "$s" | sed -E 's#(://[^:/@[:space:]]+)[=:][^[:space:]]*@([^/[:space:]]+)#\1:****@\2#g')"
  printf '%s' "$s"
}
