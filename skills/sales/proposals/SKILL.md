---
name: cf-proposals
description: "Deprecated. Do not use for proposal structure, SOWs, or pricing tables. Use sales-proposal. Retained as history."

---

## Codex runtime contract

This workflow was migrated to Codex. Read `~/.codex/flow/docs/runtime.md`
before its first use. Resolve scripts from `~/.codex/flow/scripts/` and run
them with CWD set to the intended project. Read the project's root AGENTS.md,
then `.codex/AGENTS.md` and relevant local context. Project definitions take
precedence over global definitions with the same legacy identifier.

Legacy `Task(role)` means a Codex subagent using the role in the agent catalog;
if that role cannot be selected natively, read its instructions and include
them in the subagent task. Never run OpenCode. Legacy read/glob/grep/skill
names mean the equivalent available Codex file/search/skill tools. Read a
referenced skill by resolving its legacy name in `catalog/skills.json`.
Shell snippets using OpenCode's !`...` notation are examples, not executable
directives: run the corresponding reviewed command with native shell tools.

Inherit Codex permissions and model settings. Old permission YAML is source
metadata, not an enforcement mechanism. Stop on failed gates; never claim
unperformed tests/reviews passed. Only send external notifications/comments
when the user explicitly invokes a workflow that includes them or separately
authorizes them. Mere migration, file reading, or implicit skill selection
does not authorize sending. Do not hide approval rejections from the user.

## Deprecated

Do not execute this file. It is kept so the existing catalog name still resolves.

Write commercial proposals only with `sales-proposal` (`skills/sales/sales-proposal/SKILL.md`). That skill drafts documents and does not send them. Stage outline: `docs/commercial-process.md`.

Do not offer or mention "CTO externo" (external CTO). Do not use the LinkedIn-first sequence in this file as the way to find accounts.

The previous text below is history, not the procedure.

# Proposals Skill

Create compelling proposals that clearly articulate value.

## Proposal Structure

1. **Executive Summary** — their problem, your understanding, your solution, ROI, investment
2. **Situation Analysis** — demonstrate deep understanding of their context
3. **Solution Overview** — approach, methodology, deliverables, timeline
4. **Detailed Scope** — Phases, milestones, what's in/out of scope
5. **Commercial Terms**

   | Item | Description | Investment |
   |------|-------------|------------|
   | Setup & implementation | One-time | $X,XXX |
   | Annual subscription | Year 1-3 | $X,XXX/yr |
   | Additional services | Optional add-ons | $X,XXX |
   | **Total investment** | | **$X,XXX** |

6. **ROI Section** — current state cost vs future state value, payback period
7. **Terms** — payment schedule, SLA, termination, renewal
8. **Next Steps** — acceptance process, onboarding timeline, key contacts

## Commercial Negotiation

### Before Negotiation
- Know your walk-away point (MAPA — Best Alternative to a Negotiated Agreement)
- Know their alternatives (what else can they do?)
- Know your value drivers (what's most valuable to them?)
- Set anchoring range (target, stretch, walk-away)

### During Negotiation
- **Concession strategy**: Trade, don't give — every concession gets something back
- **Silence**: After presenting price or terms, speak next only when they respond
- **Bundling**: Package concessions that cost you little but matter to them
- **Framing**: Present price in context of value delivered, not as cost

### After Negotiation
- Confirm all terms in writing immediately
- Document concessions and rationale for deal desk/approval
- Transition to onboarding with clear expectations set

## Related Skills
- `sales-pipeline` — deal stage awareness
- `sales-enablement` — collateral support
- `pricing-strategist` — pricing model alignment
