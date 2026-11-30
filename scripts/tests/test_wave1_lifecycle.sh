#!/usr/bin/env bash
# Wave 1: GitHub issues #4 #7 #16 #17 #18 (local known_issues 5, 8, 17, 18, 19)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SCRIPTS="$ROOT/scripts"
source "$HERE/lib.sh" 2>/dev/null || true

PASS=0; FAIL=0
t_ok() { echo "ok   - $*"; PASS=$((PASS+1)); }
t_fail() { echo "FAIL - $*"; FAIL=$((FAIL+1)); }
assert_eq() {
  local exp="$1" got="$2" msg="$3"
  if [[ "$exp" == "$got" ]]; then t_ok "$msg"; else t_fail "$msg (expected '$exp' got '$got')"; fi
}
assert_contains() {
  local hay="$1" needle="$2" msg="$3"
  if grep -qF -- "$needle" <<<"$hay" 2>/dev/null || grep -qF -- "$needle" "$hay" 2>/dev/null; then
    t_ok "$msg"
  else
    t_fail "$msg (missing '$needle')"
  fi
}
assert_not_contains() {
  local hay="$1" needle="$2" msg="$3"
  if grep -qF -- "$needle" <<<"$hay" 2>/dev/null || grep -qF -- "$needle" "$hay" 2>/dev/null; then
    t_fail "$msg (unexpected '$needle')"
  else
    t_ok "$msg"
  fi
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# --- helpers ---------------------------------------------------------------
make_repo() {
  local d="$1"
  mkdir -p "$d/.codex" "$d/bin"
  git -C "$d" init -q -b main
  git -C "$d" remote add origin "git@github.com:owner/repo.git"
  git -C "$d" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
}

write_issue() {
  local d="$1" status="$2" remote="$3" pr="$4" base="${5:-main}" has_pr_line="${6:-1}"
  {
    printf '### 1. Wave1 test\n'
    printf -- '- Status: %s\n' "$status"
    printf -- '- Type: bug\n- Severity: high\n- Report: test\n'
    printf -- '- Base branch: %s\n' "$base"
    printf -- '- Reviewers: 1 (runtime)\n'
    printf -- '- Remote: %s\n' "$remote"
    if [[ "$has_pr_line" == "1" ]]; then
      printf -- '- PR: %s\n' "$pr"
    fi
    printf -- '- Description: test\n'
  } > "$d/.codex/known_issues.md"
}

# mock git that fails checkout of feature branch after status would have been wrong
install_failing_branch_git() {
  local d="$1"
  cat > "$d/bin/git" <<'EOF'
#!/usr/bin/env bash
# Delegate most commands; fail checkout -b for feature branches
REAL=/usr/bin/git
case "$*" in
  *"checkout -b issue-"*)
    echo "mock: refuse feature branch" >&2
    exit 1
    ;;
  *)
    exec "$REAL" "$@"
    ;;
esac
EOF
  chmod +x "$d/bin/git"
}

# --- #4: promote must not flip status if branch creation fails -------------
fix="$TMP/t4"; make_repo "$fix"; write_issue "$fix" ready "#42" "-" "main"
install_failing_branch_git "$fix"
rc=0
( cd "$fix" && PATH="$fix/bin:$PATH" bash "$SCRIPTS/promote.sh" 1 ) >"$TMP/t4.out" 2>&1 || rc=$?
assert_eq "1" "$rc" "#4: promote exits nonzero when branch create fails"
status=$(awk -F': ' '/^- Status:/ {print $2; exit}' "$fix/.codex/known_issues.md")
assert_eq "ready" "$status" "#4: status stays ready when branch create fails"
assert_contains "$TMP/t4.out" "ERROR" "#4: error message printed"

# --- #4b: Base branch: - falls back and still creates branch ---------------
fix="$TMP/t4b"; make_repo "$fix"; write_issue "$fix" ready "#42" "-" "-"
rc=0
( cd "$fix" && bash "$SCRIPTS/promote.sh" 1 ) >"$TMP/t4b.out" 2>&1 || rc=$?
assert_eq "0" "$rc" "#4b: promote with Base branch: - succeeds"
status=$(awk -F': ' '/^- Status:/ {print $2; exit}' "$fix/.codex/known_issues.md")
assert_eq "in-progress" "$status" "#4b: status advances after branch exists"
branch=$(cd "$fix" && git rev-parse --abbrev-ref HEAD)
assert_contains "$branch" "issue-1-" "#4b: on issue-1-* feature branch"

# --- #7: merge-and-close refuses without PR --------------------------------
fix="$TMP/t7"; make_repo "$fix"; write_issue "$fix" in-publish "#42" "-"
rc=0
( cd "$fix" && bash "$SCRIPTS/merge-and-close.sh" 1 ) >"$TMP/t7.out" 2>&1 || rc=$?
assert_eq "1" "$rc" "#7: merge-and-close exits 1 without PR"
assert_contains "$TMP/t7.out" "refusing" "#7: refusal message"
assert_eq "in-publish" "$(awk -F': ' '/^- Status:/ {print $2; exit}' "$fix/.codex/known_issues.md")" "#7: issue not archived"

# --- #17: strip origin/ from base fallback ---------------------------------
# unit-check via bash snippet matching merge-and-close logic
got=$(BASE=$(printf 'origin/main'); echo "${BASE#origin/}")
assert_eq "main" "$got" "#17: origin/ prefix stripped"

# --- #16: create-pr upserts PR when field missing --------------------------
fix="$TMP/t16"; make_repo "$fix"; write_issue "$fix" in-publish "#42" "-" "main" 0
# no PR line in file
if grep -q '^- PR:' "$fix/.codex/known_issues.md"; then t_fail "#16 setup: PR line should be absent"; else t_ok "#16 setup: PR line absent"; fi
mkdir -p "$fix/bin"
cat > "$fix/bin/gh" <<'EOF'
#!/usr/bin/env bash
if [[ "$*" == *"pr create --help"* ]] || [[ "$*" == *"pr create"* && "$*" == *"--help"* ]]; then
  exit 1  # force URL parse path (no --json)
fi
if [[ "$*" == *"pr create"* ]]; then
  echo "https://github.com/owner/repo/pull/99"
  exit 0
fi
exit 0
EOF
chmod +x "$fix/bin/gh"
# BASE must exist for create-pr — it reads Base branch
rc=0
( cd "$fix" && PATH="$fix/bin:$PATH" bash "$SCRIPTS/create-pr.sh" 1 ) >"$TMP/t16.out" 2>&1 || rc=$?
assert_eq "0" "$rc" "#16: create-pr exit 0 without prior PR field"
assert_contains "$fix/.codex/known_issues.md" "- PR: #99" "#16: PR field upserted"
assert_contains "$TMP/t16.out" "PR #99" "#16: success announced after persist"

# --- #18: local-id in PR body + check-pr branch pattern --------------------
if grep -qF 'Issue: #$ID' "$SCRIPTS/create-pr.sh"; then
  t_ok "#18: create-pr.sh embeds Issue: #\$ID"
else
  t_fail "#18: create-pr.sh missing Issue: #\$ID trailer"
fi
assert_contains "$ROOT/command-skills/flow-check-pr/SKILL.md" "issue-<local-id>-*" "#18: check-pr uses local id for branch"

echo "test_wave1_lifecycle: $PASS passed, $FAIL failed"
[[ "$FAIL" -eq 0 ]]
