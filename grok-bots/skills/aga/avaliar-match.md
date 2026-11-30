# Skill — avaliar match

> Dual-home: este arquivo **e** o app Grok Bot (Aga). Sub-skill de `candidaturas-fluxo`.

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | avaliar match |
| Aprovação | auto para nota; bloqueios são hard stops |

## Quando usar

Após coletar vagas; antes de gerar currículo.

## Inputs

- Linha da vaga na planilha
- `hub.json` / perfil career

## Sequência

1. Nota de match **0 a 100** (critério da Aga).
2. Aplicar **piso de stack** (valor numérico no app / nesta skill no Grok Bot).
3. Bloquear se a stack pedida for **Java, .NET ou C#**.
4. Se abaixo do piso ou bloqueada: status “para” na planilha; não chamar `cv_tailor`.
5. Se segue: encaminhar para **escolher o currículo**.

## Limites

- Não gerar PDF nesta etapa.
- Não relaxar bloqueio de stack sem ordem explícita do operador.

## Retorno

- Nota + decisão segue/para na planilha

## Ligação Codex

— (puro Aga até o tailor)
