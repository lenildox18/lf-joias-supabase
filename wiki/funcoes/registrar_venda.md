---
type: "Função PostgreSQL"
title: "registrar_venda"
description: "Cria pedido e itens e baixa o estoque numa transação, com o preço do banco."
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

Cria pedido e itens e baixa o estoque numa transação, com o preço do banco.[^sql-transacoes]

Segurança: `SECURITY DEFINER`.

# Definição

```sql
CREATE OR REPLACE FUNCTION public.registrar_venda(p_itens jsonb, p_idcliente integer DEFAULT NULL::integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_idCliente INT;
    v_idPedido  INT;
    v_total     NUMERIC(10, 2) := 0;
    v_preco     NUMERIC(10, 2);
    v_item      RECORD;
    v_ids       INT[] := '{}';
    v_qtds      INT[] := '{}';
    v_precos    NUMERIC[] := '{}';
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'É preciso estar logado para comprar.' USING ERRCODE = '42501';
    END IF;

    -- Para quem é a venda?
    IF p_idCliente IS NOT NULL AND is_admin() THEN
        v_idCliente := p_idCliente;
    ELSE
        SELECT idCliente INTO v_idCliente FROM Cliente WHERE user_id = auth.uid();
    END IF;
    IF v_idCliente IS NULL OR NOT EXISTS (SELECT 1 FROM Cliente WHERE idCliente = v_idCliente) THEN
        RAISE EXCEPTION 'Usuário sem cadastro de cliente.' USING ERRCODE = '42501';
    END IF;

    IF p_itens IS NULL OR jsonb_typeof(p_itens) <> 'array' OR jsonb_array_length(p_itens) = 0 THEN
        RAISE EXCEPTION 'Informe ao menos um item.' USING ERRCODE = '22023';
    END IF;

    -- Soma itens repetidos e percorre os produtos em ordem de id
    FOR v_item IN
        SELECT (e ->> 'idProduto')::INT AS idProduto, SUM((e ->> 'quantidade')::INT) AS quantidade
        FROM jsonb_array_elements(p_itens) AS e
        GROUP BY 1
        ORDER BY 1
    LOOP
        IF v_item.idProduto IS NULL OR v_item.quantidade IS NULL OR v_item.quantidade <= 0 THEN
            RAISE EXCEPTION 'Item inválido: %', v_item USING ERRCODE = '22023';
        END IF;

        UPDATE Produto
           SET estoque = estoque - v_item.quantidade
         WHERE idProduto = v_item.idProduto
           AND estoque >= v_item.quantidade
        RETURNING precoVenda INTO v_preco;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Produto % inexistente ou sem estoque suficiente.', v_item.idProduto
                USING ERRCODE = 'P0001';
        END IF;

        v_ids    := v_ids    || v_item.idProduto;
        v_qtds   := v_qtds   || v_item.quantidade::INT;
        v_precos := v_precos || v_preco;
        v_total  := v_total + v_preco * v_item.quantidade;
    END LOOP;

    INSERT INTO PedidoVenda (idCliente, valorTotal, status)
    VALUES (v_idCliente, v_total, 'Pendente')
    RETURNING idPedido INTO v_idPedido;

    INSERT INTO ItensPedido (idPedido, idProduto, quantidade, precoUnitario)
    SELECT v_idPedido, u.id, u.qtd, u.preco
    FROM unnest(v_ids, v_qtds, v_precos) AS u(id, qtd, preco);

    RETURN v_idPedido;
END;
$function$
```

Ver [ACID](../conceitos/acid.md); testes 7 a 14 no projeto Supabase.[^res-supabase]

[^sql-transacoes]: Script 04: venda transacional e versão
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
