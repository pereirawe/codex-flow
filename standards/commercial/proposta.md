# Standard: proposta comercial

Skill: `sales-proposal`. Command `$flow-proposal` only redirects to that skill.

## Pricing

Read `.codex/brand/pricing.md` and `brand.profile.json` — **never** hardcode
rates in global Flow files. Use `{{hourly_rate_formatted}}` in templates.

## Templates

| File | Use |
|------|-----|
| `templates/commercial/proposta/proposta.md` | Custom software |
| `templates/commercial/proposta/proposta-diagnostico.md` | Discovery |
| `templates/commercial/proposta/proposta-cto-externo.md` | Deprecated. Do not use. Do not offer or mention "CTO externo" (external CTO) |

## Toolchain

```bash
python3 ~/.codex/flow/scripts/commercial/proposal.py validate docs/specs/<slug>/proposal-data.json
python3 ~/.codex/flow/scripts/commercial/proposal.py build …
python3 ~/.codex/flow/scripts/commercial/render_docx.py …
node ~/.codex/flow/scripts/commercial/render_diagrams.cjs …
bash ~/.codex/flow/scripts/shared/convert-md.sh …
```

JSON manifest schema: same as `proposal.py` (`schema_version: 1`).
Proposal content rules: `sales-proposal`.

## Output

Prefer `docs/specs/<slug>/proposal.md` for Flow projects; commercial hub:
`docs/clientes/<slug>/proposta/proposta-<slug>.md`.
