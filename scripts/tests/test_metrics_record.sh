#!/usr/bin/env bash
# test_metrics_record.sh — JSONL append, batch, issue-0 rules, span, cost attribution.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib.sh"
t_begin "test_metrics_record"

REC="$HERE/../metrics-record.sh"
COST="$HERE/../flow-issue-cost.sh"
SPAN="$HERE/../metrics-span.sh"
SNAP="$HERE/../codex-token-snapshot.sh"
[[ -f "$REC" ]] || { t_fail "metrics-record.sh missing"; t_finish; exit 1; }
[[ -f "$COST" ]] || { t_fail "flow-issue-cost.sh missing"; t_finish; exit 1; }
[[ -f "$SPAN" ]] || { t_fail "metrics-span.sh missing"; t_finish; exit 1; }
[[ -f "$SNAP" ]] || { t_fail "codex-token-snapshot.sh missing"; t_finish; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
git init -q
git config user.email "test@example.com"
git config user.name "Test"
mkdir -p .codex

bash "$REC" --issue 12 --flow develop-full --step implement --wall-ms 1500 --result ok
bash "$REC" --issue 12 --flow develop-full --step senior-review --profile backend \
  --wall-ms 3000 --input-tokens 100 --output-tokens 40 --agents development/senior-reviewers/backend \
  --batch batch-a
bash "$REC" --issue 99 --flow discovery --step route --wall-ms 10 --result skip

LEDGER=".codex/metrics/issue-runs.jsonl"
[[ -f "$LEDGER" ]] && t_ok "ledger created" || t_fail "ledger created"
lines=$(wc -l <"$LEDGER" | tr -d ' ')
assert_eq "3" "$lines" "three rows written"

python3 -c '
import json
rows=[json.loads(l) for l in open(".codex/metrics/issue-runs.jsonl")]
assert rows[0]["issue"]==12 and rows[0]["wall_ms"]==1500
assert rows[1]["input_tokens"]==100
assert rows[1]["agents"]==["development/senior-reviewers/backend"]
assert rows[1]["batch"]=="batch-a"
assert rows[0].get("batch") is None
print("ok")
' && t_ok "row fields + batch" || t_fail "row fields + batch"

OUT=$(bash "$COST" 12)
printf '%s' "$OUT" | grep -q 'wall_ms=4500' && t_ok "issue cost wall sum" || t_fail "issue cost wall sum ($OUT)"
printf '%s' "$OUT" | grep -q 'implement' && t_ok "issue cost by step" || t_fail "issue cost by step"

# issue 0 forbidden on develop-full
if bash "$REC" --issue 0 --flow develop-full --step start --result ok 2>/dev/null; then
  t_fail "develop-full issue 0 must fail"
else
  t_ok "develop-full issue 0 rejected"
fi

# discovery route issue 0 ok
bash "$REC" --issue 0 --flow discovery --step route --batch batch-disc --wall-ms 100 --result ok
bash "$REC" --issue 55 --flow discovery --step complete --batch batch-disc --wall-ms 200 --result ok \
  --agents product-owner,tech-lead
COST55=$(bash "$COST" 55)
printf '%s' "$COST55" | grep -q 'wall_ms=300' && t_ok "cost attributes same-batch route" || t_fail "cost attributes route ($COST55)"
printf '%s' "$COST55" | grep -q 'attributed_route_rows: 1' && t_ok "attributed route count" || t_fail "attributed route count"

# span begin/end with wall_ms
SID=$(bash "$SPAN" begin --flow develop --issue 7 --step implement --batch batch-span)
sleep 1
bash "$SPAN" end --span "$SID" --result ok --agents developer
python3 -c '
import json
rows=[json.loads(l) for l in open(".codex/metrics/issue-runs.jsonl")]
r=[x for x in rows if x.get("issue")==7][-1]
assert r["step"]=="implement" and r["batch"]=="batch-span"
assert r.get("wall_ms") is not None and r["wall_ms"] >= 0
print("ok")
' && t_ok "span writes wall_ms" || t_fail "span writes wall_ms"

# span reject issue 0 on develop
if bash "$SPAN" begin --flow develop --issue 0 --step implement 2>/dev/null; then
  t_fail "span develop issue 0 must fail"
else
  t_ok "span develop issue 0 rejected"
fi

# snapshot fail-soft
SNAP_OUT=$(FLOW_CODEX_STATE_DB=/nonexistent bash "$SNAP" --json)
printf '%s' "$SNAP_OUT" | grep -q '"available": false' && t_ok "snapshot unavailable" || t_fail "snapshot unavailable ($SNAP_OUT)"

# fixture sqlite with tokens_used
FIX_DB="$TMP/state.sqlite"
python3 - "$FIX_DB" <<'PY'
import sqlite3, sys
con = sqlite3.connect(sys.argv[1])
con.execute("create table threads (id text, tokens_used int, rollout_path text, updated_at_ms int)")
con.execute("insert into threads values ('t1', 5000, null, 2)")
con.commit()
con.close()
PY
SNAP_OK=$(FLOW_CODEX_STATE_DB="$FIX_DB" FLOW_CODEX_THREAD_ID=t1 bash "$SNAP" --json)
printf '%s' "$SNAP_OK" | grep -q '"available": true' && t_ok "snapshot available" || t_fail "snapshot available ($SNAP_OK)"
printf '%s' "$SNAP_OK" | grep -q '"total": 5000' && t_ok "snapshot total" || t_fail "snapshot total ($SNAP_OK)"

t_finish
