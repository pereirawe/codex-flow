# Jira Cloud (Codex Flow)

Shared conventions for Jira across every project that uses this flow.
Read this when configuring sync, creating spaces/boards, or using the Atlassian MCP.

## Layers

| Layer | Path / tool | Role |
|-------|-------------|------|
| Interactive agent | Atlassian Rovo MCP (`plugin-atlassian-atlassian`) | Search, create/edit issues, comments, boards |
| Pipeline sync | `scripts/sync-jira.sh` + `$flow-sync-jira` | Mirror `known_issues.md` → cards/transitions |
| Skill | `cf-jira` (`skills/shared/jira/`) | Portfolio map, setup, MCP + sync usage |
| Product registry | `config/jira/registry.local.json` | Keys, names, local repo folders (gitignored; copy from `registry.example.json`) |
| Site defaults | `config/jira/defaults.json` | `baseUrl` + `email` (local; copy from `.example`) |
| Per project | `.codex/jira.json` | Must set `projectKey`; may override defaults |

Token is **never** stored in JSON. Use env only: `JIRA_API_TOKEN`.

## Config resolution (`jira_config_load`)

Per field, highest wins:

1. Environment (`JIRA_BASE_URL`, `JIRA_PROJECT_KEY`, `JIRA_EMAIL`, `JIRA_AUTH_MODE`, `JIRA_STATUS_MAP`)
2. Project `.codex/jira.json` (or `JIRA_CONFIG_FILE`)
3. Global `config/jira/defaults.json` (`baseUrl`, `email`, optional `statusMap` / `authMode` only — never a portfolio-wide `projectKey`)

Sync is enabled only when `baseUrl`, `projectKey`, `email`, and `JIRA_API_TOKEN` are all set.

### Project file shape

```json
{
  "baseUrl": "https://your-domain.atlassian.net",
  "email": "you@example.com",
  "projectKey": "DEV",
  "statusMap": {
    "backlog": "Backlog",
    "ready": "To Do",
    "in-progress": "In Progress",
    "in-review": "In Review",
    "in-qa": "In Review",
    "in-publish": "Done",
    "resolved": "Published"
  },
  "sprintDefaultWeeks": 2
}
```

Bootstrap with `scripts/jira-init.sh` (looks up the CWD repo in `config/jira/registry.local.json`, then a legacy `registry.json`, then `registry.example.json`).

Keep `jira.json` out of git (add to `.codex/.gitignore`).

## Tracker field (`known_issues.md`)

Canonical line (also in `standards/issues.md`):

```markdown
- Jira: - | <KEY-N> | <jira-status> | <browse-url>
```

Populated example:

```markdown
- Jira: EX-42 | In Progress | https://example.atlassian.net/browse/EX-42
```

| Segment | Meaning |
|---------|---------|
| key | Jira issue key (`EX-42`) |
| jira-status | Workflow status name on the card |
| browse-url | `${baseUrl}/browse/${key}` |

`scripts/sync-jira.sh` writes this on `ensure-card` and refreshes status+URL on
`transition` / `sync`. Agents using Atlassian MCP should keep the same shape
when linking a card by hand. Bare `- Jira: KEY-N` is still accepted.

## Status map defaults

Canonical **delivery board** (English names, Backlog off-board, 2-week sprints):
see **`standards/jira-delivery-workflow.md`**.

| Local `Status:` | Jira status name | On board? |
|-----------------|------------------|-----------|
| backlog | Backlog | no (Backlog view only) |
| ready | To Do | yes (sprint commit) |
| in-progress | In Progress | yes |
| in-review, in-qa | In Review | yes |
| in-publish | Done | yes |
| resolved | Published | yes |

Override via `statusMap` in project or defaults JSON, or `JIRA_STATUS_MAP` (JSON string).

Legacy 3-column TMP defaults (`Por hacer` / `En curso` / `Listo`) must be renamed
to the English set above when onboarding a product space.

**Direction of truth:** Jira adopts the local/`statusMap` English names. Never
adapt `statusMap` downward to Spanish or mixed column/status labels (that causes
advanced column mode and breaks agents). Apply on every portfolio project.

## MCP (Atlassian Rovo)

- Endpoint: `https://mcp.atlassian.com/v2/mcp` (Cursor plugin **Atlassian**)
- Prefer MCP for interactive backlog work; keep `sync-jira.sh` for pipeline mirroring
- Creating Jira **spaces** needs admin-enabled `manage_jira` (`createJiraProject` / scope `manage:jira:agent-interface`)
- Admin path: Atlassian Administration → Rovo → Rovo MCP server → Permissions

Team-managed Kanban template (REST):  
`com.pyxis.greenhopper.jira:gh-simplified-agility-kanban`

## Conventions

- One Jira space (project key) per product; marketing/leads stay on their own key when separate from engineering
- Local `Status:` always wins over Jira; sync is non-blocking
- `Jira:` on issues is optional and independent of `Remote:` (GitHub/GitLab)
- Do not log or commit `JIRA_API_TOKEN`

## Related

- Skill: `cf-jira`
- Command: `$flow-sync-jira`
- Scripts: `sync-jira.sh`, `jira-init.sh`
- Registry: `config/jira/registry.local.json` (example: `config/jira/registry.example.json`)
- Broader MCP notes: `standards/mcp-registry.md`
