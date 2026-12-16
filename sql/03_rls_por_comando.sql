-- ============================================================
-- LF JOIAS - LABORATÓRIO 1 (revisão): POLÍTICAS POR COMANDO
-- Rodar DEPOIS de 01_schema_e_dados.sql e 02_rls_e_policies.sql
-- ============================================================
-- O que muda em relação ao 02:
--
-- 1. As políticas FOR ALL foram separadas por comando.
--    Antes, o dono de um pedido podia fazer UPDATE e DELETE nele,
--    inclusive mudar o status para 'Pago' ou alterar o valor.
--    Agora:
--      - PedidoVenda e ItensPedido: o cliente só LÊ os próprios.
--        Uma compra é criada pela função registrar_venda (script 04),
--        que calcula o total e baixa o estoque.
--      - OrdemServico: o cliente lê as próprias e pode ABRIR uma
--        solicitação, mas só com status 'Aguardando Aprovacao' e sem
--        valor/datas definidos. Quem altera ou apaga é o administrador.
--      - Cliente: o dono lê e atualiza o próprio cadastro; só o
--        administrador apaga.
--
-- 2. Catálogo só para usuários autenticados, como diz a regra 7
--    do minimundo ("qualquer usuário autenticado pode consultar").
--    A role anon (visitante sem login) perde o acesso.
--
-- 3. As políticas valem só para a role authenticated (TO authenticated)
--    e chamam as funções dentro de (SELECT ...). Assim o PostgreSQL
--    avalia a função uma vez por consulta, e não uma vez por linha.
-- ============================================================

-- ------------------------------------------------------------
-- 0. Remover as políticas antigas (FOR ALL) e as desta versão
--    (para o script poder ser rodado mais de uma vez)
-- ------------------------------------------------------------
DROP POLICY IF EXISTS "cliente_dono_ou_admin"           ON Cliente;
DROP POLICY IF EXISTS "pedidovenda_dono_ou_admin"       ON PedidoVenda;
DROP POLICY IF EXISTS "itenspedido_dono_ou_admin"       ON ItensPedido;
DROP POLICY IF EXISTS "ordemservico_dono_ou_admin"      ON OrdemServico;
DROP POLICY IF EXISTS "produto_leitura_publica"         ON Produto;
DROP POLICY IF EXISTS "produto_escrita_admin"           ON Produto;
DROP POLICY IF EXISTS "catalogoservico_leitura_publica" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_escrita_admin"   ON CatalogoServico;

DROP POLICY IF EXISTS "cliente_select"         ON Cliente;
DROP POLICY IF EXISTS "cliente_insert"         ON Cliente;
DROP POLICY IF EXISTS "cliente_update"         ON Cliente;
DROP POLICY IF EXISTS "cliente_delete"         ON Cliente;
DROP POLICY IF EXISTS "pedidovenda_select"     ON PedidoVenda;
DROP POLICY IF EXISTS "pedidovenda_admin"      ON PedidoVenda;
DROP POLICY IF EXISTS "itenspedido_select"     ON ItensPedido;
DROP POLICY IF EXISTS "itenspedido_admin"      ON ItensPedido;
DROP POLICY IF EXISTS "ordemservico_select"    ON OrdemServico;
DROP POLICY IF EXISTS "ordemservico_solicitar" ON OrdemServico;
DROP POLICY IF EXISTS "ordemservico_admin"     ON OrdemServico;
DROP POLICY IF EXISTS "produto_leitura"        ON Produto;
DROP POLICY IF EXISTS "produto_admin"          ON Produto;
DROP POLICY IF EXISTS "catalogoservico_leitura" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_admin"  ON CatalogoServico;

-- ------------------------------------------------------------
-- 1. Nova função auxiliar: a OS pertence ao usuário logado?
--    (usada também pelas políticas do Storage, no script 05)
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION is_owner_os(p_idOS INT)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1 FROM OrdemServico os
        JOIN Cliente c ON c.idCliente = os.idCliente
        WHERE os.idOS = p_idOS AND c.user_id = auth.uid()
    );
$$;

-- As funções auxiliares não precisam ser chamadas por visitantes
REVOKE EXECUTE ON FUNCTION is_admin(), is_owner_cliente(INT), is_owner_pedido(INT), is_owner_os(INT) FROM PUBLIC, anon;
GRANT  EXECUTE ON FUNCTION is_admin(), is_owner_cliente(INT), is_owner_pedido(INT), is_owner_os(INT) TO authenticated;

