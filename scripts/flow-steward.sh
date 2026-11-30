#!/usr/bin/env bash
# Short memory + loop retro for discovery, develop, and develop-full.
# lessons --flow NAME
# record --flow NAME --step STEP --result ok|fail|fix|blocked --class CLASS --note TEXT
# retro  --flow NAME --step STEP --result … --class … --note … \
#        [--tokens T] [--skills T] [--perms T] [--integrations T] [--practice T]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEDGER="${FLOW_STEWARD_LEDGER:-$ROOT/.local/steward/ledger.jsonl}"
RETRO_DIR="${FLOW_STEWARD_RETRO_DIR:-$ROOT/.local/steward/retros}"
cmd="${1:-}"
shift || true

flow=""
step=""
result=""
class=""
note=""
tokens=""
skills=""
perms=""
integrations=""
practice=""

usage() {
  echo "usage: flow-steward.sh lessons --flow NAME" >&2
  echo "       flow-steward.sh record --flow NAME --step STEP --result ok|fail|fix|blocked --class CLASS --note TEXT" >&2
  echo "       flow-steward.sh retro  --flow NAME --step STEP --result … --class CLASS --note TEXT [--tokens T] [--skills T] [--perms T] [--integrations T] [--practice T]" >&2
  exit 2
}

[[ -n "$cmd" ]] || usage
while [[ $# -gt 0 ]]; do
  case "$1" in
    --flow) flow="${2:-}"; shift 2 ;;
    --step) step="${2:-}"; shift 2 ;;
    --result) result="${2:-}"; shift 2 ;;
    --class) class="${2:-}"; shift 2 ;;
    --note) note="${2:-}"; shift 2 ;;
    --tokens) tokens="${2:-}"; shift 2 ;;
    --skills) skills="${2:-}"; shift 2 ;;
    --perms) perms="${2:-}"; shift 2 ;;
    --integrations) integrations="${2:-}"; shift 2 ;;
    --practice) practice="${2:-}"; shift 2 ;;
    *) usage ;;
  esac
done

case "$flow" in
  discovery|develop|develop-full) ;;
  *) echo "flow must be discovery, develop, or develop-full" >&2; exit 2 ;;
esac

export FLOW_STEWARD_LEDGER="$LEDGER"
export FLOW_STEWARD_RETRO_DIR="$RETRO_DIR"
export FLOW_STEWARD_CMD="$cmd"
export FLOW_STEWARD_FLOW="$flow"
export FLOW_STEWARD_STEP="$step"
export FLOW_STEWARD_RESULT="$result"
export FLOW_STEWARD_CLASS="$class"
export FLOW_STEWARD_NOTE="$note"
export FLOW_STEWARD_TOKENS="$tokens"
export FLOW_STEWARD_SKILLS="$skills"
export FLOW_STEWARD_PERMS="$perms"
export FLOW_STEWARD_INTEGRATIONS="$integrations"
export FLOW_STEWARD_PRACTICE="$practice"

python3 - <<'PY'
import json, os, sys
from datetime import datetime, timezone
from pathlib import Path

ledger = Path(os.environ["FLOW_STEWARD_LEDGER"])
cmd = os.environ["FLOW_STEWARD_CMD"]
flow = os.environ["FLOW_STEWARD_FLOW"]

if cmd == "lessons":
    if ledger.is_file():
        rows = []
        for line in ledger.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                row = json.loads(line)
            except json.JSONDecodeError:
                continue
            if row.get("flow") == flow and row.get("result") in ("fix", "blocked"):
                rows.append(row)
        for row in rows[-8:]:
            note = (row.get("note") or "").replace("\n", " ")[:160]
            print(f"{row.get('result')} {row.get('class')}: {note}")
    raise SystemExit(0)

if cmd not in ("record", "retro"):
    raise SystemExit(2)

result = os.environ["FLOW_STEWARD_RESULT"]
if result not in ("ok", "fail", "fix", "blocked"):
    print("bad result", file=sys.stderr)
    raise SystemExit(2)
cls = os.environ["FLOW_STEWARD_CLASS"][:80]
if not cls:
    print("class required", file=sys.stderr)
    raise SystemExit(2)

row = {
    "ts": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "flow": flow,
    "step": os.environ["FLOW_STEWARD_STEP"][:80],
    "result": result,
    "class": cls,
    "note": os.environ["FLOW_STEWARD_NOTE"].replace("\n", " ")[:240],
}
if cmd == "retro":
    for key, env in (
        ("tokens", "FLOW_STEWARD_TOKENS"),
        ("skills", "FLOW_STEWARD_SKILLS"),
        ("perms", "FLOW_STEWARD_PERMS"),
        ("integrations", "FLOW_STEWARD_INTEGRATIONS"),
        ("practice", "FLOW_STEWARD_PRACTICE"),
    ):
        val = (os.environ.get(env) or "").replace("\n", " ").strip()
        if val:
            row[key] = val[:160]

ledger.parent.mkdir(parents=True, exist_ok=True)
with ledger.open("a", encoding="utf-8") as handle:
    handle.write(json.dumps(row, ensure_ascii=False) + "\n")

if cmd == "retro":
    retro_dir = Path(os.environ["FLOW_STEWARD_RETRO_DIR"])
    retro_dir.mkdir(parents=True, exist_ok=True)
    stamp = row["ts"].replace(":", "").replace("-", "")
    path = retro_dir / f"{stamp}-{flow}-{cls.replace(' ', '_')[:40]}.md"
    lines = [
        f"# Loop retro — {flow}",
        "",
        f"- When: {row['ts']}",
        f"- Step: {row['step']}",
        f"- Result: {row['result']}",
        f"- Class: {row['class']}",
        f"- Note: {row['note']}",
        "",
        "| Lens | Finding |",
        "| --- | --- |",
        f"| Tokens / cost | {row.get('tokens', '—')} |",
        f"| Skills / agents | {row.get('skills', '—')} |",
        f"| Permissions | {row.get('perms', '—')} |",
        f"| Integrations | {row.get('integrations', '—')} |",
        f"| Best practice | {row.get('practice', '—')} |",
        "",
    ]
    path.write_text("\n".join(lines), encoding="utf-8")
    print(f"recorded retro={path}")
else:
    print("recorded")
PY
