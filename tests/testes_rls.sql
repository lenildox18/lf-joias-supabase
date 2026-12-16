-- ============================================================
-- LF JOIAS - TESTES AUTOMÁTICOS (RLS, venda, versão e Storage)
-- Rodar no SQL Editor do Supabase DEPOIS dos scripts 01 a 05.
-- ============================================================
-- Como funciona:
--   - Cria usuários, clientes, produtos e OS de teste.
--   - "Entra" como cada usuário (role authenticated + JWT simulado,
--     igual ao que a API do Supabase faz) e confere o que ele vê e
--     o que ele consegue alterar.
--   - No fim, desfaz TUDO (nada de teste fica no banco) e mostra uma
--     tabela com o resultado de cada teste.
--
-- Por que não testar direto no SQL Editor? Lá você é o usuário
-- postgres, dono das tabelas, e o dono ignora o RLS. O teste precisa
-- trocar de role para valer.
--
-- Uso:   SELECT * FROM testes.rodar();
-- ============================================================

CREATE SCHEMA IF NOT EXISTS testes;
GRANT USAGE ON SCHEMA testes TO anon, authenticated;

DROP FUNCTION IF EXISTS testes.rodar();
DROP TYPE IF EXISTS testes.resultado;
CREATE TYPE testes.resultado AS (teste TEXT, ok BOOLEAN, detalhe TEXT);

-- Troca o usuário da transação: NULL = visitante (anon)
CREATE OR REPLACE FUNCTION testes.entrar(p_uid UUID)
RETURNS VOID LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    PERFORM set_config('role', CASE WHEN p_uid IS NULL THEN 'anon' ELSE 'authenticated' END, true);
    PERFORM set_config('request.jwt.claims',
        CASE WHEN p_uid IS NULL THEN '{"role":"anon"}'
             ELSE json_build_object('sub', p_uid, 'role', 'authenticated')::TEXT END, true);
END $$;

-- Volta a ser o usuário que rodou o script (postgres)
CREATE OR REPLACE FUNCTION testes.sair()
RETURNS VOID LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    PERFORM set_config('role', 'none', true);
    PERFORM set_config('request.jwt.claims', '', true);
END $$;

GRANT EXECUTE ON FUNCTION testes.entrar(UUID), testes.sair() TO anon, authenticated;

CREATE OR REPLACE FUNCTION testes.rodar()
RETURNS TABLE (n INT, teste TEXT, resultado TEXT, detalhe TEXT)
LANGUAGE plpgsql SET search_path = public AS $$
DECLARE
    r        testes.resultado[] := '{}';
    u_a      UUID := gen_random_uuid();   -- cliente A
    u_b      UUID := gen_random_uuid();   -- cliente B
    u_adm    UUID := gen_random_uuid();   -- administrador
    c_a INT; c_b INT; p1 INT; p2 INT; s1 INT; os_a INT; os_b INT;
    ped_a INT; ped_b INT; ped_x INT;
    v_cnt INT; v_rows INT; v_num NUMERIC; v_ver INT; v_ver2 INT; v_txt TEXT;
