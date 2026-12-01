---
name: flow-metrics
description: >-
  Shared metrics spans for discovery, develop, and develop-full. Records
  wall_ms and optional Codex token deltas per issue into
  .codex/metrics/issue-runs.jsonl. Use begin/end instead of inventing issue 0
  batch rows.
---

# Flow metrics (shared)

Use from **discovery**, **develop**, and **develop-full** (parent agent only).
Fail-soft: missing tokens never block the loop. Direct `metrics-record.sh`
calls remain valid; prefer **spans**.

## Rules

| Flow | `issue: 0` | Minimum steps |
| --- | --- | --- |
| `discovery` | Only `--step route` when the id does **not** exist yet | `route` → optional `refine` → `complete`/`fail` |
| `develop` | **Forbidden** | `implement` → `committer` → `complete`/`fail` |
| `develop-full` | **Forbidden** | `implement` → `committer` → `complete`/`fail` |

- Multi-id sessions: set one `FLOW_METRICS_BATCH` and pass `--batch` on every span.
- `$discovery <id>`: use that id for **all** spans (never 0).
- Agents on `--agents`: short catalog ids (`product-owner,tech-lead` or `parent`).

## API

```bash
export FLOW_METRICS_BATCH="${FLOW_METRICS_BATCH:-$(date -u +%Y%m%dT%H%M%SZ)-$$}"

SPAN=$(bash ~/.codex/flow/scripts/metrics-span.sh begin \
  --flow develop-full --issue 115 --step implement --batch "$FLOW_METRICS_BATCH")
# ... work ...
bash ~/.codex/flow/scripts/metrics-span.sh end \
  --span "$SPAN" --result ok --agents "developer"
```

Discovery (new proposal):

```bash
SPAN=$(bash ~/.codex/flow/scripts/metrics-span.sh begin \
  --flow discovery --issue 0 --step route --batch "$FLOW_METRICS_BATCH")
# discovery-route.sh ...
bash ~/.codex/flow/scripts/metrics-span.sh end --span "$SPAN" --result ok
# after append-issue → real $ID:
SPAN=$(bash ~/.codex/flow/scripts/metrics-span.sh begin \
  --flow discovery --issue "$ID" --step refine --batch "$FLOW_METRICS_BATCH")
# PO/TL Tasks or parent fill ...
bash ~/.codex/flow/scripts/metrics-span.sh end --span "$SPAN" --result ok --agents "product-owner,tech-lead"
SPAN=$(bash ~/.codex/flow/scripts/metrics-span.sh begin \
  --flow discovery --issue "$ID" --step complete --batch "$FLOW_METRICS_BATCH")
bash ~/.codex/flow/scripts/metrics-span.sh end --span "$SPAN" --result ok
```

Token snapshot (optional, used by span end):

```bash
bash ~/.codex/flow/scripts/codex-token-snapshot.sh --json
```

Summarize one issue (includes same-batch discovery `route` with issue 0):

```bash
bash ~/.codex/flow/scripts/flow-issue-cost.sh <id>
```

## Do not

- Record `develop` / `develop-full` with `--issue 0`.
- Invent a batch header row with `issue: 0` / `step: start`.
- Block the pipeline when Codex usage is unavailable.
