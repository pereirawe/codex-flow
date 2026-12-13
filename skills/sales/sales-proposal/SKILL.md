---
name: sales-proposal
description: >-
  Use when creating, reviewing, or correcting a commercial proposal (HTML/MD)
  from an approved sales-tech-spec or a validated requirements interview, with
  an upfront payment as a percentage of the total, payments tied to approved
  delivery gates, default R$ pricing paid by PIX or boleto with NFS-e, client
  relationship tiers, and a pre-send QA; produces drafts only and never sends.
---
# Sales: Commercial Proposal

Respond in the language used by the caller; write the proposal in the client's language.

Turns an approved scope and estimate into a client-ready proposal: value first, price last, written for a non-technical buyer. This skill only produces documents. It never sends, shares, or uploads anything to a client.

## Parameters

Project-agnostic: any project (company, product, or client engagement) can use this skill with its own values. The calling bot supplies them from its routine prompt, its own memory, or an approved project config. A missing optional parameter falls back to the default below; if a required input is missing and has no default, ask the owner. Never guess and never copy values from another project or client.

| Parameter | Req. | Meaning | Default |
|---|---|---|---|
| `PROJECT_NAME` | required | Project/product the proposal is for | `<PROJECT_NAME>` |
| `ISSUER` | required | Legal entity that invoices and signs (name, tax ID if needed, billing platform) | none; ask if missing |
| `OFFER` | optional | Allowed offer and forbidden offers of the project | project config; ask if unclear |
| `DEFAULT_CURRENCY` | optional | Contract currency for the project's default market | `R$` (clients in Brazil) |
| `PAYMENT_METHODS` | optional | Default payment methods and fiscal document | PIX or boleto, always with NFS-e |
| `DEFAULT_MARKET` | optional | Country/market the defaults apply to | Brazil |
| `INTERNATIONAL_METHODS` | optional | Methods allowed only as an exception for clients abroad, with owner confirmation and legal/accounting review | USDT or international transfer |
| `TIER_DEFAULTS` | optional | Relationship tiers and their terms (upfront %, pause days, IP transfer, approval days) | Section 4 table (N 25–30%, C 20–25%, T 10–20% upfront) |
| `UPFRONT_RANGE` | optional | Upfront as % of the tranche | 20–30% |
| `VALIDITY_DAYS` | optional | Proposal validity | 15–30 days |
| `WARRANTY_DAYS` | optional | Warranty against acceptance criteria | 90 days |
| `APPROVAL_DAYS` | optional | Business days for the client to approve a delivery | 5 |
| `LATE_PAYMENT_TERMS` | optional | Fine, interest, index | 2% + 1%/month + IPCA (R$ contracts only) |
| `PROPOSAL_LANGUAGE` | optional | Language of the proposal | the client's language |
| `INTERNAL_NOTES_LOCATION` | optional | Where internal notes live (never exported) | project folder, separate from client output |

Percentages and deadlines are policy defaults; the owner confirms them per deal. Mark `[DECISION]` whenever the owner departs from a default.

## Required tools, inputs, and outputs

- **Tools:** local file access (read inputs, write the draft) and a text search tool for the internal-notes check in Section 7. No connector, messaging, or browser access is required. Reading the client's billing documents uses whatever read-only access the caller already has; if a document is unavailable, ask the owner for it.
- **Inputs:** see Section 1. The main input is an **approved spec produced by `sales-tech-spec`** (status `approved`), or the requirements-interview summary validated by the client.
- **Outputs:** the proposal draft (HTML or MD), the internal ledger and relationship tier with its evidence, the list of open `[CONFIRM]` / `[DECISION]` items, contradictions found and how they were resolved, and a draft short agreement or acceptance email (draft only).

## Human-in-the-loop gates

1. **Scope gate:** no approved scope or no traceable estimate means no price. Stop and ask.
2. **Commercial decisions gate:** upfront %, relationship tier, any departure from a default, "first month free", discounts, and any international payment terms need the owner's explicit decision.
3. **Pre-send gate:** the owner reviews the complete draft. Nothing is sent, shared, or uploaded to a client folder without an explicit OK naming the recipient and the content. A declined send is final.
4. **Legal/accounting gate:** a change of currency, country, or payment method (international exception) requires legal and accounting review before sending.

## 0. Owner rules (non-negotiable)

