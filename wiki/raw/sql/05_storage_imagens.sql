-- ============================================================
-- LF JOIAS - LABORATÓRIO 4: OBJECT STORAGE (Supabase Storage)
-- Rodar DEPOIS de 04_transacoes_e_versao.sql
-- ============================================================
-- Ideia: o arquivo (foto) fica num bucket; o banco guarda só o
-- caminho do arquivo. Binário dentro do PostgreSQL deixaria o banco
-- e os backups pesados.
--
-- Dois buckets, os dois PRIVADOS (sem URL pública):
--   produtos  -> fotos da vitrine.   Caminho: <idProduto>/<arquivo>
--   os-fotos  -> fotos da peça que o cliente deixou na banca,
--                registrando o estado em que ela chegou.
--                Caminho: <idOS>/<arquivo>
--
-- Quem pode o quê (políticas em storage.objects):
--   produtos : qualquer usuário logado baixa; só o admin envia/apaga
--   os-fotos : só o dono da OS e o admin baixam; só o admin envia/apaga
--
-- Para mostrar uma imagem privada, a aplicação pede uma URL assinada
-- (createSignedUrl), que vale por pouco tempo. A URL não é guardada
-- no banco porque expira.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Buckets: privados, até 5 MB, só imagens
-- ------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
    ('produtos', 'produtos', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
    ('os-fotos', 'os-fotos', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE
    SET public = EXCLUDED.public,
        file_size_limit = EXCLUDED.file_size_limit,
        allowed_mime_types = EXCLUDED.allowed_mime_types;

-- ------------------------------------------------------------
-- 2. Função que lê o número da pasta do caminho ("12/foto.jpg" -> 12)
--    Devolve NULL se a pasta não for um número, em vez de dar erro.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION id_da_pasta(p_caminho TEXT)
RETURNS INT
LANGUAGE sql IMMUTABLE SET search_path = public
AS $$
    SELECT CASE WHEN split_part(p_caminho, '/', 1) ~ '^[0-9]{1,9}$'
                THEN split_part(p_caminho, '/', 1)::INT END;
$$;

-- ------------------------------------------------------------
-- 3. Tabelas que guardam o caminho de cada imagem
--    O CHECK garante que o arquivo está na pasta do próprio produto/OS.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ProdutoImagem (
    idImagem  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    idProduto INT NOT NULL REFERENCES Produto (idProduto) ON DELETE CASCADE,
    caminho   TEXT NOT NULL UNIQUE,
    criadoEm  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_produtoimagem_pasta CHECK (id_da_pasta(caminho) = idProduto)
);

CREATE TABLE IF NOT EXISTS OSImagem (
    idImagem  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    idOS      INT NOT NULL REFERENCES OrdemServico (idOS) ON DELETE CASCADE,
    caminho   TEXT NOT NULL UNIQUE,
    descricao VARCHAR(100),          -- Ex: "Fecho quebrado, visto de frente"
    criadoEm  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_osimagem_pasta CHECK (id_da_pasta(caminho) = idOS)
);

CREATE INDEX IF NOT EXISTS idx_produtoimagem_produto ON ProdutoImagem (idProduto);
CREATE INDEX IF NOT EXISTS idx_osimagem_os ON OSImagem (idOS);

ALTER TABLE ProdutoImagem ENABLE ROW LEVEL SECURITY;
ALTER TABLE OSImagem      ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "produtoimagem_leitura" ON ProdutoImagem;
DROP POLICY IF EXISTS "produtoimagem_admin"   ON ProdutoImagem;
DROP POLICY IF EXISTS "osimagem_select"       ON OSImagem;
DROP POLICY IF EXISTS "osimagem_admin"        ON OSImagem;

CREATE POLICY "produtoimagem_leitura" ON ProdutoImagem
    FOR SELECT TO authenticated USING (true);
CREATE POLICY "produtoimagem_admin" ON ProdutoImagem
    FOR ALL TO authenticated USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

CREATE POLICY "osimagem_select" ON OSImagem
    FOR SELECT TO authenticated USING ((SELECT is_admin()) OR is_owner_os(idOS));
CREATE POLICY "osimagem_admin" ON OSImagem
    FOR ALL TO authenticated USING ((SELECT is_admin())) WITH CHECK ((SELECT is_admin()));

REVOKE ALL ON ProdutoImagem, OSImagem FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON ProdutoImagem, OSImagem TO authenticated;

-- ------------------------------------------------------------
-- 4. Políticas dos arquivos (tabela storage.objects do Supabase)
--    O RLS do banco protege as linhas acima; o arquivo em si é
--    protegido por estas políticas, que o Storage também respeita.
-- ------------------------------------------------------------
DROP POLICY IF EXISTS "lfjoias_produtos_leitura"  ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_produtos_envio"    ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_produtos_alterar"  ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_produtos_apagar"   ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_osfotos_leitura"   ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_osfotos_envio"     ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_osfotos_alterar"   ON storage.objects;
DROP POLICY IF EXISTS "lfjoias_osfotos_apagar"    ON storage.objects;

-- produtos
CREATE POLICY "lfjoias_produtos_leitura" ON storage.objects
    FOR SELECT TO authenticated
    USING (bucket_id = 'produtos');

CREATE POLICY "lfjoias_produtos_envio" ON storage.objects
    FOR INSERT TO authenticated
    WITH CHECK (bucket_id = 'produtos' AND public.is_admin()
                AND public.id_da_pasta(name) IS NOT NULL);

CREATE POLICY "lfjoias_produtos_alterar" ON storage.objects
    FOR UPDATE TO authenticated
    USING (bucket_id = 'produtos' AND public.is_admin())
    WITH CHECK (bucket_id = 'produtos' AND public.is_admin());

CREATE POLICY "lfjoias_produtos_apagar" ON storage.objects
    FOR DELETE TO authenticated
    USING (bucket_id = 'produtos' AND public.is_admin());

-- os-fotos
CREATE POLICY "lfjoias_osfotos_leitura" ON storage.objects
    FOR SELECT TO authenticated
    USING (bucket_id = 'os-fotos'
           AND (public.is_admin() OR public.is_owner_os(public.id_da_pasta(name))));

CREATE POLICY "lfjoias_osfotos_envio" ON storage.objects
    FOR INSERT TO authenticated
    WITH CHECK (bucket_id = 'os-fotos' AND public.is_admin()
                AND public.id_da_pasta(name) IS NOT NULL);

CREATE POLICY "lfjoias_osfotos_alterar" ON storage.objects
    FOR UPDATE TO authenticated
    USING (bucket_id = 'os-fotos' AND public.is_admin())
    WITH CHECK (bucket_id = 'os-fotos' AND public.is_admin());

CREATE POLICY "lfjoias_osfotos_apagar" ON storage.objects
    FOR DELETE TO authenticated
    USING (bucket_id = 'os-fotos' AND public.is_admin());
