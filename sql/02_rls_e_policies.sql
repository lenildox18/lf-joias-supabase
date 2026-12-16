-- ============================================================
-- LF JOIAS - RLS SIMPLIFICADO (versão enxuta)
-- Rodar DEPOIS de 01_schema_e_dados.sql
-- ============================================================
-- REGRA GERAL (fácil de explicar):
-- - Cada tabela tem UMA política "dono ou admin" que cobre
--   SELECT, INSERT, UPDATE e DELETE ao mesmo tempo (FOR ALL).
-- - Exceção: Produto e CatalogoServico são um catálogo público,
--   então têm 2 políticas: uma de leitura livre (SELECT) e
--   outra de escrita só pra admin (FOR ALL).
-- - Administrador não tem NENHUMA política: só quem acessa
--   direto pelo SQL Editor consegue mexer nela.
-- ============================================================

-- ------------------------------------------------------------
-- 0. (Se já rodou a versão anterior) Remover políticas antigas
-- ------------------------------------------------------------
DROP POLICY IF EXISTS "cliente_select" ON Cliente;
DROP POLICY IF EXISTS "cliente_insert" ON Cliente;
DROP POLICY IF EXISTS "cliente_update" ON Cliente;
DROP POLICY IF EXISTS "cliente_delete" ON Cliente;
DROP POLICY IF EXISTS "produto_select" ON Produto;
DROP POLICY IF EXISTS "produto_insert" ON Produto;
DROP POLICY IF EXISTS "produto_update" ON Produto;
DROP POLICY IF EXISTS "produto_delete" ON Produto;
DROP POLICY IF EXISTS "catalogoservico_select" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_insert" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_update" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_delete" ON CatalogoServico;
DROP POLICY IF EXISTS "pedidovenda_select" ON PedidoVenda;
DROP POLICY IF EXISTS "pedidovenda_insert" ON PedidoVenda;
DROP POLICY IF EXISTS "pedidovenda_update" ON PedidoVenda;
DROP POLICY IF EXISTS "pedidovenda_delete" ON PedidoVenda;
DROP POLICY IF EXISTS "itenspedido_select" ON ItensPedido;
DROP POLICY IF EXISTS "itenspedido_insert" ON ItensPedido;
DROP POLICY IF EXISTS "itenspedido_update" ON ItensPedido;
DROP POLICY IF EXISTS "itenspedido_delete" ON ItensPedido;
DROP POLICY IF EXISTS "ordemservico_select" ON OrdemServico;
DROP POLICY IF EXISTS "ordemservico_insert" ON OrdemServico;
DROP POLICY IF EXISTS "ordemservico_update" ON OrdemServico;
DROP POLICY IF EXISTS "ordemservico_delete" ON OrdemServico;

-- (Se já rodou esta versão simplificada antes) Remover políticas novas também,
-- pra este script poder ser rodado de novo sem dar erro de "already exists"
DROP POLICY IF EXISTS "cliente_dono_ou_admin" ON Cliente;
DROP POLICY IF EXISTS "produto_leitura_publica" ON Produto;
DROP POLICY IF EXISTS "produto_escrita_admin" ON Produto;
DROP POLICY IF EXISTS "catalogoservico_leitura_publica" ON CatalogoServico;
DROP POLICY IF EXISTS "catalogoservico_escrita_admin" ON CatalogoServico;
DROP POLICY IF EXISTS "pedidovenda_dono_ou_admin" ON PedidoVenda;
DROP POLICY IF EXISTS "itenspedido_dono_ou_admin" ON ItensPedido;
DROP POLICY IF EXISTS "ordemservico_dono_ou_admin" ON OrdemServico;

-- ------------------------------------------------------------
-- 1. Ligar Cliente a um login do Supabase Auth
--    (pule se a coluna já existir no seu projeto)
-- ------------------------------------------------------------
ALTER TABLE Cliente
    ADD COLUMN IF NOT EXISTS user_id UUID UNIQUE REFERENCES auth.users(id);

-- ------------------------------------------------------------
-- 2. Tabela de Administradores
--    (pule se já existir no seu projeto)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Administrador (
    idUsuario UUID PRIMARY KEY REFERENCES auth.users(id)
);

