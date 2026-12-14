#!/usr/bin/env bash
# jira-init.sh — write .codex/jira.json for the current project from the
# portfolio registry + config/jira/defaults.json.
#
# Registry resolution (first file that exists):
#   config/jira/registry.local.json   gitignored real portfolio
#   config/jira/registry.json         legacy local copy, also gitignored
#   config/jira/registry.example.json committed placeholder
# Override the directory with JIRA_CONFIG_DIR (tests).
#
# Usage:
#   jira-init.sh                 — resolve key from git repo folder name
#   jira-init.sh --key EX        — force project key
#   jira-init.sh --list          — print registry map
#   jira-init.sh --dry-run       — print JSON without writing
#
set -euo pipefail
source "$(dirname "$0")/config.sh"

JIRA_DIR="${JIRA_CONFIG_DIR:-$CONFIG_DIR/config/jira}"
DEFAULTS="$JIRA_DIR/defaults.json"
EXAMPLE="$JIRA_DIR/defaults.example.json"

# Real portfolio (client names, account ids) stays gitignored.
resolve_registry() {
  if [[ -f "$JIRA_DIR/registry.local.json" ]]; then
    printf '%s\n' "$JIRA_DIR/registry.local.json"
  elif [[ -f "$JIRA_DIR/registry.json" ]]; then
    printf '%s\n' "$JIRA_DIR/registry.json"
  elif [[ -f "$JIRA_DIR/registry.example.json" ]]; then
    echo "[jira-init] using registry.example.json — copy it to $JIRA_DIR/registry.local.json and fill in the real portfolio (do not commit that file)" >&2
    printf '%s\n' "$JIRA_DIR/registry.example.json"
  else
    echo "[jira-init] missing registry: $JIRA_DIR/registry.local.json (copy from registry.example.json)" >&2
    exit 1
  fi
}

usage() {
  cat <<EOF
Usage: jira-init.sh [--key KEY] [--dry-run] [--list] [--force]
  Writes .codex/jira.json (baseUrl, email, projectKey) for this repo.
  Looks up the repo folder in config/jira/registry.local.json unless --key is set.
  Copy config/jira/registry.example.json to registry.local.json for a real portfolio.
EOF
}

KEY=""
DRY=0
LIST=0
FORCE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --key) KEY="${2:-}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --list) LIST=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

REGISTRY="$(resolve_registry)"

if [[ ! -f "$REGISTRY" ]]; then
  echo "[jira-init] missing registry: $REGISTRY" >&2
  exit 1
fi

if [[ "$LIST" -eq 1 ]]; then
  python3 - "$REGISTRY" <<'PY'
import json, sys
reg = json.load(open(sys.argv[1]))
site = reg.get("site", {})
print(f"site: {site.get('baseUrl', '')}")
for p in reg.get("projects", []):
    repos = ", ".join(p.get("repos") or []) or "(no repo)"
    print(f"  {p['key']:4}  {p.get('name','')}  ←  {repos}")
PY
  exit 0
fi

if [[ ! -f "$DEFAULTS" ]]; then
  echo "[jira-init] missing $DEFAULTS — copy from $EXAMPLE and set your Atlassian email" >&2
  exit 1
fi

REPO_NAME="$(basename "$FLOW_PROJECT_ROOT")"
OUT_DIR="$FLOW_PROJECT_ROOT/.codex"
OUT_FILE="$OUT_DIR/jira.json"

if [[ -z "$KEY" ]]; then
  KEY="$(python3 - "$REGISTRY" "$REPO_NAME" <<'PY'
import json, sys
reg = json.load(open(sys.argv[1]))
name = sys.argv[2]
for p in reg.get("projects", []):
    for r in p.get("repos") or []:
        if r == name or name.startswith(r + "-") or r.startswith(name):
            # exact match preferred; collected below
            pass
exact = [p["key"] for p in reg.get("projects", []) if name in (p.get("repos") or [])]
if exact:
    print(exact[0]); raise SystemExit
# exact repo folder name listed on a project
for p in reg.get("projects", []):
    for r in p.get("repos") or []:
        if name == r:
            print(p["key"]); raise SystemExit
print("")
PY
)"
fi

if [[ -z "$KEY" ]]; then
  echo "[jira-init] no registry entry for repo '$REPO_NAME'. Pass --key KEY or update config/jira/registry.local.json" >&2
  exit 1
fi

# Validate key exists in registry
python3 - "$REGISTRY" "$KEY" <<'PY'
import json, sys
reg = json.load(open(sys.argv[1]))
key = sys.argv[2]
keys = {p["key"] for p in reg.get("projects", [])}
if key not in keys:
    sys.stderr.write("[jira-init] unknown key %r — known: %s\n" % (key, ", ".join(sorted(keys))))
    raise SystemExit(1)
PY

JSON="$(python3 - "$DEFAULTS" "$REGISTRY" "$KEY" <<'PY'
import json, sys
defaults = json.load(open(sys.argv[1]))
reg = json.load(open(sys.argv[2]))
key = sys.argv[3]
site = reg.get("site") or {}
base = defaults.get("baseUrl") or site.get("baseUrl")
email = defaults.get("email")
if not base or not email:
    sys.stderr.write("[jira-init] defaults.json must include baseUrl and email\n")
    raise SystemExit(1)
out = {"baseUrl": base, "email": email, "projectKey": key}
if isinstance(defaults.get("statusMap"), dict):
    out["statusMap"] = defaults["statusMap"]
if isinstance(defaults.get("authMode"), str) and defaults["authMode"]:
    out["authMode"] = defaults["authMode"]
print(json.dumps(out, indent=2) + "\n")
PY
)"

if [[ "$DRY" -eq 1 ]]; then
  printf '%s' "$JSON"
  exit 0
fi

if [[ -f "$OUT_FILE" && "$FORCE" -ne 1 ]]; then
  echo "[jira-init] exists: $OUT_FILE (use --force to overwrite)" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
printf '%s' "$JSON" > "$OUT_FILE"

# Ensure jira.json is gitignored under .codex
GI="$OUT_DIR/.gitignore"
if [[ -f "$GI" ]]; then
  grep -qx 'jira.json' "$GI" 2>/dev/null || printf '\njira.json\n' >> "$GI"
else
  printf 'jira.json\n' > "$GI"
fi

echo "[jira-init] wrote $OUT_FILE (projectKey=$KEY)"
echo "[jira-init] set JIRA_API_TOKEN in the environment to enable sync-jira.sh"
