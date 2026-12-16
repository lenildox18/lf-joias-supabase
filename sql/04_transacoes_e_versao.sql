-- ============================================================
-- LF JOIAS - LABORATÓRIO 5: ACID NA VENDA E BLOQUEIO OTIMISTA
-- Rodar DEPOIS de 03_rls_por_comando.sql
-- ============================================================
-- 1. Regras de consistência no próprio banco (CHECK)
-- 2. registrar_venda: cria pedido + itens e baixa o estoque numa
--    única transação (tudo ou nada)
-- 3. cancelar_pedido: devolve o estoque de um pedido cancelado
-- 4. Coluna versao em Produto e OrdemServico + atualizar_os:
--    bloqueio otimista contra a "atualização perdida"
-- ============================================================

-- ------------------------------------------------------------
-- 1. CONSISTÊNCIA (o "C" de ACID): o banco recusa dados inválidos
--    mesmo que a aplicação erre
-- ------------------------------------------------------------
ALTER TABLE Produto      DROP CONSTRAINT IF EXISTS ck_produto_estoque;
ALTER TABLE Produto      ADD  CONSTRAINT ck_produto_estoque CHECK (estoque >= 0);
ALTER TABLE Produto      DROP CONSTRAINT IF EXISTS ck_produto_preco;
ALTER TABLE Produto      ADD  CONSTRAINT ck_produto_preco CHECK (precoVenda >= 0);
ALTER TABLE ItensPedido  DROP CONSTRAINT IF EXISTS ck_itens_quantidade;
ALTER TABLE ItensPedido  ADD  CONSTRAINT ck_itens_quantidade CHECK (quantidade > 0);
ALTER TABLE PedidoVenda  DROP CONSTRAINT IF EXISTS ck_pedido_status;
ALTER TABLE PedidoVenda  ADD  CONSTRAINT ck_pedido_status CHECK (status IN ('Pendente', 'Pago', 'Cancelado'));

-- ------------------------------------------------------------
-- 2. VERSÃO para bloqueio otimista
--    Um gatilho soma 1 na versão a cada UPDATE, venha de onde vier.
--    Quem quer atualizar com segurança envia a versão que leu:
--        UPDATE ... WHERE id = ? AND versao = <versão lida>
--    Se outra pessoa salvou antes, a versão já mudou e nenhuma
--    linha é afetada: é um conflito, e nada é sobrescrito.
-- ------------------------------------------------------------
ALTER TABLE Produto      ADD COLUMN IF NOT EXISTS versao INT NOT NULL DEFAULT 1;
ALTER TABLE OrdemServico ADD COLUMN IF NOT EXISTS versao INT NOT NULL DEFAULT 1;

CREATE OR REPLACE FUNCTION incrementar_versao()
RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = public
AS $$
BEGIN
    NEW.versao := OLD.versao + 1;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_produto_versao ON Produto;
CREATE TRIGGER trg_produto_versao BEFORE UPDATE ON Produto
    FOR EACH ROW EXECUTE FUNCTION incrementar_versao();

DROP TRIGGER IF EXISTS trg_ordemservico_versao ON OrdemServico;
CREATE TRIGGER trg_ordemservico_versao BEFORE UPDATE ON OrdemServico
    FOR EACH ROW EXECUTE FUNCTION incrementar_versao();

-- ------------------------------------------------------------
-- 3. REGISTRAR VENDA (atomicidade + isolamento)
--    Parâmetro: lista de itens em JSON, por exemplo
--      SELECT registrar_venda('[{"idProduto": 1, "quantidade": 2}]');
--    - Cliente comum: a venda é sempre feita para o próprio cadastro.
--    - Administrador: pode informar p_idCliente (venda no balcão).
--    - O preço vem do banco (precoVenda), nunca do cliente.
--    - O estoque só baixa se houver quantidade suficiente; o UPDATE
--      com "estoque >= quantidade" trava a linha do produto, então
--      duas compras simultâneas do último item não passam as duas.
--    - Os produtos são processados em ordem de id: duas vendas
--      travam as linhas na mesma ordem, o que evita deadlock.
--    - Qualquer erro desfaz tudo: pedido, itens e estoque.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION registrar_venda(p_itens JSONB, p_idCliente INT DEFAULT NULL)
RETURNS INT
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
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
$$;

-- ------------------------------------------------------------
-- 4. CANCELAR PEDIDO (só administrador): devolve o estoque
--    e marca o pedido como Cancelado, também numa transação só.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION cancelar_pedido(p_idPedido INT)
RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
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
$$;

-- ------------------------------------------------------------
-- 5. ATUALIZAR OS COM BLOQUEIO OTIMISTA
--    SECURITY INVOKER: roda com as permissões de quem chama, então
--    o RLS continua valendo (só o administrador altera uma OS).
--    Retorna a nova versão. Erros:
--      40001 -> conflito: alguém salvou a OS antes (versão mudou)
--      P0002 -> OS inexistente ou fora do alcance do usuário
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION atualizar_os(
    p_idOS INT,
    p_versao INT,
    p_status VARCHAR DEFAULT NULL,
    p_valorOrcamento NUMERIC DEFAULT NULL,
    p_previsaoEntrega DATE DEFAULT NULL
)
RETURNS INT
LANGUAGE plpgsql SECURITY INVOKER SET search_path = public
AS $$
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
$$;

-- ------------------------------------------------------------
-- 6. Permissões das funções: só usuários logados
-- ------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION registrar_venda(JSONB, INT), cancelar_pedido(INT),
    atualizar_os(INT, INT, VARCHAR, NUMERIC, DATE), incrementar_versao() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION registrar_venda(JSONB, INT), cancelar_pedido(INT),
    atualizar_os(INT, INT, VARCHAR, NUMERIC, DATE) TO authenticated;
