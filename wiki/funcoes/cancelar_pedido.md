---
type: "Função PostgreSQL"
title: "cancelar_pedido"
description: "Só para o administrador: devolve o estoque e marca o pedido como Cancelado."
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

Só para o administrador: devolve o estoque e marca o pedido como Cancelado.[^sql-transacoes]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.cancelar_pedido(p_idpedido integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_status VARCHAR(20);
BEGIN
    IF NOT is_admin() THEN
        RAISE EXCEPTION 'Apenas o administrador cancela pedidos.' USING ERRCODE = '42501';
    END IF;

    SELECT status INTO v_status FROM PedidoVenda WHERE idPedido = p_idPedido FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pedido % não encontrado.', p_idPedido USING ERRCODE = 'P0002';
    END IF;
    IF v_status = 'Cancelado' THEN
        RAISE EXCEPTION 'Pedido % já está cancelado.', p_idPedido USING ERRCODE = 'P0001';
    END IF;

    UPDATE Produto p
       SET estoque = p.estoque + i.total
      FROM (SELECT idProduto, SUM(quantidade) AS total
              FROM ItensPedido WHERE idPedido = p_idPedido
             GROUP BY idProduto) i
     WHERE p.idProduto = i.idProduto;

    UPDATE PedidoVenda SET status = 'Cancelado' WHERE idPedido = p_idPedido;
END;
$function$
```

Testes 38 e 39 no projeto Supabase.[^res-supabase]

[^sql-transacoes]: Script 04: venda transacional e versão
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
