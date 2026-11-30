#!/usr/bin/env bash
# Wave 4: GitHub issues #8 #9 #10 #11 (local known_issues 9, 10, 11, 12)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SCRIPTS="$ROOT/scripts"
SHARED="$SCRIPTS/shared/html-to-pdf.sh"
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

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# --- #8: create-pr preserves multiline issue fields in PR body ---------------
fix="$TMP/t8"
mkdir -p "$fix/.codex" "$fix/bin"
git -C "$fix" init -q -b main
git -C "$fix" remote add origin "git@github.com:owner/repo.git"
git -C "$fix" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
cat > "$fix/.codex/known_issues.md" <<'EOF'
### 1. Multiline PR body test
- Status: in-publish
- Type: bug
- Severity: high
- Report: test
- Base branch: main
- Reviewers: 1 (runtime)
- Remote: #8
- Description: first line of description
second line must appear in PR
- Impact: -
- Business rules: rule one
rule two continues
- Acceptance criteria: criterion A
criterion B
- Tests: test step one
test step two
- Suggested fix: -
EOF

BODY_OUT="$TMP/pr-body.txt"
cat > "$fix/bin/gh" <<EOF
#!/usr/bin/env bash
if [[ "\$*" == *"pr create"* ]]; then
  args=("\$@")
  for ((i=0; i<\${#args[@]}; i++)); do
  if [[ "\${args[i]}" == "--body" ]]; then
    printf '%s' "\${args[i+1]}" >"$BODY_OUT"
  fi
  done
  echo "https://github.com/owner/repo/pull/88"
  exit 0
fi
exit 1
EOF
chmod +x "$fix/bin/gh"

rc=0
( cd "$fix" && PATH="$fix/bin:$PATH" bash "$SCRIPTS/create-pr.sh" 1 ) >"$TMP/t8.out" 2>&1 || rc=$?
assert_eq "0" "$rc" "#8: create-pr exit 0 with multiline fields"
assert_contains "$BODY_OUT" "second line must appear in PR" "#8: Description continuation in PR body"
assert_contains "$BODY_OUT" "rule two continues" "#8: Business rules continuation"
assert_contains "$BODY_OUT" "criterion B" "#8: Acceptance criteria continuation"
assert_contains "$BODY_OUT" "test step two" "#8: Tests continuation"

# --- #10: LibreOffice fallback keeps pre-existing HTML in output dir ---------
cat > "$TMP/doc.html" <<'HTMLEOF'
<!DOCTYPE html><html><body><p>render me</p></body></html>
HTMLEOF
USER_HTML="$TMP/out/doc.html"
mkdir -p "$TMP/out"
printf 'USER OWNED CONTENT' >"$USER_HTML"

MOCK_DIR="$TMP/mockbin"
mkdir -p "$MOCK_DIR"
cat > "$MOCK_DIR/libreoffice" <<'EOF'
#!/usr/bin/env bash
outdir=""; html=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --outdir) outdir="$2"; shift 2 ;;
    *.html) html="$1"; shift ;;
    *) shift ;;
  esac
done
base="$(basename "$html" .html)"
: >"$outdir/$base.pdf"
printf '%%PDF-1.4 mock' >>"$outdir/$base.pdf"
exit 0
EOF
chmod +x "$MOCK_DIR/libreoffice"

set +e
PATH="$MOCK_DIR:$PATH" bash "$SHARED" "$TMP/doc.html" "$TMP/out/result.pdf" libreoffice >/dev/null 2>&1
rc_lo=$?
set -e
assert_eq "0" "$rc_lo" "#10: LibreOffice mock renders PDF"
assert_eq "USER OWNED CONTENT" "$(cat "$USER_HTML")" "#10: existing user HTML untouched"
assert_eq "1" "$(test -s "$TMP/out/result.pdf" && echo 1 || echo 0)" "#10: PDF written to target path"

# --- #11: backup propagates rsync failure, does not update latest ------------
SRC="$TMP/backup-src"
mkdir -p "$SRC"
printf 'seed\n' >"$SRC/file.txt"
cat > "$MOCK_DIR/rsync" <<'EOF'
#!/usr/bin/env bash
exit 23
EOF
chmod +x "$MOCK_DIR/rsync"

rc=0
PATH="$MOCK_DIR:$PATH" bash "$SCRIPTS/backup.sh" "$SRC" testbk >"$TMP/t11.out" 2>&1 || rc=$?
assert_eq "1" "$rc" "#11: backup exits non-zero when rsync fails"
assert_contains "$TMP/t11.out" "rsync failed" "#11: error reported"
if [[ -L "$SRC/testbk_latest" ]]; then
  t_fail "#11: latest symlink must not be created on rsync failure"
else
  t_ok "#11: latest symlink not updated on failure"
fi

# --- #9: metadata() parses folded YAML description (Python) ----------------
python3 - <<'PY' "$ROOT/scripts/flowctl.py"
import importlib.util, sys
from pathlib import Path
spec = importlib.util.spec_from_file_location('flowctl', sys.argv[1])
flow = importlib.util.module_from_spec(spec)
spec.loader.exec_module(flow)
text = """---
name: folded-skill
description: >-
  Line one of the real description
  line two must be included
---

Body here.
"""
meta, body = flow.metadata(text)
assert meta.get('name') == 'folded-skill', meta
desc = meta.get('description', '')
assert 'Line one' in desc and 'line two' in desc, repr(desc)
assert desc.strip() != '>-', repr(desc)
print('ok')
PY
assert_eq "0" "$?" "#9: folded YAML description parsed by metadata()"

echo "test_wave4_tooling: $PASS passed, $FAIL failed"
[[ "$FAIL" -eq 0 ]]