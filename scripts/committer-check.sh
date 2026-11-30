#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

# Usage: committer-check.sh <local_issue_id>
#
# Mechanical gate verification for the Committer stage. Performs the objective
# checks (test cache, business-rules presence, reviewer reports, QA evidence,
# status precondition) and prints a structured verdict. The committer AGENT then
# only applies judgment on the verdict instead of re-scanning files — saving tokens.
#
# Exit code: 0 = all hard gates pass (safe to set in-publish);
#            2 = a hard gate failed (do NOT set in-publish);
#            3 = usage/parse error.

# review_report_blocks <report> — returns 0 when the report refuses/blocks;
# 1 when it explicitly approves; 0 when approval cannot be verified (fail closed).
review_report_blocks() {
  local report="$1" anchor text
  anchor=$(awk '
    /^#+[[:space:]]*Verdict/ {l=NR}
    /\*\*Verdict\*\*/ {l=NR}
    END{print l+0}
  ' "$report")
  if [[ "$anchor" -gt 0 ]]; then
    text=$(awk -v s="$anchor" 'NR>=s{print; if (NR>s && /^#{1,3}[[:space:]]/){exit}}' "$report")
  else
    text=$(cat "$report")
  fi
  text=$(printf '%s' "$text" | sed -E \
    's/no unresolved (critical|high)[^.]*\.//gi; s/(does ?not|do ?not|doesn.?t|not) block ?approval[^.]*\./DOES_NOT_BLOCK_APPROVAL./gi')
  if printf '%s' "$text" | grep -qiE \
    'refus|request ?[-_ ]?changes|changes requested|denied|block ?approval|not approved|does+ ?not ?pass|gate does not|minimum required fixes|unresolved (critical|high)'; then
    return 0
  fi
  printf '%s' "$text" | grep -qiE 'APPROVED|APPROVE|PASS|SATISFIED' && return 1
  return 0
}

security_report_blocks() { review_report_blocks "$@"; }

find_review_report() {
  local profile="$1" id="$2" pattern report=""
  for pattern in "${profile}-issue-${id}-" "${profile}-${id}-"; do
    report=$(ls -1t "$PROJECT_ISSUES_DIR"/reviews/${pattern}*.md 2>/dev/null | head -1 || true)
    [[ -n "$report" ]] && break
  done
  printf '%s' "$report"
}

report_links_head() {
  local report="$1" head short12 short7
  head=$(git rev-parse HEAD 2>/dev/null || true)
  [[ -z "$head" || ! -f "$report" ]] && return 0
  short12="${head:0:12}"
  short7="${head:0:7}"
  grep -qF "$head" "$report" && return 0
  [[ -n "$short12" ]] && grep -qF "$short12" "$report" && return 0
  [[ -n "$short7" ]] && grep -qF "$short7" "$report" && return 0
  grep -qiE "HEAD:[[:space:]]*${short7}" "$report" && return 0
  return 1
}

parse_reviewer_profiles() {
  local reviewers="$1"
  REVIEW_PROFILES=()
  if [[ "$reviewers" =~ ^[0-9]+[[:space:]]*\((.+)\)$ ]]; then
    local raw="${BASH_REMATCH[1]}"
    local p
    IFS=',' read -r -a raw_parts <<< "$raw"
    for p in "${raw_parts[@]}"; do
      p=$(echo "$p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
      [[ -n "$p" ]] && REVIEW_PROFILES+=("$p")
    done
  fi
}

ID=${1:-}
if [[ -z "$ID" ]]; then
  echo "Usage: committer-check.sh <id>"
  exit 3
fi

FILE="$PROJECT_ISSUES_FILE"
if [[ ! -f "$FILE" ]]; then
  echo "known_issues.md not found"
  exit 3
fi

SECTION=$(awk -v id="$ID" '
  $0 ~ "^### " id "\\." {found=1}
  found {
    if ($0 ~ /^### [0-9]+\./ && $0 !~ "^### " id "\\.") exit
    print
  }
' "$FILE")
if [[ -z "$SECTION" ]]; then
  echo "GATE: FAIL — issue $ID not found"
  exit 2
fi

STATUS=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- Status:/ {print $2; exit}')
TYPE=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- Type:/ {print $2; exit}')
REVIEWERS=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- Reviewers:/ {print $2; exit}')
BUSRULES=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- Business rules:/ {print $2; exit}')
BASE_BRANCH=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- Base branch:/ {print $2; exit}')
BASE_BRANCH=${BASE_BRANCH:-main}
[[ "$BASE_BRANCH" == "-" ]] && BASE_BRANCH="main"
IN_QA=$(printf '%s\n' "$SECTION" | awk -F': ' '/^- In QA:/ {print $2; exit}')

# Only treat CWD as the delivery git repo when it *is* the toplevel. Fixtures
# under TMPDIR inside a parent checkout must not inherit that parent's HEAD/diff
# (CI often places mktemp dirs under the workspace).
GIT_TOP=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  GIT_TOP=$(git rev-parse --show-toplevel 2>/dev/null || true)
fi
CWD_TOP=$(pwd -P)
OWN_GIT=0
if [[ -n "$GIT_TOP" && "$GIT_TOP" == "$CWD_TOP" ]]; then
  OWN_GIT=1
fi

HEAD_SHA=""
if [[ "$OWN_GIT" -eq 1 ]]; then
  HEAD_SHA=$(git rev-parse HEAD 2>/dev/null || true)
fi
FINGERPRINT=""
if [[ -x "$SCRIPTS_DIR/test-runner.sh" ]]; then
  FINGERPRINT=$(bash "$SCRIPTS_DIR/test-runner.sh" --status 2>/dev/null \
    | awk '/^[[:space:]]+fingerprint:/{print $2; exit}' || true) || true
fi

echo "=== Committer gate check: #$ID ==="
echo "Status: ${STATUS:-(unknown)}"
[[ -n "$HEAD_SHA" ]] && echo "HEAD: $HEAD_SHA"
[[ -n "$FINGERPRINT" ]] && echo "Fingerprint: $FINGERPRINT"

FAIL=0

if [[ "$STATUS" != "in-review" && "$STATUS" != "in-qa" ]]; then
  echo "GATE: FAIL — status '$STATUS' (expected in-review/in-qa before publish)"
  FAIL=1
fi

if [[ "$OWN_GIT" -eq 1 ]] && git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
  if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null; then
    echo "GATE: FAIL — uncommitted changes; commit and push before publish"
    FAIL=1
  fi
  DIFF_NAMES=$(git diff --name-only "$BASE_BRANCH...HEAD" 2>/dev/null || true)
  if [[ -z "${DIFF_NAMES//$'\n'/}" ]]; then
    echo "GATE: FAIL — no committed diff against '$BASE_BRANCH'"
    FAIL=1
  fi
fi

# Test-cache gate (issue #239): in a repo with no test surface (no runner
# detected, or a runner marker without a runnable test script) test-runner
# --check exits 0 with a 'no test surface' marker — the gate is SKIPPED, not
# failed. With a real runner, --check exits 0 only on a fresh passing cache
# (PASS) and 3 otherwise (MISSING → FAIL).
TEST_OUT="$("$SCRIPTS_DIR/test-runner.sh" --check 2>&1)" && TEST_RC=0 || TEST_RC=$?
if [[ "$TEST_RC" -eq 0 ]]; then
  if printf '%s' "$TEST_OUT" | grep -q 'no test surface'; then
    echo "Tests: no test surface (skipped)"
  else
    echo "Tests cache: PASS (fresh cache)"
  fi
else
  echo "Tests cache: MISSING — run test-runner --run before publish"
  FAIL=1
fi

if [[ "$TYPE" == "feat" ]]; then
  if [[ -z "$BUSRULES" || "$BUSRULES" == "-" ]]; then
    echo "GATE: FAIL — feat without Business rules"
    FAIL=1
  else
    echo "Business rules: present"
  fi
fi

parse_reviewer_profiles "${REVIEWERS:-}"
for profile in "${REVIEW_PROFILES[@]}"; do
  REPORT=$(find_review_report "$profile" "$ID")
  if [[ -z "$REPORT" ]]; then
    echo "GATE: FAIL — reviewer profile '$profile' set but no issue-scoped report (expected reviews/${profile}-issue-${ID}-*.md)"
    FAIL=1
    continue
  fi
  if review_report_blocks "$REPORT"; then
    echo "GATE: FAIL — $profile report refuses approval ($REPORT)"
    FAIL=1
    continue
  fi
  if [[ -n "$HEAD_SHA" ]] && ! report_links_head "$REPORT"; then
    echo "GATE: FAIL — $profile report not linked to current HEAD ($REPORT)"
    FAIL=1
    continue
  fi
  echo "EVIDENCE: profile=$profile issue=$ID head=${HEAD_SHA:-unknown} fingerprint=${FINGERPRINT:-na} report=$REPORT verdict=approved"
done

# Post-review QA analyst evidence when the issue reached in-qa (timestamp set).
if [[ -n "$IN_QA" && "$IN_QA" != "-" ]]; then
  QA_REPORT=""
  for pattern in "quality-analyst-issue-${ID}-" "qa-analyst-issue-${ID}-" "qa-post-${ID}-"; do
    QA_REPORT=$(ls -1t "$PROJECT_ISSUES_DIR"/reviews/${pattern}*.md 2>/dev/null | head -1 || true)
    [[ -n "$QA_REPORT" ]] && break
  done
  if [[ -z "$QA_REPORT" ]]; then
    echo "GATE: FAIL — QA phase recorded but no QA analyst report (quality-analyst-issue-${ID}-*.md)"
    FAIL=1
  elif review_report_blocks "$QA_REPORT"; then
    echo "GATE: FAIL — QA analyst report refuses approval ($QA_REPORT)"
    FAIL=1
  elif [[ -n "$HEAD_SHA" ]] && ! report_links_head "$QA_REPORT"; then
    echo "GATE: FAIL — QA report not linked to current HEAD ($QA_REPORT)"
    FAIL=1
  else
    echo "EVIDENCE: profile=quality-analyst issue=$ID head=${HEAD_SHA:-unknown} fingerprint=${FINGERPRINT:-na} report=$QA_REPORT verdict=approved"
  fi
fi

if [[ "$FAIL" -eq 0 ]]; then
  echo "VERDICT: PASS — safe to transition -> in-publish"
  exit 0
else
  echo "VERDICT: FAIL — do NOT set in-publish; route back through review loop"
  exit 2
fi