-- ------------------------------------------------------------
-- 2. CLIENTE
-- ------------------------------------------------------------
CREATE POLICY "cliente_select" ON Cliente
    FOR SELECT TO authenticated
    USING ((SELECT is_admin()) OR user_id = (SELECT auth.uid()));

-- Um usuário pode criar o próprio cadastro (ligado ao próprio login)
CREATE POLICY "cliente_insert" ON Cliente
    FOR INSERT TO authenticated
    WITH CHECK ((SELECT is_admin()) OR user_id = (SELECT auth.uid()));

-- O dono atualiza o próprio cadastro, mas não consegue passá-lo para outro login
CREATE POLICY "cliente_update" ON Cliente
    FOR UPDATE TO authenticated
    USING      ((SELECT is_admin()) OR user_id = (SELECT auth.uid()))
    WITH CHECK ((SELECT is_admin()) OR user_id = (SELECT auth.uid()));

CREATE POLICY "cliente_delete" ON Cliente
    FOR DELETE TO authenticated
    USING ((SELECT is_admin()));

-- ------------------------------------------------------------
-- 3. PEDIDOVENDA e ITENSPEDIDO: cliente só lê; admin faz tudo
-- ------------------------------------------------------------
CREATE POLICY "pedidovenda_select" ON PedidoVenda
    FOR SELECT TO authenticated
    USING ((SELECT is_admin()) OR is_owner_cliente(idCliente));

CREATE POLICY "pedidovenda_admin" ON PedidoVenda
    FOR ALL TO authenticated
    USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

CREATE POLICY "itenspedido_select" ON ItensPedido
    FOR SELECT TO authenticated
    USING ((SELECT is_admin()) OR is_owner_pedido(idPedido));

CREATE POLICY "itenspedido_admin" ON ItensPedido
    FOR ALL TO authenticated
    USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

-- ------------------------------------------------------------
-- 4. ORDEMSERVICO
-- ------------------------------------------------------------
CREATE POLICY "ordemservico_select" ON OrdemServico
    FOR SELECT TO authenticated
    USING ((SELECT is_admin()) OR is_owner_cliente(idCliente));

-- O cliente pode abrir uma solicitação de serviço para si mesmo,
-- mas o orçamento, as datas e o andamento ficam com a loja.
CREATE POLICY "ordemservico_solicitar" ON OrdemServico
    FOR INSERT TO authenticated
    WITH CHECK (
        is_owner_cliente(idCliente)
        AND status = 'Aguardando Aprovacao'
        AND valorOrcamento IS NULL
        AND previsaoEntrega IS NULL
        AND dataConclusao IS NULL
    );

CREATE POLICY "ordemservico_admin" ON OrdemServico
    FOR ALL TO authenticated
    USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

-- ------------------------------------------------------------
-- 5. CATÁLOGO: autenticado lê, admin escreve
-- ------------------------------------------------------------
CREATE POLICY "produto_leitura" ON Produto
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "produto_admin" ON Produto
    FOR ALL TO authenticated
    USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

CREATE POLICY "catalogoservico_leitura" ON CatalogoServico
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "catalogoservico_admin" ON CatalogoServico
    FOR ALL TO authenticated
    USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

-- ------------------------------------------------------------
-- 6. PERMISSÕES (GRANT)
--    No Supabase, tabelas novas em public já recebem GRANT para anon
--    e authenticated. Aqui retiramos tudo do visitante (anon): sem
--    login, nenhuma tabela da loja pode ser consultada nem alterada.
-- ------------------------------------------------------------
REVOKE ALL ON Cliente, Produto, CatalogoServico, PedidoVenda, ItensPedido, OrdemServico, Administrador FROM anon;

GRANT SELECT, INSERT, UPDATE, DELETE
    ON Cliente, Produto, CatalogoServico, PedidoVenda, ItensPedido, OrdemServico
    TO authenticated;

-- ------------------------------------------------------------
-- 7. Índices nas colunas usadas pelas políticas
--    (o PostgreSQL não cria índice automático para chave estrangeira)
-- ------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_pedidovenda_cliente  ON PedidoVenda (idCliente);
CREATE INDEX IF NOT EXISTS idx_itenspedido_pedido   ON ItensPedido (idPedido);
CREATE INDEX IF NOT EXISTS idx_ordemservico_cliente ON OrdemServico (idCliente);
