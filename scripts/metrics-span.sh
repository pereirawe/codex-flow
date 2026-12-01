#!/usr/bin/env bash
# metrics-span.sh — Preferred metrics API: begin/end a timed span with optional token delta.
# Usage:
#   SPAN=$(metrics-span.sh begin --flow NAME --issue ID --step STEP [--batch B] [--profile P])
#   metrics-span.sh end --span "$SPAN" [--result ok|fail|skip] [--agents a,b] [--model M]
#   metrics-span.sh abort --span "$SPAN"
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMD="${1:-}"
shift || true

usage() {
  echo "usage: metrics-span.sh begin --flow NAME --issue ID --step STEP [--batch B] [--profile P]" >&2
  echo "       metrics-span.sh end   --span ID [--result ok|fail|skip] [--agents a,b] [--model M]" >&2
  echo "       metrics-span.sh abort --span ID" >&2
  exit 2
}

[[ -n "$CMD" ]] || usage

FLOW=""; ISSUE=""; STEP=""; BATCH=""; PROFILE=""
SPAN=""; RESULT="ok"; AGENTS=""; MODEL=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --flow) FLOW="$2"; shift 2 ;;
    --issue) ISSUE="$2"; shift 2 ;;
    --step) STEP="$2"; shift 2 ;;
    --batch) BATCH="$2"; shift 2 ;;
    --profile) PROFILE="$2"; shift 2 ;;
    --span) SPAN="$2"; shift 2 ;;
    --result) RESULT="$2"; shift 2 ;;
    --agents) AGENTS="$2"; shift 2 ;;
    --model) MODEL="$2"; shift 2 ;;
    *) usage ;;
  esac
done

SPANS_DIR="$PROJECT_ISSUES_DIR/metrics/spans"
mkdir -p "$SPANS_DIR"

case "$CMD" in
  begin)
    [[ -n "$FLOW" && -n "$ISSUE" && -n "$STEP" ]] || usage
    # Validate early (same rules as metrics-record)
    if [[ "$ISSUE" == "0" && ( "$FLOW" == "develop" || "$FLOW" == "develop-full" ) ]]; then
      echo "metrics-span: --issue 0 forbidden for $FLOW" >&2
      exit 2
    fi
    if [[ "$ISSUE" == "0" && ( "$FLOW" != "discovery" || "$STEP" != "route" ) ]]; then
      echo "metrics-span: --issue 0 only allowed for discovery --step route" >&2
      exit 2
    fi
    SPAN_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$-$RANDOM"
    STARTED="$(date -u +%Y-%m-%dT%H:%M:%S)"
    SNAP="$("$HERE/codex-token-snapshot.sh" --json 2>/dev/null || echo '{"available":false}')"
    export MS_PATH="$SPANS_DIR/$SPAN_ID.json"
    export MS_ID="$SPAN_ID" MS_FLOW="$FLOW" MS_ISSUE="$ISSUE" MS_STEP="$STEP"
    export MS_BATCH="$BATCH" MS_PROFILE="$PROFILE" MS_STARTED="$STARTED" MS_SNAP="$SNAP"
    python3 - <<'PY'
import json, os
from pathlib import Path
snap = {}
try:
    snap = json.loads(os.environ.get("MS_SNAP") or "{}")
except json.JSONDecodeError:
    snap = {"available": False}
