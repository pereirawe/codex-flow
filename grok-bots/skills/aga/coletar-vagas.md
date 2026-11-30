# Skill — coletar vagas

> Dual-home: este arquivo **e** o app Grok Bot (Aga). Sub-skill de `candidaturas-fluxo`.

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | coletar vagas |
| Aprovação | auto para coleta; sem envio externo |

## Quando usar

Há vagas novas a reunir ou um lote a importar para a planilha de controle.

## Inputs

- Fontes de vagas (boards, indicações, alertas)
- Planilha de controle

## Sequência

1. Buscar / receber vagas novas.
2. Deduplicar contra a planilha.
3. Registrar título, empresa, URL, data e status inicial.
4. Encaminhar cada linha elegível para **avaliar match**.

## Limites

- Não candidatar nesta etapa.
- Não inventar requisitos da vaga.

## Retorno

- Linhas novas na planilha prontas para match
