---
type: "Função PostgreSQL"
title: "is_owner_os"
description: "A ordem de serviço informada pertence ao usuário logado?"
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

A ordem de serviço informada pertence ao usuário logado?[^sql-rls-v2]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.is_owner_os(p_idos integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
    SELECT EXISTS (
        SELECT 1 FROM OrdemServico os
        JOIN Cliente c ON c.idCliente = os.idCliente
        WHERE os.idOS = p_idOS AND c.user_id = auth.uid()
    );
$function$
```

Usada pela política de leitura do [bucket os-fotos](../storage/os-fotos.md) e por [OSImagem](../tabelas/osimagem.md).

[^sql-rls-v2]: Script 03: políticas por comando