1. **Nothing leaves without approval.** Deliver the complete draft to the owner and stop (gate 3).
2. **Positioning.** Never sound needy, short of clients, or rushed. Discounts are deliberate commercial decisions, never driven by urgency. Talk about the client's problem and the result.
3. **Do not invent.** No prices, rates, hours, cases, clients, dates, legal deadlines, result figures, or ROI. Unknowns are marked `[CONFIRM]` and asked. Cases only with a source and written authorization.
4. **Allowed offer:** the project's `OFFER` (when not configured, ask the owner). Never offer anything the project config marks as forbidden.
5. **Internal material never appears in client output** (Section 7).
6. Percentages and deadlines in this skill are policy defaults; the owner confirms them per deal. Mark `[DECISION]` whenever the owner departs from a default.

## 1. Inputs (if one is missing, stop and ask)

- **Client:** legal name or exact name, country, decision-maker and focal point. If a proposal data file exists, it is the source of identity.
- **Issuer:** who invoices (`ISSUER`).
- **Approved scope:** the spec from `sales-tech-spec` with status `approved`, the requirements-interview summary validated by the client, or a one-page scope for small deals.
- **Estimate:** hours or price per block, who produced it (for example the technical owner), and the date. Without an estimate, do not quote.
- **Contract currency and the client's reference rate** (one only; default: R$ for clients in Brazil). Never copy rates, deadlines, or branding from another client.
- **Relationship tier (Section 4)** and its evidence (years, payment history).
- **Current billing context** (Section 2).

## 2. Previous step: read the client's account status

Before writing any price, read what already exists: the client's billing rules, payment statements or open invoices, open periods, the current contract or agreement, and the definition of the monthly support. Build the **ledger** (internal table):

| Item ID | What it is | Where it is billed (fixed block / hourly / support / included at no cost) | Document | Cutoff date |

Ledger rules:
- Each item has **exactly one** billing place. If the same task appears in a fixed block and in an hourly period, decide which one stays and remove the other before continuing.
- Discovery, preparation, and meetings: either billed with their own line, or included at no cost. One decision only, copied identically into the proposal, the payment statement, and the open period.
- Set a **single cutoff** (date) between what was already billed, what enters the project, and what is billed separately. Work between two cutoffs is assigned explicitly.
- Client debts and open accounts are settled in a document and a conversation **separate** from the new proposal. Do not mix amounts.

## 3. Building the proposal

Order "value first, price last", non-technical buyer language:

1. Executive summary (3 lines: what they receive, what changes, how much and when).
2. Understanding of the need (using what was said in the interview).
3. Solution and scope by **blocks with numbered deliverables** (stable ID).
4. **"Done" criteria** per deliverable, with the approver (Section 5).
5. Explicit out-of-scope list.
6. Schedule with **gates** G0…Gn (dates or week N from kickoff).
7. Team and way of working (roles, focal point, demo cadence). No SLA or reserved team unless confirmed.
8. Assumptions and client inputs, with a deadline; client delay shifts the schedule.
9. Risks and mitigations with an owner.
10. Investment (Section 6): total, what is included, what is not, block table, and payment calendar.
11. Commercial terms (Section 8).
12. Next steps, acceptance (signature or written "Agreed"), **validity with an exact date** (15–30 days).
13. Annex A: acceptance criteria. Annex B: version control.

Pricing blocks: choose **one model per block** and label it: (a) block/package price (show the breakdown by deliverable, no hourly rate), or (b) hourly (hours per module × rate, visible math, labeled "estimate"). Never mix both in the same block. Use "estimate / target / commitment" precisely. Breakdown or calculation notes go in their own section, after the commercial table. Infrastructure and third-party services are paid by the client, with accounts in the client's name.

## 4. Relationship tier (sets how strict the terms are)

| Tier | Who | Criterion (values to be confirmed by the owner) |
|---|---|---|
| **N — New** | No payment history with the company | Default |
| **C — With history** | At least [1] project paid on time | Evidence in invoices |
| **T — Long trust** | [N] years of relationship and almost immediate on-time payments | Evidence: paid payment statements and dates |

| Term | N (strict) | C | T (light) |
|---|---|---|---|
| Upfront | 25–30% | 20–25% | 10–20% |
| Last installment | retained until final acceptance | retained | may be released with approval of the last gate |
| Pause for late payment | after [5] business days | after [10] | after [15] and prior notice |
| Scope changes | formal: written, impact on price and deadline, written approval | formal | formal, email is enough |
| Intellectual property | transfer upon payment of the **total** | upon payment of each tranche | upon payment of each tranche |
| Warranty | [90] days, only against acceptance criteria | same | same |
| Delivery approval | [5] business days; silence = approved | same | same |

