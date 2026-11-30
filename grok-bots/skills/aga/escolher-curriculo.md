# Skill — escolher o currículo

> Dual-home: este arquivo **e** o app Grok Bot (Aga). Sub-skill de `candidaturas-fluxo`.

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | escolher o currículo |
| Aprovação | auto para gerar; envio fica em **aplicar** |

## Quando usar

Vaga passou no match e no piso de stack.

## Sequência

1. Acionar `$flow-cv-tailor` / `cf_career_cv_tailor` para o PDF direcionado.
2. Rodar `$flow-cv-ats-score` / `cf_career_cv_ats_score` no arquivo gerado.
3. Se o site pedir carta: `$flow-cv-cover-letter`.
4. Registrar caminhos e notas na planilha.
5. Encaminhar para **aplicar**.

## Limites

- Nada fabricado; inferências fora do material compartilhável (regras `agents/career`).
- Não enviar a candidatura aqui.

## Ligação Codex

| Etapa | Agente / comando |
| --- | --- |
| Tailor | `cf_career_cv_tailor` / `$flow-cv-tailor` |
| ATS | `cf_career_cv_ats_score` / `$flow-cv-ats-score` |
| Carta | `cf_career_cv_cover_letter` / `$flow-cv-cover-letter` |