BEGIN
    BEGIN
        -- ================= DADOS DE TESTE (como postgres) =================
        INSERT INTO auth.users (id, email) VALUES
            (u_a, 'teste-a@lfjoias.test'), (u_b, 'teste-b@lfjoias.test'), (u_adm, 'teste-admin@lfjoias.test');
        INSERT INTO Administrador (idUsuario) VALUES (u_adm);
        INSERT INTO Cliente (nome, cpf, telefone, user_id)
            VALUES ('Teste A', '900.000.000-01', '(83) 90000-0001', u_a) RETURNING idCliente INTO c_a;
        INSERT INTO Cliente (nome, cpf, telefone, user_id)
            VALUES ('Teste B', '900.000.000-02', '(83) 90000-0002', u_b) RETURNING idCliente INTO c_b;
        INSERT INTO Produto (nome, metal, tipo, precoVenda, estoque)
            VALUES ('Anel Teste', 'Prata 925', 'Anel', 100.00, 5) RETURNING idProduto INTO p1;
        INSERT INTO Produto (nome, metal, tipo, precoVenda, estoque)
            VALUES ('Brinco Teste', 'Ouro 18k', 'Brinco', 50.00, 1) RETURNING idProduto INTO p2;
        INSERT INTO CatalogoServico (nomeServico, precoBase, prazoMedioDias)
            VALUES ('Serviço Teste', 10.00, 1) RETURNING idTipoServico INTO s1;
        INSERT INTO OrdemServico (idCliente, idTipoServico, natureza, descricaoPeca, status)
            VALUES (c_a, s1, 'Reparo', 'Peça do A', 'Na Banca') RETURNING idOS INTO os_a;
        INSERT INTO OrdemServico (idCliente, idTipoServico, natureza, descricaoPeca, status)
            VALUES (c_b, s1, 'Reparo', 'Peça do B', 'Na Banca') RETURNING idOS INTO os_b;

        -- ================= VISITANTE (anon) =================
        PERFORM testes.entrar(NULL);
        BEGIN
            SELECT count(*) INTO v_cnt FROM Produto;
            r := r || ('Visitante não lê o catálogo', false, 'leu ' || v_cnt || ' produtos')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Visitante não lê o catálogo', true, 'acesso negado')::testes.resultado;
        END;
        BEGIN
            SELECT count(*) INTO v_cnt FROM PedidoVenda;
            r := r || ('Visitante não lê pedidos', false, 'leu ' || v_cnt)::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Visitante não lê pedidos', true, 'acesso negado')::testes.resultado;
        END;
        BEGIN
            PERFORM registrar_venda(jsonb_build_array(jsonb_build_object('idProduto', p1, 'quantidade', 1)));
            r := r || ('Visitante não compra', false, 'comprou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Visitante não compra', true, 'acesso negado')::testes.resultado;
        END;

        -- ================= CLIENTE A: CATÁLOGO =================
        PERFORM testes.entrar(u_a);
        SELECT count(*) INTO v_cnt FROM Produto WHERE idProduto IN (p1, p2);
        r := r || ('Cliente lê o catálogo de produtos', v_cnt = 2, v_cnt || ' de 2')::testes.resultado;
        BEGIN
            INSERT INTO Produto (nome, precoVenda, estoque) VALUES ('Intruso', 1, 1);
            r := r || ('Cliente não cadastra produto', false, 'cadastrou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não cadastra produto', true, 'bloqueado pelo RLS')::testes.resultado;
        END;
        BEGIN
            UPDATE Produto SET precoVenda = 1 WHERE idProduto = p1;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente não altera preço', v_rows = 0, v_rows || ' linha(s) alterada(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente não altera preço', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;

        -- ================= LAB 5: VENDA TRANSACIONAL =================
        ped_a := registrar_venda(jsonb_build_array(jsonb_build_object('idProduto', p1, 'quantidade', 2)));
        PERFORM testes.sair();
        SELECT estoque INTO v_cnt FROM Produto WHERE idProduto = p1;
        SELECT valorTotal INTO v_num FROM PedidoVenda WHERE idPedido = ped_a;
        r := r || ('Venda baixa o estoque (5 -> 3)', v_cnt = 3, 'estoque = ' || v_cnt)::testes.resultado;
        r := r || ('Venda calcula o total pelo preço do banco', v_num = 200.00, 'total = ' || v_num)::testes.resultado;
        SELECT count(*) INTO v_cnt FROM ItensPedido WHERE idPedido = ped_a;
        r := r || ('Venda grava os itens', v_cnt = 1, v_cnt || ' item')::testes.resultado;
        SELECT versao INTO v_ver FROM Produto WHERE idProduto = p1;
        r := r || ('Venda sobe a versão do produto', v_ver = 2, 'versão = ' || v_ver)::testes.resultado;

        PERFORM testes.entrar(u_a);
        BEGIN
            PERFORM registrar_venda(jsonb_build_array(
                jsonb_build_object('idProduto', p1, 'quantidade', 1),
                jsonb_build_object('idProduto', p2, 'quantidade', 5)));
            r := r || ('Venda sem estoque é recusada', false, 'vendeu')::testes.resultado;
        EXCEPTION WHEN raise_exception THEN
            r := r || ('Venda sem estoque é recusada', true, SQLERRM)::testes.resultado;
        END;
        PERFORM testes.sair();
        SELECT estoque INTO v_cnt FROM Produto WHERE idProduto = p1;
        r := r || ('Venda recusada não baixa nada (atomicidade)', v_cnt = 3, 'estoque do 1º item continua ' || v_cnt)::testes.resultado;
        SELECT count(*) INTO v_cnt FROM PedidoVenda WHERE idCliente = c_a;
        r := r || ('Venda recusada não cria pedido', v_cnt = 1, v_cnt || ' pedido do cliente A')::testes.resultado;

        PERFORM testes.entrar(u_b);
        ped_b := registrar_venda(jsonb_build_array(jsonb_build_object('idProduto', p2, 'quantidade', 1)), c_a);
        PERFORM testes.sair();
        SELECT idCliente INTO v_cnt FROM PedidoVenda WHERE idPedido = ped_b;
        r := r || ('Cliente não compra em nome de outro', v_cnt = c_b, 'pedido ficou para o cliente ' || CASE WHEN v_cnt = c_b THEN 'B' ELSE 'A' END)::testes.resultado;

        -- ================= CLIENTE A: PEDIDOS =================
        PERFORM testes.entrar(u_a);
        SELECT count(*), count(*) FILTER (WHERE idCliente <> c_a) INTO v_cnt, v_rows FROM PedidoVenda;
        r := r || ('Cliente vê só os próprios pedidos', v_cnt = 1 AND v_rows = 0, v_cnt || ' visível(is), ' || v_rows || ' de outros')::testes.resultado;
        SELECT count(*) INTO v_cnt FROM PedidoVenda WHERE idPedido = ped_b;
        r := r || ('Cliente não vê pedido de outro', v_cnt = 0, v_cnt || ' linha(s)')::testes.resultado;
        SELECT count(*) INTO v_cnt FROM ItensPedido WHERE idPedido = ped_b;
        r := r || ('Cliente não vê itens de outro', v_cnt = 0, v_cnt || ' linha(s)')::testes.resultado;
        BEGIN
            UPDATE PedidoVenda SET status = 'Pago', valorTotal = 1 WHERE idPedido = ped_a;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente não altera status/valor do próprio pedido', v_rows = 0, v_rows || ' linha(s) alterada(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente não altera status/valor do próprio pedido', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        BEGIN
            DELETE FROM PedidoVenda WHERE idPedido = ped_a;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente não apaga o próprio pedido', v_rows = 0, v_rows || ' linha(s) apagada(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente não apaga o próprio pedido', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        BEGIN
            INSERT INTO PedidoVenda (idCliente, valorTotal, status) VALUES (c_a, 1, 'Pago');
            r := r || ('Cliente não cria pedido direto na tabela', false, 'criou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não cria pedido direto na tabela', true, 'só pela função registrar_venda')::testes.resultado;
        END;

        -- ================= CLIENTE A: ORDENS DE SERVIÇO =================
        SELECT count(*), count(*) FILTER (WHERE idCliente <> c_a) INTO v_cnt, v_rows FROM OrdemServico;
        r := r || ('Cliente vê só as próprias OS', v_cnt = 1 AND v_rows = 0, v_cnt || ' visível(is), ' || v_rows || ' de outros')::testes.resultado;
        BEGIN
            INSERT INTO OrdemServico (idCliente, idTipoServico, natureza, descricaoPeca)
                VALUES (c_a, s1, 'Encomenda', 'Solicitação do A');
            r := r || ('Cliente abre solicitação de serviço', true, 'status Aguardando Aprovacao')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente abre solicitação de serviço', false, SQLERRM)::testes.resultado;
        END;
        BEGIN
            INSERT INTO OrdemServico (idCliente, idTipoServico, natureza, descricaoPeca, status)
                VALUES (c_a, s1, 'Reparo', 'Tentativa', 'Pronto');
            r := r || ('Cliente não abre OS já como Pronto', false, 'abriu')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não abre OS já como Pronto', true, 'bloqueado pelo WITH CHECK')::testes.resultado;
        END;
        BEGIN
            INSERT INTO OrdemServico (idCliente, idTipoServico, natureza, descricaoPeca)
                VALUES (c_b, s1, 'Reparo', 'OS em nome do B');
            r := r || ('Cliente não abre OS em nome de outro', false, 'abriu')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não abre OS em nome de outro', true, 'bloqueado pelo WITH CHECK')::testes.resultado;
        END;
        BEGIN
            UPDATE OrdemServico SET status = 'Entregue' WHERE idOS = os_a;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente não altera o andamento da própria OS', v_rows = 0, v_rows || ' linha(s) alterada(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente não altera o andamento da própria OS', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;

        -- ================= CLIENTE A: CADASTRO E ADMIN =================
        BEGIN
            UPDATE Cliente SET telefone = '(83) 91111-1111' WHERE idCliente = c_a;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente atualiza o próprio cadastro', v_rows = 1, v_rows || ' linha(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente atualiza o próprio cadastro', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        BEGIN
            UPDATE Cliente SET telefone = '(83) 92222-2222' WHERE idCliente = c_b;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Cliente não altera cadastro de outro', v_rows = 0, v_rows || ' linha(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Cliente não altera cadastro de outro', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        BEGIN
            UPDATE Cliente SET user_id = u_b WHERE idCliente = c_a;
            r := r || ('Cliente não passa o cadastro para outro login', false, 'passou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege OR unique_violation THEN
            r := r || ('Cliente não passa o cadastro para outro login', true, 'recusado')::testes.resultado;
        END;
        BEGIN
            SELECT count(*) INTO v_cnt FROM Administrador;
            r := r || ('Cliente não lê a tabela Administrador', v_cnt = 0, v_cnt || ' linha(s)')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não lê a tabela Administrador', true, 'acesso negado')::testes.resultado;
        END;
        BEGIN
            INSERT INTO Administrador (idUsuario) VALUES (u_a);
            r := r || ('Cliente não se promove a admin', false, 'virou admin')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não se promove a admin', true, 'bloqueado')::testes.resultado;
        END;

        -- ================= LAB 5: BLOQUEIO OTIMISTA NA OS =================
        SELECT versao INTO v_ver FROM OrdemServico WHERE idOS = os_a;
        BEGIN
            PERFORM atualizar_os(os_a, v_ver, 'Pronto');
            r := r || ('Cliente não usa atualizar_os', false, 'alterou')::testes.resultado;
        EXCEPTION WHEN no_data_found THEN
            r := r || ('Cliente não usa atualizar_os', true, 'sem permissão')::testes.resultado;
        END;
        PERFORM testes.sair();

        PERFORM testes.entrar(u_adm);
        SELECT versao INTO v_ver FROM OrdemServico WHERE idOS = os_a;
        BEGIN
            v_ver2 := atualizar_os(os_a, v_ver, 'Acabamento');
            r := r || ('Admin atualiza OS com a versão certa', v_ver2 = v_ver + 1, 'versão ' || v_ver || ' -> ' || v_ver2)::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Admin atualiza OS com a versão certa', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        BEGIN
            PERFORM atualizar_os(os_a, v_ver, 'Pronto', 999);
            r := r || ('Versão antiga gera conflito', false, 'sobrescreveu')::testes.resultado;
        EXCEPTION WHEN serialization_failure THEN
            r := r || ('Versão antiga gera conflito', true, 'conflito detectado')::testes.resultado;
        END;
        SELECT status INTO v_txt FROM OrdemServico WHERE idOS = os_a;
        r := r || ('Conflito não apaga a mudança anterior', v_txt = 'Acabamento', 'status = ' || v_txt)::testes.resultado;

        -- ================= ADMINISTRADOR =================
        SELECT count(*) INTO v_cnt FROM PedidoVenda WHERE idPedido IN (ped_a, ped_b);
        r := r || ('Admin vê pedidos de todos', v_cnt = 2, v_cnt || ' de 2')::testes.resultado;
        SELECT count(*) INTO v_cnt FROM OrdemServico WHERE idOS IN (os_a, os_b);
        r := r || ('Admin vê OS de todos', v_cnt = 2, v_cnt || ' de 2')::testes.resultado;
        BEGIN
            UPDATE Produto SET precoVenda = 120.00 WHERE idProduto = p1;
            GET DIAGNOSTICS v_rows = ROW_COUNT;
            r := r || ('Admin altera o catálogo', v_rows = 1, v_rows || ' linha(s)')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Admin altera o catálogo', false, 'erro: ' || SQLERRM)::testes.resultado;
        END;
        PERFORM cancelar_pedido(ped_a);
        PERFORM testes.sair();
        SELECT estoque INTO v_cnt FROM Produto WHERE idProduto = p1;
        SELECT status INTO v_txt FROM PedidoVenda WHERE idPedido = ped_a;
        r := r || ('Cancelar pedido devolve o estoque', v_cnt = 5 AND v_txt = 'Cancelado', 'estoque = ' || v_cnt || ', status = ' || v_txt)::testes.resultado;
        PERFORM testes.entrar(u_a);
        BEGIN
            PERFORM cancelar_pedido(ped_b);
            r := r || ('Cliente não cancela pedido', false, 'cancelou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não cancela pedido', true, 'só admin')::testes.resultado;
        END;

        -- ================= LAB 4: STORAGE =================
        PERFORM testes.entrar(u_adm);
        BEGIN
            INSERT INTO storage.objects (bucket_id, name) VALUES ('os-fotos', os_a || '/teste-entrada.jpg');
            INSERT INTO OSImagem (idOS, caminho, descricao) VALUES (os_a, os_a || '/teste-entrada.jpg', 'Foto de teste');
            r := r || ('Admin registra foto da peça na OS', true, os_a || '/teste-entrada.jpg')::testes.resultado;
        EXCEPTION WHEN OTHERS THEN
            r := r || ('Admin registra foto da peça na OS', false, SQLERRM)::testes.resultado;
        END;
        BEGIN
            INSERT INTO OSImagem (idOS, caminho) VALUES (os_a, os_b || '/fora-da-pasta.jpg');
            r := r || ('Caminho precisa estar na pasta da OS', false, 'aceitou')::testes.resultado;
        EXCEPTION WHEN check_violation THEN
            r := r || ('Caminho precisa estar na pasta da OS', true, 'CHECK recusou')::testes.resultado;
        END;

        PERFORM testes.entrar(u_a);
        SELECT count(*) INTO v_cnt FROM storage.objects WHERE bucket_id = 'os-fotos' AND name = os_a || '/teste-entrada.jpg';
        r := r || ('Dono da OS acessa a foto', v_cnt = 1, v_cnt || ' arquivo(s)')::testes.resultado;
        SELECT count(*) INTO v_cnt FROM OSImagem WHERE idOS = os_a;
        r := r || ('Dono da OS vê o registro da foto', v_cnt = 1, v_cnt || ' linha(s)')::testes.resultado;
        BEGIN
            INSERT INTO storage.objects (bucket_id, name) VALUES ('produtos', p1 || '/intruso.jpg');
            r := r || ('Cliente não envia foto de produto', false, 'enviou')::testes.resultado;
        EXCEPTION WHEN insufficient_privilege THEN
            r := r || ('Cliente não envia foto de produto', true, 'bloqueado')::testes.resultado;
        END;

        PERFORM testes.entrar(u_b);
        SELECT count(*) INTO v_cnt FROM storage.objects WHERE bucket_id = 'os-fotos' AND name = os_a || '/teste-entrada.jpg';
        r := r || ('Outro cliente não acessa a foto', v_cnt = 0, v_cnt || ' arquivo(s)')::testes.resultado;
        SELECT count(*) INTO v_cnt FROM OSImagem WHERE idOS = os_a;
        r := r || ('Outro cliente não vê o registro da foto', v_cnt = 0, v_cnt || ' linha(s)')::testes.resultado;

        -- ================= DESFAZ TUDO =================
        RAISE EXCEPTION USING ERRCODE = 'TT000', MESSAGE = 'fim dos testes';
    EXCEPTION WHEN SQLSTATE 'TT000' THEN
        NULL;  -- tudo o que foi feito dentro do bloco foi desfeito
    END;

    RETURN QUERY
        SELECT t.ord::INT, t.teste, CASE WHEN t.ok THEN 'OK' ELSE 'FALHOU' END, t.detalhe
        FROM unnest(r) WITH ORDINALITY AS t(teste, ok, detalhe, ord)
        UNION ALL
        SELECT NULL, 'TOTAL', count(*) FILTER (WHERE x.ok) || ' de ' || count(*) || ' OK', NULL
        FROM unnest(r) AS x
        ORDER BY 1 NULLS LAST;
END;
$$;

SELECT * FROM testes.rodar();
