#!/usr/bin/env bash
# test_aibot_delivery.sh — develop-full success detection (issues #12/#13).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib.sh"
source "$HERE/../aibot-tracker.sh"

t_begin "test_aibot_delivery"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
WS="$TMP/project"
mkdir -p "$WS/.codex"

write_active() {
  cat >"$WS/.codex/known_issues.md" <<EOF
### $1. Fixture
- Status: $2
- Remote: #42
- PR: ${3:--}
EOF
}

write_archived() {
  cat >"$WS/.codex/resolved_issues.md" <<EOF
### $1. Fixture
- Status: resolved
- Remote: #42
- PR: ${2:-#9}
EOF
  : >"$WS/.codex/known_issues.md"
}

if develop_delivery_success "$WS" 1; then
  t_fail "empty tracker must not succeed"
else
  t_ok "empty tracker rejected"
fi

write_active 3 in-publish "#7"
if develop_delivery_success "$WS" 3; then
  t_ok "in-publish with PR succeeds"
else
  t_fail "in-publish with PR must succeed"
fi
assert_eq "7" "$(develop_delivery_pr "$WS" 3)" "develop_delivery_pr from active tracker"

write_archived 5 "#11"
if develop_delivery_success "$WS" 5; then
  t_ok "archived resolved entry with PR succeeds"
else
  t_fail "archived resolved entry with PR must succeed"
fi
assert_eq "11" "$(develop_delivery_pr "$WS" 5)" "develop_delivery_pr from archive"

write_active 8 resolved "#3"
if develop_delivery_success "$WS" 8; then
  t_ok "resolved active entry with PR succeeds"
else
  t_fail "resolved active entry with PR must succeed"
fi

write_active 9 in-publish "-"
if develop_delivery_success "$WS" 9; then
  t_fail "in-publish without PR must not succeed"
else
  t_ok "in-publish without PR rejected"
fi

t_finish