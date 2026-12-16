---
type: "Função PostgreSQL"
title: "is_owner_pedido"
description: "O pedido informado pertence, via cliente, ao usuário logado?"
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
---

O pedido informado pertence, via cliente, ao usuário logado?[^sql-rls-v1]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.is_owner_pedido(p_idpedido integer)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
    SELECT EXISTS (
        SELECT 1 FROM PedidoVenda pv
        JOIN Cliente c ON c.idCliente = pv.idCliente
        WHERE pv.idPedido = p_idPedido AND c.user_id = auth.uid()
    );
$function$
```

Existe porque [ItensPedido](../tabelas/itenspedido.md) não tem a coluna do cliente.

[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
