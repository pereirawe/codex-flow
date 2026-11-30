# Codetomika delivery board workflow (canonical)

English status names for every product Jira space (REV, KAN, VIZ, …).
Use this when creating or reconfiguring a board. Spanish/Portuguese UI labels
are OK for humans; **status names in Jira must stay English** so agents,
`statusMap`, and automation stay portable.

## Why this flow

Delivery is not a 3-column Kanban. Engineering work moves through review,
merge, and **production publish** as distinct gates:

| Stage | Purpose |
|-------|---------|
| **Backlog** | Captured work not yet committed. Must **not** clutter the sprint board. |
| **To Do** | Committed for the current sprint (pulled from backlog). |
| **In Progress** | Active implementation. |
| **In Review** | PR/MR open; senior/QA review. |
| **Done** | Code merged / acceptance passed; ready or waiting for deploy. |
| **Published** | Live in production (HostGator/Vercel/etc.). Billable delivery evidence. |

This mirrors Codex Flow local statuses (`backlog` → `ready` → `in-progress` →
`in-review` → `in-publish` → `resolved`) and supports billing: only **Published**
(or Done→Published) counts as shipped for relaciones de pago.

## Board columns (visible)

Order left → right. **Backlog is not a column.**

1. **To Do**
2. **In Progress**
3. **In Review**
4. **Done**
5. **Published**

Backlog lives in the project **Backlog** view (Scrum) or as a status **not
mapped** to any board column (team-managed).

## Status ↔ Codex Flow map

| Local `Status:` (known_issues) | Jira status | Board |
|--------------------------------|-------------|-------|
| `backlog` | Backlog | off-board |
| `ready` | To Do | To Do (after sprint commit) |
| `in-progress` | In Progress | In Progress |
| `in-review`, `in-qa` | In Review | In Review |
| `in-publish` | Done | Done |
| `resolved` | Published | Published |

`statusMap` JSON (project `.codex/jira.json` or defaults):

```json
{
  "statusMap": {
    "backlog": "Backlog",
    "ready": "To Do",
    "in-progress": "In Progress",
    "in-review": "In Review",
    "in-qa": "In Review",
    "in-publish": "Done",
    "resolved": "Published"
  }
}
```

## Sprints

- **Default length: 2 weeks** for all Codetomika product projects.
- Override only when the project owner (William) says so for that project/period.
- Naming: `YYYY-MM-DD` start date or `Sprint N — YYYY-MM-DD` (start Monday preferred).
- Pull cards **Backlog → To Do** when planning the sprint; do not leave uncommitted
  work in To Do.

## Team-managed (TMP) setup checklist

REV and most new product spaces are team-managed (`board type: simple`).
Statuses/columns are edited in the UI (REST cannot reliably create TMP columns).

**Sprints:** a TMP board stays without sprints until board features
`jsw.agility.backlog` then `jsw.agility.sprints` are **ENABLED**. The Features
UI may hide the Backlog toggle and leave Sprints greyed (*Se requiere
Backlog*). Prefer the Agile REST workaround:

```http
PUT /rest/agile/1.0/board/{boardId}/features
{"boardId":N,"feature":"jsw.agility.backlog","enabling":true}
PUT /rest/agile/1.0/board/{boardId}/features
{"boardId":N,"feature":"jsw.agility.sprints","enabling":true}
```

Until then Jira rejects sprint APIs with “Only Scrum teams can use sprints”.
Do not create a second CMP board on a TMP project (1:1 board).

1. **Space settings → Features** — enable **Backlog** then **Sprints** (or API above).
2. **Board → Columns and statuses** (or edit workflow per work type):
   - Create statuses: `Backlog`, `To Do`, `In Progress`, `In Review`, `Done`, `Published`.
   - Categories: Backlog/To Do → *To Do*; In Progress/In Review → *In Progress*;
     Done/Published → *Done*.
3. Map board columns as above; leave **Backlog unmapped** (or only in Backlog view).
4. Rename/replace Spanish defaults (`Por hacer`, `En curso`, `Listo`) to English.
5. Set sprint duration to **2 weeks** in board sprint settings.
6. Update project `.codex/jira.json` `statusMap` to match.
7. Comment on the epic or Confluence “Engineering” note that this space follows
   `standards/jira-delivery-workflow.md`.

### Company-managed alternative

Use a Scrum board + simplified workflow with the same English status names.
Do **not** create a second board on a TMP project (1:1 board↔project).

## Agent rules

- **Jira follows `known_issues` / this standard — never the reverse.** If a board
  still has Spanish/legacy status names (`Por hacer`, `En curso`, `Listo`, …),
  **rename the Jira statuses** (and columns) to the English set. Do **not**
  rewrite project `statusMap` to match the legacy names.
- When syncing/transitions: use English status names from `statusMap` only.
- Prefer moving to **Published** only after production deploy evidence.
- New portfolio keys (registry) inherit this workflow unless the owner documents
  an exception in the project `jira.json`.
- Same rule for **every** Codetomika product key (REV, KAN, VIZ, ISY, HSK, MKT, …).

## Related

- `standards/jira.md` — sync, registry, MCP
- Skill `cf-jira`
- Command `$flow-sync-jira`
