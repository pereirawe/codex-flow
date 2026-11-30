# Skill — triagem de e-mail

> Dual-home: este arquivo **e** o app Grok Bot (Ika).

| Campo | Valor |
| --- | --- |
| Bot | Ika |
| Status | paused |
| App name | (rotina 8h / 13h / 18h dias úteis; id interno fora do repo) |
| Aprovação | Nunca responde sozinha — só avisa o operador |

## Quando usar

Rotina: dias úteis às 8h, 13h e 18h. Hoje **pausada**.

## Sequência

1. Ler a caixa.
2. Filtrar o que for crítico.
3. Avisar o operador — **não** responder mensagens.

## Limites

- Sem envio de e-mail sem aprovação explícita.
- Pausada até reativação no app.

## Retorno

- Alerta crítico ao operador (quando ativa)
