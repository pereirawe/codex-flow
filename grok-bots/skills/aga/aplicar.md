# Skill — aplicar

> Dual-home: este arquivo **e** o app Grok Bot (Aga). Sub-skill de `candidaturas-fluxo`.

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | aplicar |
| Aprovação | **Ask first** — envio só com OK explícito |

## Quando usar

Currículo (e carta, se houver) prontos; ATS ok ou aceito pelo operador.

## Sequência

1. Montar pacote (PDF, carta, links, campos do formulário em rascunho).
2. Pedir aprovação no chat.
3. Só após OK: submeter / enviar.
4. Atualizar planilha (data, canal, status “enviado”).
5. Encaminhar para **acompanhar respostas**.

## Limites

- Sem OK = sem envio.
- Não alterar fatos do currículo na hora do envio.

## Retorno

- Confirmação de envio + linha na planilha
