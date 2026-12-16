---
type: "Função PostgreSQL"
title: "incrementar_versao"
description: "Gatilho que soma 1 na coluna versao a cada UPDATE."
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
---

Gatilho que soma 1 na coluna versao a cada UPDATE.[^sql-transacoes]

Segurança: `SECURITY INVOKER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.incrementar_versao()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
    NEW.versao := OLD.versao + 1;
    RETURN NEW;
END;
$function$
```

Ligado a [Produto](../tabelas/produto.md) e [OrdemServico](../tabelas/ordemservico.md).

[^sql-transacoes]: Script 04: venda transacional e versão
