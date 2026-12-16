---
type: "Função PostgreSQL"
title: "is_owner_cliente"
description: "O cliente informado pertence ao usuário logado?"
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
---

O cliente informado pertence ao usuário logado?[^sql-rls-v1]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.is_owner_cliente(p_idcliente integer)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ SELECT EXISTS (SELECT 1 FROM Cliente WHERE idCliente = p_idCliente AND user_id = auth.uid()); $function$
```

Usada pelas políticas de [PedidoVenda](../tabelas/pedidovenda.md) e [OrdemServico](../tabelas/ordemservico.md).

[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