Never relaxed, not even at tier T: scope and criteria in writing, changes approved before execution, IP not transferred before the tranche is paid, no undeclared unpaid work. The tier is recorded in the internal ledger section; it is not shown to the client as a label.

## 5. Upfront payment, gates, and "done" criteria

**Upfront = a percentage of the total of the tranche, not a fixed amount.** Default **20–30% at kickoff** (N: 25–30%). Why: it covers team reservation and the initial cost of the first gate without loading the client with a large share of something they have not yet seen; at most 30% leaves 70–80% tied to approved deliveries, so the risk is shared. Below 20% only with written justification `[DECISION]` (tier T client, short tranche, first gate paid in the first week). **"First month free" does not exist by default**; if the owner offers it, it must be explicit, justified, capped in hours, and recorded as `[DECISION]` with the reason.

Default calendar (for a tranche with G gates):
1. Upfront: e% of the total, at signing or kickoff.
2. Remainder (100 − e)% split into installments **per approved gate**, proportional to the value of each gate. The installments must add up to the exact total.
3. The last installment is retained until final acceptance only if the delay is attributable to the issuer; otherwise it is due on the planned date.
4. If "total ÷ months" is used to smooth cash flow, each month must correspond to a named gate.
5. The real payment calendar never extends beyond the work schedule (for example, 4–5 months of work with 6 months of payments requires a written explanation).

Each deliverable carries: ID · description · verifiable criterion in 1 line (what the client can see or do) · test environment · approver · associated gate and installment. For AI/agents: [N] agreed real test cases, what it does when it does not know, escalation to a human, daily cost cap. A demo is not acceptance.

## 6. Payment methods, invoice, and currency (default: client in Brazil)

**Default (`DEFAULT_MARKET` = Brazil):**
- Contract and prices in **R$**. Payment by **PIX or boleto** (bank transfer as an alternative); collection through the billing platform the issuer uses.
- **Always with a service invoice (NFS-e) issued by the issuer**, before each due date (the master contract provides for issuing it up to 5 days before). The upfront payment also carries an NFS-e. Invoice taxes: already included in the price, unless the proposal says otherwise.
- Adjustment: **IPCA** only if the project is extended by the client's fault beyond [12] months (master contract rule). Late payment: 2% fine + 1%/month interest + IPCA per the master contract.
- Collection costs (PIX free; boleto or platform): borne by the issuer unless agreed in writing `[CONFIRM]`.
- Later support: separate contract; state whether operating or maintaining what was delivered is covered by current support or billed separately; define what it covers and what it does not, with examples.
- Never mix currencies or clauses: a contract in R$ uses the R$ clauses; a contract in another currency does not inherit IPCA, an R$ fine, or an R$ platform.

### International clients (exception, not a general option)
Only for clients outside Brazil with a prior relationship, such as client X in the example (another country, USD currency). Requires owner confirmation and legal/accounting review before sending (contract, tax treatment of the invoice, payment method).
- Contract in USD, no IPCA; the price changes only through an approved change request.
- Method: **USDT via Binance** or international transfer. Agree the network and address in writing before the first installment; 1 USDT = 1 USD nominal.
- **Net amount:** the installment is what the issuer must receive; sending, network, and exchange fees on the payer's side are borne by the payer; if less arrives, the difference carries to the next installment. Later conversion to R$ is borne by the issuer.
- If the received value deviates more than [X%] from the nominal value on the payment day, it is adjusted in the next installment `[CONFIRM]`. For payments in another currency: exchange rate of the payment day with the source fixed in the contract `[CONFIRM]`.
- Evidence: receipt or hash attached to the installment; it is considered paid when credited. Fiscal document/invoice: `[CONFIRM with accountant]`.

## 7. Internal notes and what never goes to the client

- Keep internal notes (prices, margin, pass-throughs, technical annexes, commercial context) in a separate folder that is **not exported**.
- The client HTML/MD/PDF contains no links, paths, footers, or metadata pointing to those files, no issue/PR IDs, no agent names, and no internal estimation profile.
- Mandatory check before delivery: search the final file (`grep -n -i -E "interno|internal|pricing-notes|technical\.md|commercial-context|repasse|TEAM|GESTÃO|#[0-9]{2,}|agente"`) and open the HTML/PDF to review footer and metadata.
- A sent proposal is not edited silently: issue a new version (v1.1…) with change control.

## 8. Minimum clauses (checklist; copy into a short agreement or the contract's commercial annex)

