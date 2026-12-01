#!/usr/bin/env bash
# codex-token-snapshot.sh — Read Codex thread token usage (fail-soft).
# Usage:
#   codex-token-snapshot.sh [--json] [--thread ID]
# Env:
#   CODEX_THREAD_ID / FLOW_CODEX_THREAD_ID — preferred thread
#   FLOW_CODEX_STATE_DB — override path to state sqlite (tests)
# Always exits 0. Prints JSON {"available":bool,...}.
set -uo pipefail

JSON=1
THREAD=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --json) JSON=1; shift ;;
    --plain) JSON=0; shift ;;
    --thread) THREAD="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: codex-token-snapshot.sh [--json|--plain] [--thread ID]" >&2
      exit 0 ;;
    *) echo "Unknown flag: $1" >&2; exit 0 ;;
  esac
done

STATE_DB="${FLOW_CODEX_STATE_DB:-$HOME/.codex/state_5.sqlite}"
THREAD="${THREAD:-${FLOW_CODEX_THREAD_ID:-${CODEX_THREAD_ID:-}}}"

export CTS_DB="$STATE_DB" CTS_THREAD="$THREAD" CTS_JSON="$JSON"
python3 - <<'PY'
import json, os, sqlite3, sys
from pathlib import Path

db = Path(os.environ.get("CTS_DB") or "")
thread = (os.environ.get("CTS_THREAD") or "").strip()
out = {"available": False, "total": None, "input": None, "output": None, "thread": thread or None}

def emit(obj):
    print(json.dumps(obj, ensure_ascii=False))
    raise SystemExit(0)

if not db.is_file():
    emit(out)

try:
    con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
except Exception:
    emit(out)

try:
    cols = {r[1] for r in con.execute("pragma table_info(threads)").fetchall()}
    if "tokens_used" not in cols:
        emit(out)
    row = None
    if thread:
        row = con.execute(
            "select id, tokens_used, rollout_path from threads where id = ? limit 1",
            (thread,),
        ).fetchone()
    if row is None:
        # Prefer most recently updated thread with tokens
        row = con.execute(
            "select id, tokens_used, rollout_path from threads "
            "where tokens_used is not null order by updated_at_ms desc limit 1"
        ).fetchone()
    if row is None:
        emit(out)
    tid, total, rollout = row[0], row[1], row[2] if len(row) > 2 else None
    out["thread"] = tid
    try:
        out["total"] = int(total) if total is not None else None
    except (TypeError, ValueError):
        out["total"] = None

    # Optional finer input/output from last token_usage_record in rollout
    inp = outp = None
    if rollout and Path(str(rollout)).is_file():
        try:
            with open(rollout, encoding="utf-8", errors="ignore") as fh:
                # read last ~200 lines for efficiency
                lines = fh.readlines()[-200:]
            for line in reversed(lines):
                if "token_usage_record" not in line and "thread_token_usage" not in line:
                    continue
                try:
                    ev = json.loads(line)
                except json.JSONDecodeError:
                    continue
                payload = ev.get("payload") or {}
                usage = payload.get("thread_token_usage") or payload.get("usage")
                if isinstance(usage, dict):
                    inp = usage.get("input_tokens")
                    outp = usage.get("output_tokens")
                    if out["total"] is None and usage.get("total_tokens") is not None:
                        out["total"] = int(usage["total_tokens"])
                    break
        except OSError:
            pass
    out["input"] = int(inp) if inp is not None else None
    out["output"] = int(outp) if outp is not None else None
    out["available"] = out["total"] is not None or out["input"] is not None
finally:
    try:
        con.close()
    except Exception:
        pass

emit(out)
PY