row = {
    "span_id": os.environ["MS_ID"],
    "flow": os.environ["MS_FLOW"],
    "issue": int(os.environ["MS_ISSUE"]),
    "step": os.environ["MS_STEP"],
    "batch": (os.environ.get("MS_BATCH") or "").strip() or None,
    "profile": (os.environ.get("MS_PROFILE") or "").strip() or None,
    "started": os.environ["MS_STARTED"],
    "token_start": snap,
}
Path(os.environ["MS_PATH"]).write_text(json.dumps(row, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(os.environ["MS_ID"])
PY
    ;;
  end)
    [[ -n "$SPAN" ]] || usage
    STATE="$SPANS_DIR/$SPAN.json"
    [[ -f "$STATE" ]] || { echo "metrics-span: span not found: $SPAN" >&2; exit 2; }
    ENDED="$(date -u +%Y-%m-%dT%H:%M:%S)"
    SNAP_END="$("$HERE/codex-token-snapshot.sh" --json 2>/dev/null || echo '{"available":false}')"
    export MS_STATE="$STATE" MS_ENDED="$ENDED" MS_SNAP_END="$SNAP_END"
    export MS_RESULT="$RESULT" MS_AGENTS="$AGENTS" MS_MODEL="$MODEL" MS_REC="$HERE/metrics-record.sh"
    python3 - <<'PY'
import json, os, subprocess
from datetime import datetime
from pathlib import Path

state_path = Path(os.environ["MS_STATE"])
st = json.loads(state_path.read_text(encoding="utf-8"))
ended = os.environ["MS_ENDED"]
started = st.get("started") or ended

def parse(s):
    s = s.replace("Z", "+00:00")
    if len(s) == 16:
        s = s + ":00+00:00"
    if s.endswith("+00:00") or (len(s) > 19 and ("+" in s[19:] or s.endswith("Z"))):
        return datetime.fromisoformat(s.replace("Z", "+00:00"))
    # naive UTC
    return datetime.fromisoformat(s)

wall = None
try:
    wall = int((parse(ended) - parse(started)).total_seconds() * 1000)
    if wall < 0:
        wall = 0
except Exception:
    wall = None

snap_start = st.get("token_start") or {}
try:
    snap_end = json.loads(os.environ.get("MS_SNAP_END") or "{}")
except json.JSONDecodeError:
    snap_end = {}

def delta(a, b):
    if a is None or b is None:
        return None
    try:
        d = int(b) - int(a)
        return d if d >= 0 else None
    except (TypeError, ValueError):
        return None

in_tok = delta(snap_start.get("input"), snap_end.get("input"))
out_tok = delta(snap_start.get("output"), snap_end.get("output"))
# Prefer total delta when input/output missing
if in_tok is None and out_tok is None:
    total_d = delta(snap_start.get("total"), snap_end.get("total"))
    if total_d is not None:
        in_tok = total_d  # store as input_tokens proxy when only total known
        out_tok = None

cmd = [
    os.environ["MS_REC"],
    "--issue", str(st["issue"]),
    "--flow", st["flow"],
    "--step", st["step"],
    "--started", started,
    "--ended", ended,
    "--result", os.environ.get("MS_RESULT") or "ok",
]
if wall is not None:
    cmd.extend(["--wall-ms", str(wall)])
if st.get("batch"):
    cmd.extend(["--batch", st["batch"]])
if st.get("profile"):
    cmd.extend(["--profile", st["profile"]])
if in_tok is not None:
    cmd.extend(["--input-tokens", str(in_tok)])
if out_tok is not None:
    cmd.extend(["--output-tokens", str(out_tok)])
agents = (os.environ.get("MS_AGENTS") or "").strip()
if agents:
    cmd.extend(["--agents", agents])
model = (os.environ.get("MS_MODEL") or "").strip()
if model:
    cmd.extend(["--model", model])

subprocess.check_call(cmd)
# archive span state
archive = state_path.parent / "done"
archive.mkdir(exist_ok=True)
st["ended"] = ended
st["token_end"] = snap_end
st["wall_ms"] = wall
(archive / state_path.name).write_text(json.dumps(st, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
state_path.unlink(missing_ok=True)
print(st.get("span_id") or state_path.stem)
PY
    ;;
  abort)
    [[ -n "$SPAN" ]] || usage
    STATE="$SPANS_DIR/$SPAN.json"
    if [[ -f "$STATE" ]]; then
      mkdir -p "$SPANS_DIR/aborted"
      mv "$STATE" "$SPANS_DIR/aborted/$SPAN.json"
    fi
    echo "aborted $SPAN"
    ;;
  *)
    usage
    ;;
esac
