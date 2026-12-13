#!/usr/bin/env bash
# jira-init registry resolution: local > legacy registry.json > example.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib.sh"
t_begin "test_jira_init"

ROOT="$(cd "$HERE/../.." && pwd)"
INIT="$ROOT/scripts/jira-init.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/ex" "$TMP/local" "$TMP/legacy"
cp "$ROOT/config/jira/registry.example.json" "$TMP/ex/registry.example.json"

out="$(JIRA_CONFIG_DIR="$TMP/ex" bash "$INIT" --list 2>"$TMP/ex.err")"
assert_contains <(printf '%s\n' "$out") "example-project" "example registry lists example-project"
assert_contains <(printf '%s\n' "$out") "example.atlassian.net" "example registry uses the placeholder site"
assert_contains "$TMP/ex.err" "registry.example.json" "example fallback is announced"

python3 - "$TMP/local/registry.local.json" <<'PY'
import json, sys
json.dump({
    "site": {"baseUrl": "https://local.example.atlassian.net", "leadDisplayName": "OWNER_NAME"},
    "projects": [{"key": "LOC", "name": "local-only", "repos": ["local-only"]}],
}, open(sys.argv[1], "w"))
PY
cp "$ROOT/config/jira/registry.example.json" "$TMP/local/registry.example.json"
out="$(JIRA_CONFIG_DIR="$TMP/local" bash "$INIT" --list 2>"$TMP/local.err")"
assert_contains <(printf '%s\n' "$out") "local-only" "local registry wins"
assert_not_contains <(printf '%s\n' "$out") "example-project" "example is not used when local exists"
assert_not_contains "$TMP/local.err" "registry.example.json" "no example warning when local exists"

python3 - "$TMP/legacy/registry.json" <<'PY'
import json, sys
json.dump({
    "site": {"baseUrl": "https://legacy.example.atlassian.net", "leadDisplayName": "OWNER_NAME"},
    "projects": [{"key": "LEG", "name": "legacy-only", "repos": ["legacy-only"]}],
}, open(sys.argv[1], "w"))
PY
cp "$ROOT/config/jira/registry.example.json" "$TMP/legacy/registry.example.json"
out="$(JIRA_CONFIG_DIR="$TMP/legacy" bash "$INIT" --list 2>"$TMP/legacy.err")"
assert_contains <(printf '%s\n' "$out") "legacy-only" "legacy registry.json is still read"
assert_not_contains <(printf '%s\n' "$out") "example-project" "example is not used when legacy registry.json exists"

assert_contains "$ROOT/.gitignore" "registry.local.json" "gitignore covers registry.local.json"
assert_contains "$ROOT/.gitignore" "config/jira/registry.json" "gitignore covers legacy registry.json"

t_finish
