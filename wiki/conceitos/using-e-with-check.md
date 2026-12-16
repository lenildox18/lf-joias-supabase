---
type: "Conceito"
title: "USING e WITH CHECK"
description: "As duas expressões de uma política: quais linhas existentes o comando alcança e quais linhas podem ser gravadas."
tags: ["rls", "postgresql"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-policy
    resource: "https://www.postgresql.org/docs/current/sql-createpolicy.html"
    title: "PostgreSQL: CREATE POLICY"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

- `USING` vale para as linhas que já existem: SELECT, UPDATE e DELETE só alcançam as linhas para as quais a expressão é verdadeira. As demais são ignoradas sem erro.[^pg-policy]
- `WITH CHECK` vale para as linhas novas ou alteradas, em INSERT e UPDATE. Se a expressão for falsa, o comando falha com erro.[^pg-policy]
- Num UPDATE, as duas valem: a linha antiga precisa passar no `USING` e a nova no `WITH CHECK`.[^pg-policy]

# Exemplo no LF Joias

A política `ordemservico_solicitar` deixa o cliente abrir uma ordem de serviço só para si mesmo, com status `Aguardando Aprovacao` e sem orçamento nem datas:[^sql-rls-v2]

```sql
CREATE POLICY "ordemservico_solicitar" ON OrdemServico
    FOR INSERT TO authenticated
    WITH CHECK (
        is_owner_cliente(idCliente)
        AND status = 'Aguardando Aprovacao'
        AND valorOrcamento IS NULL
        AND previsaoEntrega IS NULL
        AND dataConclusao IS NULL
    );
```

Nos testes, abrir a OS já como "Pronto" ou em nome de outro cliente foi bloqueado pelo `WITH CHECK`.[^res-supabase] A tabela é [OrdemServico](../tabelas/ordemservico.md).

[^pg-policy]: PostgreSQL: CREATE POLICY
[^sql-rls-v2]: Script 03: políticas por comando
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
