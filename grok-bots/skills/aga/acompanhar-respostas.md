# Skill — acompanhar respostas

> Dual-home: este arquivo **e** o app Grok Bot (Aga). Sub-skill de `candidaturas-fluxo`.

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | acompanhar respostas |
| Aprovação | Ask first para respostas externas em nome do operador |

## Quando usar

Após envio, ou quando chega retorno / convite de entrevista.

## Sequência

1. Registrar retorno na planilha (data, tipo, próximo passo).
2. Se entrevista: `$flow-cv-interview-prep` / `cf_career_cv_interview_prep`.
3. Sugerir follow-up; não enviar sem aprovação.

## Limites

- Não inventar respostas de recrutadores.
- Dados pessoais fora do repositório.

## Ligação Codex

| Etapa | Agente / comando |
| --- | --- |
| Entrevista | `cf_career_cv_interview_prep` / `$flow-cv-interview-prep` |
