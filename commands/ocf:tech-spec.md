---
description: Author a rigorous technical specification for a project. Delegates to the business-ops/spec-writer agent, which bootstraps the workspace, runs structured discovery, invokes C-level experts as needed, and produces docs/specs/<slug>/tech-spec.md with an embedded company logo.
agent: business-ops/spec-writer
---

## $flow-tech-spec

Create or refine a technical specification.

Usage:

```
$flow-tech-spec <slug> [initial scope description]
```

Examples:

```
$flow-tech-spec dia-educacao-2026
$flow-tech-spec loyalty-program "B2C loyalty program with points and tiers"
```

## What happens

1. The `business-ops/spec-writer` agent bootstraps
   `docs/specs/<slug>/` via `scripts/spec-init.sh`, copying the company
   logo from `docs/assets/` or `~/.codex/flow/assets/`.
2. It runs structured discovery across the 12 spec dimensions defined in
   the `tech-spec` skill, asking the user targeted questions in batches.
3. It invokes C-level agents (`cto`, `cmo`, `cfo`, `coo`) in parallel when
   the domain requires senior judgment, and records every consultation in
   the spec's Sign-off section.
4. It drafts the spec following the canonical structure, runs the quality
   checklist, and asks for explicit user sign-off before saving.
5. Output: `docs/specs/<slug>/tech-spec.md`.
6. Optional: if the user provides commercial identities, also write
   `docs/specs/<slug>/proposal-data.json` (client + issuer blocks — see
   `sales-proposal`) so a later draft can reuse them. `$flow-proposal` only
   redirects to that skill.

## Next step

After approval:

Follow `sales-proposal` (`skills/sales/sales-proposal/SKILL.md`).
`$flow-proposal` only redirects to that skill.
