# Resolved Issues

Issues resolved from `known_issues.md`. See `standards/resolved-issue.md` for format.

### 5. Promoção registra in-progress antes de conseguir a branch
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #4
- Summary: Fixed and landed via PR #24; GitHub issue #4 closed. Local tracker archived after wave closeout.

### 6. Entrega omite commit/push e pode revisar diff vazio
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #5
- Summary: Fixed and landed via PR #25; GitHub issue #5 closed. Local tracker archived after wave closeout.

### 7. Gate de publicação não comprova todos os reviewers nem QA
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #6
- Summary: Fixed and landed via PR #25; GitHub issue #6 closed. Local tracker archived after wave closeout.

### 8. Merge sem referência de PR é tratado como continuidade normal
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #7
- Summary: Fixed and landed via PR #24; GitHub issue #7 closed. Local tracker archived after wave closeout.

### 9. PR perde campos multilinha da issue
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #8
- Summary: Fixed and landed via PR #26; GitHub issue #8 closed. Local tracker archived after wave closeout.

### 10. 113 skills externas têm descrição apenas > ou >-
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #9
- Summary: Fixed and landed via PR #26; GitHub issue #9 closed. Local tracker archived after wave closeout.

### 11. Conversor PDF pode sobrescrever e apagar HTML existente
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #10
- Summary: Fixed and landed via PR #26; GitHub issue #10 closed. Local tracker archived after wave closeout.

### 12. Backup anuncia sucesso quando rsync falha
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #11
- Summary: Fixed and landed via PR #26; GitHub issue #11 closed. Local tracker archived after wave closeout.

### 13. Watcher e CI classificam develop-full concluído como falha
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #12
- Summary: Fixed and landed via PR #27; GitHub issue #12 closed. Local tracker archived after wave closeout.

### 14. Falha real de execução sai com código zero no CI
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #13
- Summary: Fixed and landed via PR #27; GitHub issue #13 closed. Local tracker archived after wave closeout.

### 15. CI exclui suites com contratos OpenCode ainda não adaptados
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #14
- Summary: Fixed and landed via PR #27; GitHub issue #14 closed. Local tracker archived after wave closeout.

### 16. Instruções herdadas contradizem tratamento de recusas e gates
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: medium
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #15
- Summary: Fixed and landed via PR #25; GitHub issue #15 closed. Local tracker archived after wave closeout.

### 17. Número do PR não é salvo quando o campo não existe
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: low
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #16
- Summary: Fixed and landed via PR #24; GitHub issue #16 closed. Local tracker archived after wave closeout.

### 18. Fallback de base pode retornar origin/main
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: low
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #17
- Summary: Fixed and landed via PR #24; GitHub issue #17 closed. Local tracker archived after wave closeout.

### 19. Check-pr mistura ID local e remoto na busca de branch
- Resolved: 2026-11-30T16:05
- Durations: -
- Severity: low
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #18
- Summary: Fixed and landed via PR #24; GitHub issue #18 closed. Local tracker archived after wave closeout.

### 20. Configurar permissões de desenvolvimento com opt-in e regras Git reutilizáveis
- Resolved: 2026-10-14T21:31
- Durations: backlog=- waiting=- dev=- review=- qa=- publish=0h total=22h
- Severity: low
- Type: chore
- Report: William Pereira
- Reviewers: 2
- Remote: #20
- Summary: Comandos Git rotineiros e operações de rede repetem solicitações de autorização. Disponibilizar configuração explícita de desenvolvimento com approval_policy on-request, sandbox workspace-write e network_access true; aplicar apenas por opt-in autorizado, preservando configurações pessoais existentes. — -

### 4. IDs de issues arquivadas são reutilizados
- Resolved: 2026-10-14T21:07
- Durations: backlog=- waiting=- dev=- review=- qa=- publish=0h total=-
- Severity: high
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #3
- Summary: O próximo ID usa o último ID ativo, sem calcular o máximo e sem consultar resolved_issues.md. Ordem diferente e concorrência também podem gerar duplicatas. — -

### 3. Discovery chama lint com argumentos incompatíveis
- Resolved: 2026-10-14T21:07
- Durations: backlog=- waiting=- dev=- review=- qa=- publish=0h total=-
- Severity: high
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #2
- Summary: Os quatro loops prescrevem issue-lint.sh --strict <id>; scripts/issue-lint.sh:20 aceita apenas <id> --strict. A incompatibilidade também está nos agentes TOML. — -

### 2. Fechamento arquiva issue sem merge comprovado
- Resolved: 2026-10-14T21:07
- Durations: backlog=- waiting=- dev=- review=- qa=- publish=0h total=-
- Severity: high
- Type: bug
- Report: William Pereira
- Reviewers: 3
- Remote: #1
- Summary: PR OPEN/UNKNOWN apenas desliga o fechamento remoto; Jira terminal, arquivamento e remoção do tracker continuam. GitLab não verifica merge e ausência de PR não impede fechamento. — -

## Resolved Issues
Codex Flow configuration tracker. Historical records are in docs/legacy/.
