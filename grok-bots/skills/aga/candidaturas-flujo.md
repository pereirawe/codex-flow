# Skill — candidaturas-flujo

> Dual-home: este arquivo **e** o app Grok Bot (Aga).

| Campo | Valor |
| --- | --- |
| Bot | Aga |
| Status | mirrored |
| App name | `candidaturas-fluxo` |
| Aprovação | Ask first no envio da candidatura |

## Quando usar

Ciclo completo de candidatura: vaga nova, lote de vagas, mudança de
`hub.json`, ou resposta de processo seletivo.

## Inputs

- `hub.json` (perfil career / `scripts/cv/schema.json`)
- Planilha de controle de vagas e respostas
- Vaga(s) alvo ou lote a coletar

## Sequência

1. Garantir `hub.json` atualizado (extractor / optimizer / LinkedIn via Codex quando necessário).
2. **Coletar vagas** → [coletar-vagas.md](coletar-vagas.md).
3. **Avaliar match** (0–100, piso de stack, bloqueio Java/.NET/C#) → [avaliar-match.md](avaliar-match.md).
4. Se não passa no piso ou stack bloqueada: parar; registrar na planilha.
5. **Escolher o currículo** (`$flow-cv-tailor`) → [escolher-curriculo.md](escolher-curriculo.md).
6. Nota ATS (`$flow-cv-ats-score`); carta só se o site pedir (`$flow-cv-cover-letter`).
7. **Aplicar** com aprovação → [aplicar.md](aplicar.md).
8. **Acompanhar respostas**; entrevista → `$flow-cv-interview-prep` → [acompanhar-respostas.md](acompanhar-respostas.md).

## Limites

- Não enviar candidatura sem aprovação explícita.
- Piso de stack e bloqueio Java/.NET/C# vivem nesta skill no app; manter o
  mesmo critério ao espelhar.
- Salário, telefone, e-mail e dados pessoais fora deste repositório.

## Retorno

- Planilha atualizada por etapa
- Artefatos career no diretório do operador
- Pedido de OK antes do envio

## Ligação Codex

Ver tabela completa em [../../aga.md](../../aga.md).
