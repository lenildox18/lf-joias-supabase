---
type: "Função PostgreSQL"
title: "id_da_pasta"
description: "Lê o número da pasta de um caminho de arquivo; devolve NULL se não for número."
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
---

Lê o número da pasta de um caminho de arquivo; devolve NULL se não for número.[^sql-storage]

Segurança: `SECURITY INVOKER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.id_da_pasta(p_caminho text)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
    SELECT CASE WHEN split_part(p_caminho, '/', 1) ~ '^[0-9]{1,9}$'
                THEN split_part(p_caminho, '/', 1)::INT END;
$function$
```

Usada nos `CHECK` de [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md) e nas políticas do Storage.

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
