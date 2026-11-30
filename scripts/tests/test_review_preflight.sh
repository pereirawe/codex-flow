#!/usr/bin/env bash
# test_review_preflight.sh — gates for issue #5: empty diff and dirty worktree.

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib.sh"
t_begin "test_review_preflight"

PF="$HERE/../review-preflight.sh"
[[ -x "$PF" ]] || PF="$HERE/../review-preflight.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/out.txt"

seed_issue() {
  local dir="$1"
  mkdir -p "$dir/.codex"
  cat >"$dir/.codex/known_issues.md" <<'EOF'
## Known Issues

### 7. Bug: preflight empty diff
- Status: in-review
- Type: bug
- Severity: medium
- Priority: medium
- Base branch: main
- Reviewers: 1 (runtime)
- Business rules: none
EOF
}

setup_git() {
  local dir="$1"
  (
    cd "$dir"
    git init -q
    git config user.email "t@test.local"
    git config user.name "Test"
    echo base > README.md
    git add README.md
    git commit -q -m "base"
    git branch -M main
  )
}

# t01 — empty committed diff exits 2
t1="$TMP/t1-empty"
mkdir -p "$t1"
seed_issue "$t1"
setup_git "$t1"
rc=0
( cd "$t1" && bash "$PF" 7 runtime ) >"$OUT" 2>&1 || rc=$?
assert_eq "2" "$rc" "t01: empty diff rejects preflight"
assert_contains "$OUT" "no committed diff" "t01: empty diff message"

# t02 — dirty worktree exits 2
t2="$TMP/t2-dirty"
mkdir -p "$t2"
seed_issue "$t2"
setup_git "$t2"
echo dirty >> "$t2/README.md"
rc=0
( cd "$t2" && bash "$PF" 7 runtime ) >"$OUT" 2>&1 || rc=$?
assert_eq "2" "$rc" "t02: dirty worktree rejects preflight"
assert_contains "$OUT" "uncommitted changes" "t02: dirty worktree message"

# t03 — committed diff succeeds and records HEAD
t3="$TMP/t3-ok"
mkdir -p "$t3"
seed_issue "$t3"
setup_git "$t3"
(
  cd "$t3"
  git checkout -q -b issue-7-slug
  echo change > delta.txt
  git add delta.txt
  git commit -q -m "deliver"
)
rc=0
( cd "$t3" && bash "$PF" 7 runtime ) >"$OUT" 2>&1 || rc=$?
assert_eq "0" "$rc" "t03: committed diff allows preflight"
head="$(git -C "$t3" rev-parse HEAD)"
assert_contains "$t3/.codex/preflight/review-7-runtime.md" "$head" "t03: preflight records HEAD"

t_finish