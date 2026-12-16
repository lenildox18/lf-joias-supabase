---
type: "Função PostgreSQL"
title: "is_admin"
description: "O usuário logado está na tabela Administrador?"
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
---

O usuário logado está na tabela Administrador?[^sql-rls-v1]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ SELECT EXISTS (SELECT 1 FROM Administrador WHERE idUsuario = auth.uid()); $function$
```

Usada por quase todas as políticas; ver [Row Level Security](../conceitos/row-level-security.md).

[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