- [ ] Scope, out of scope, and acceptance criteria per deliverable.
- [ ] Price, upfront %, installments per gate, payment method (PIX/boleto with NFS-e in Brazil), who bears collection costs, currency rule.
- [ ] Approval: [5] business days; silence or real use in production = approved.
- [ ] Changes: written request → impact on price and deadline → written approval. Hourly rate only in hourly blocks; in packages, a price per request without showing a rate. Fixing what fails the criteria is not a change.
- [ ] IP: license during the project; transfer according to tier (Section 4); the issuer's pre-existing tools and materials excluded.
- [ ] Late payment: pause and shifted schedule according to tier; fine/interest only consistent with the currency.
- [ ] Warranty [90] days for defects against criteria; a process warranty, never a business-result warranty.
- [ ] Infrastructure and third parties paid by the client, accounts in the client's name; no liability for third-party changes.
- [ ] Confidentiality and personal data if applicable.
- [ ] Validity with a date; version; contact for formal notices (chat does not replace written notice).
- [ ] Termination: notice and payment for work performed, delivery of the current state, and transfer of what was paid.

## 9. Final QA (all must be ✔ before presenting as "ready")

**Contradictions found in earlier audits**
- [ ] **Double billing:** no ledger item is in both a fixed block and an hourly period or open invoice.
- [ ] **Discovery/preparation billed twice or with different versions:** one decision, identical in the proposal, payment statement, and open period.
- [ ] **Undefined support:** the proposal states what the monthly support covers, whether operating the new deliverables is included or billed separately, and from when.
- [ ] **Currency and contract:** proposal currency = contract currency = payment method; in Brazil R$ + PIX/boleto + NFS-e; USDT/USD only in the international exception; no clause from another currency.
- [ ] **Different cutoffs:** same cutoff date in the proposal, billing documents, and open periods; work between cutoffs assigned.
- [ ] **Schedule vs payments:** months of work = months of payments, or the difference is explained.
- [ ] **Hourly rate vs package:** no "hours × rate" in package blocks and no change clause that contradicts it.

**Structure and terms**
- [ ] Approved scope, traceable estimate, visible derivation, no silent rounding.
- [ ] Upfront % within the tier's range; installments add up to the total; each installment tied to a gate.
- [ ] No "first month free" unless an explicit `[DECISION]` with reason and cap.
- [ ] Every deliverable has a done criterion, an approver, and a deadline.
- [ ] Changes, IP, late payment, warranty, validity, and payment method present (Section 8).
- [ ] Out of scope and client assumptions with a deadline.

**Forbidden content**
- [ ] No offer marked as forbidden in the project's OFFER parameter, cases or numbers without a source, pass-throughs, TEAM/GESTÃO, jargon, issue IDs, agent names.
- [ ] No links or metadata pointing to internal notes (Section 7 check executed).
- [ ] No sentence sounds needy.
- [ ] `[CONFIRM]` / `[DECISION]` markers resolved or listed.
- [ ] The proposal is written in the client's language.

## 10. Delivery to the owner

Deliver: (1) the proposal; (2) the ledger and the relationship tier with its evidence; (3) the list of `[CONFIRM]` / `[DECISION]`; (4) contradictions found and how they were resolved; (5) a draft short agreement or acceptance email; (6) a legal-review notice if currency, country, or payment method changes. Stop; do not send.

## 11. Anti-patterns

- Price without derivation; deliverables without criteria; vague schedule.
- A month-only calendar when the contract is per delivery.
- Upfront as a fixed amount copied from another client.
- Promising ROI, savings, or deadlines without evidence.
- Mixing support, hourly improvements, and project installments in the same document.
- Copying an offer model from another project or product (including any offer the project marks as forbidden), a free diagnosis with a monthly fee, or plans of another product.

## 12. Anonymized example

Illustrative tranche of R$ 10,000 [example, not a price]. New client in Brazil (tier N): upfront 30% = R$ 3,000 by PIX or boleto with NFS-e; remainder R$ 7,000 in 3 gates (G1 2,500, G2 2,500, G3 2,000), each installment with its NFS-e when the gate is approved; IP upon payment of the total; pause after 5 business days of late payment. Same tranche with a long-trust Brazilian client (tier T): upfront 15% = R$ 1,500; remainder R$ 8,500 in 3 gates; IP per paid tranche. International client X (exception, tier T, USD with USDT): the note in Section 6 applies, with the upfront of its corresponding tier.
