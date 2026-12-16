---
type: "Função PostgreSQL"
title: "atualizar_os"
description: "Atualiza uma OS só se a versão lida ainda for a do banco; senão, erro de conflito."
tags: ["postgresql", "funcao"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

Atualiza uma OS só se a versão lida ainda for a do banco; senão, erro de conflito.[^sql-transacoes]

Segurança: `SECURITY INVOKER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.atualizar_os(p_idos integer, p_versao integer, p_status character varying DEFAULT NULL::character varying, p_valororcamento numeric DEFAULT NULL::numeric, p_previsaoentrega date DEFAULT NULL::date)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
    v_nova INT;
BEGIN
    UPDATE OrdemServico
       SET status          = COALESCE(p_status, status),
           valorOrcamento  = COALESCE(p_valorOrcamento, valorOrcamento),
           previsaoEntrega = COALESCE(p_previsaoEntrega, previsaoEntrega),
           dataConclusao   = CASE WHEN p_status = 'Entregue' THEN COALESCE(dataConclusao, now()) ELSE dataConclusao END
     WHERE idOS = p_idOS
       AND versao = p_versao
    RETURNING versao INTO v_nova;

    IF FOUND THEN
        RETURN v_nova;
    END IF;

    -- Zero linhas: a OS não existe para este usuário, ou a versão mudou
    IF EXISTS (SELECT 1 FROM OrdemServico WHERE idOS = p_idOS) AND is_admin() THEN
        RAISE EXCEPTION 'Conflito: a OS % foi alterada por outra pessoa. Recarregue e tente de novo.', p_idOS
            USING ERRCODE = '40001';
    END IF;
    RAISE EXCEPTION 'OS % não encontrada ou sem permissão para alterar.', p_idOS USING ERRCODE = 'P0002';
END;
$function$
```

Ver [bloqueio otimista](../conceitos/bloqueio-otimista.md); testes 31 a 34.[^res-supabase]

[^sql-transacoes]: Script 04: venda transacional e versão
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
