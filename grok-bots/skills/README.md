# Inventário de skills — Grok Bots

Fonte versionada das skills dos assistentes Grok. O **app Grok Bot** é o
runtime; este diretório é o espelho canônico no git. Fluxo:

1. Editar ou criar o Markdown aqui (ou exportar do app → colar aqui).
2. Colar/atualizar a skill no app a partir deste arquivo.
3. Atualizar a coluna **Status** nesta tabela.

Status:

| Valor | Significado |
| --- | --- |
| `mirrored` | Texto completo versionado sob `skills/<bot>/` |
| `missing` | Nome conhecido; texto ainda só no app (ou inexistente no repo) |
| `paused` | Existe no app / rotina documentada, mas pausada |
| `external` | Mora em outro repo (ex.: product packs Codetomika); linkado aqui |

## Inventário

| Bot | Skill | Status | Arquivo / link |
| --- | --- | --- | --- |
| Aga | `candidaturas-flujo` | mirrored | [aga/candidaturas-flujo.md](aga/candidaturas-flujo.md) |
| Aga | coletar vagas | mirrored | [aga/coletar-vagas.md](aga/coletar-vagas.md) |
| Aga | avaliar match | mirrored | [aga/avaliar-match.md](aga/avaliar-match.md) |
| Aga | escolher o currículo | mirrored | [aga/escolher-curriculo.md](aga/escolher-curriculo.md) |
| Aga | aplicar | mirrored | [aga/aplicar.md](aga/aplicar.md) |
| Aga | acompanhar respostas | mirrored | [aga/acompanhar-respostas.md](aga/acompanhar-respostas.md) |
| Ika | resumo/posts tech no X | paused | [ika/x-tech-resumo.md](ika/x-tech-resumo.md) |
| Ika | triagem de e-mail | paused | [ika/email-triagem.md](ika/email-triagem.md) |
| Oni | rotinas LCR / Igreja | missing | exportar do app → `oni/` |
| Oto | Obsidian / dia a dia | missing | exportar do app → `oto/` |
| CEO | estratégia Codetomika | missing | exportar do app → `ceo/` |
| CEO | `sales-proposal` | mirrored | texto canônico em [skills/sales/sales-proposal/SKILL.md](../../skills/sales/sales-proposal/SKILL.md) (sem segunda cópia) |
| HoMI | mercado / builders X | missing | exportar do app → `homi/` |
| Ema | saúde | missing | exportar do app → `ema/` |
| Ius | jurídico | missing | exportar do app → `ius/` |
| Ani | veterinária | missing | exportar do app → `ani/` |
| Prospecta (produto) | Daily LinkedIn outreach Codetomika | external | [company/bots/linkedin-prospeccao](https://github.com/pereirawe/codetomika-landing-page/tree/main/company/bots/linkedin-prospeccao) |
| REV Rea (PM) | charter unificado | missing | ver skill Cursor `jira-delivery-onboard` §9 |
| REV Rev (Soporte) | charter unificado | missing | ver skill Cursor `jira-delivery-onboard` §9 |

## Skill nova

1. Copie [`../_skill-template.md`](../_skill-template.md) para `skills/<bot>/<slug>.md`.
2. Preencha e ligue a partir de `grok-bots/<bot>.md`.
3. Acrescente a linha nesta tabela (`mirrored`).
4. Cole no app Grok Bot com o mesmo nome.

## Product packs

Bots de produto Codetomika (Prospecta, etc.) vivem em
`codetomika-landing-page/company/bots/`. Não mover o texto para cá — só
indexar como `external`.