-- ------------------------------------------------------------
-- 3. Ativar RLS em todas as tabelas
-- ------------------------------------------------------------
ALTER TABLE Cliente          ENABLE ROW LEVEL SECURITY;
ALTER TABLE Produto          ENABLE ROW LEVEL SECURITY;
ALTER TABLE CatalogoServico  ENABLE ROW LEVEL SECURITY;
ALTER TABLE PedidoVenda      ENABLE ROW LEVEL SECURITY;
ALTER TABLE ItensPedido      ENABLE ROW LEVEL SECURITY;
ALTER TABLE OrdemServico     ENABLE ROW LEVEL SECURITY;
ALTER TABLE Administrador    ENABLE ROW LEVEL SECURITY;

-- ------------------------------------------------------------
-- 4. Funções auxiliares (usadas dentro das políticas)
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN
LANGUAGE sql SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM Administrador WHERE idUsuario = auth.uid()); $$;

CREATE OR REPLACE FUNCTION is_owner_cliente(p_idCliente INT)
RETURNS BOOLEAN
LANGUAGE sql SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM Cliente WHERE idCliente = p_idCliente AND user_id = auth.uid()); $$;

CREATE OR REPLACE FUNCTION is_owner_pedido(p_idPedido INT)
RETURNS BOOLEAN
LANGUAGE sql SECURITY DEFINER SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1 FROM PedidoVenda pv
        JOIN Cliente c ON c.idCliente = pv.idCliente
        WHERE pv.idPedido = p_idPedido AND c.user_id = auth.uid()
    );
$$;

-- ------------------------------------------------------------
-- 5. POLÍTICAS (8 no total)
-- ------------------------------------------------------------

-- CLIENTE: dono do cadastro ou admin controla tudo
CREATE POLICY "cliente_dono_ou_admin" ON Cliente
    FOR ALL
    USING (is_admin() OR user_id = auth.uid())
    WITH CHECK (is_admin() OR user_id = auth.uid());

-- PRODUTO: leitura pública + escrita só admin
CREATE POLICY "produto_leitura_publica" ON Produto
    FOR SELECT USING (true);

CREATE POLICY "produto_escrita_admin" ON Produto
    FOR ALL USING (is_admin()) WITH CHECK (is_admin());

-- CATALOGOSERVICO: leitura pública + escrita só admin
CREATE POLICY "catalogoservico_leitura_publica" ON CatalogoServico
    FOR SELECT USING (true);

CREATE POLICY "catalogoservico_escrita_admin" ON CatalogoServico
    FOR ALL USING (is_admin()) WITH CHECK (is_admin());

-- PEDIDOVENDA: dono do pedido (via Cliente) ou admin controla tudo
CREATE POLICY "pedidovenda_dono_ou_admin" ON PedidoVenda
    FOR ALL
    USING (is_admin() OR is_owner_cliente(idCliente))
    WITH CHECK (is_admin() OR is_owner_cliente(idCliente));

-- ITENSPEDIDO: dono do pedido ao qual o item pertence, ou admin
CREATE POLICY "itenspedido_dono_ou_admin" ON ItensPedido
    FOR ALL
    USING (is_admin() OR is_owner_pedido(idPedido))
    WITH CHECK (is_admin() OR is_owner_pedido(idPedido));

-- ORDEMSERVICO: dono da OS (via Cliente) ou admin controla tudo
CREATE POLICY "ordemservico_dono_ou_admin" ON OrdemServico
    FOR ALL
    USING (is_admin() OR is_owner_cliente(idCliente))
    WITH CHECK (is_admin() OR is_owner_cliente(idCliente));

-- Administrador: nenhuma política (bloqueio total por padrão)

-- ------------------------------------------------------------
-- 6. Permissões (GRANTs)
-- ------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO anon, authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON Cliente, PedidoVenda, ItensPedido, OrdemServico
    TO authenticated;

GRANT SELECT ON Produto, CatalogoServico TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON Produto, CatalogoServico TO authenticated;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- ============================================================
-- Ativar o primeiro administrador (rode manualmente, uma vez,
-- com o UUID do seu usuário em Authentication > Users):
--
-- INSERT INTO Administrador (idUsuario)
-- VALUES ('cole-aqui-o-uuid-do-seu-usuario');
-- ============================================================
