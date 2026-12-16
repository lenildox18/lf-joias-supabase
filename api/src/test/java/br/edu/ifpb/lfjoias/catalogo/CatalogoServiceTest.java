package br.edu.ifpb.lfjoias.catalogo;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;

import com.fasterxml.jackson.databind.ObjectMapper;

import br.edu.ifpb.lfjoias.cache.CacheStore;
import br.edu.ifpb.lfjoias.catalogo.CatalogoService.Resultado;
import br.edu.ifpb.lfjoias.config.LfJoiasProperties;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient.Resposta;

/** Testa a lógica de cache-aside sem Redis e sem Supabase de verdade. */
class CatalogoServiceTest {

    /** Cache em memória no lugar do Redis. */
    static class CacheEmMemoria implements CacheStore {
        final Map<String, String> dados = new HashMap<>();
        public Optional<String> buscar(String chave) { return Optional.ofNullable(dados.get(chave)); }
        public void guardar(String chave, String valor, Duration validade) { dados.put(chave, valor); }
        public void apagar(String... chaves) { for (String c : chaves) dados.remove(c); }
    }

    static final String TOKEN = "token-do-usuario";
    static final String PRODUTO_1 = "{\"idproduto\":1,\"nome\":\"Corrente\",\"precovenda\":120.00,\"estoque\":15,\"versao\":1}";

    CacheEmMemoria cache;
    SupabaseClient supabase;
    CatalogoService servico;

    @BeforeEach
    void preparar() {
        cache = new CacheEmMemoria();
        supabase = mock(SupabaseClient.class);
        LfJoiasProperties props = new LfJoiasProperties(
                new LfJoiasProperties.Supabase("http://supabase.teste", "chave"),
                new LfJoiasProperties.Cache(600, 120), null);
        servico = new CatalogoService(cache, supabase, new ObjectMapper(), props);
    }

    static Resposta ok(String corpo) {
        return new Resposta(HttpStatus.OK, corpo);
    }

    @Test
    void primeiraLeituraEhMissESegundaEhHitSemIrAoBanco() {
        when(supabase.get(contains("idproduto=eq.1"), eq(TOKEN))).thenReturn(ok("[" + PRODUTO_1 + "]"));

        Resultado primeira = servico.produto(1, TOKEN);
        Resultado segunda = servico.produto(1, TOKEN);

        assertThat(primeira.cache()).isEqualTo("MISS");
        assertThat(segunda.cache()).isEqualTo("HIT");
        assertThat(segunda.corpo()).isEqualTo(primeira.corpo());
        verify(supabase, times(1)).get(anyString(), anyString());
    }

    @Test
    void produtoInexistenteDa404ENaoVaiParaOCache() {
        when(supabase.get(anyString(), eq(TOKEN))).thenReturn(ok("[]"));

        Resultado r = servico.produto(99, TOKEN);

        assertThat(r.status()).isEqualTo(404);
        assertThat(cache.dados).isEmpty();
    }

    @Test
    void erroDoBancoNaoVaiParaOCache() {
        when(supabase.get(anyString(), eq(TOKEN)))
                .thenReturn(new Resposta(HttpStatus.UNAUTHORIZED, "{\"message\":\"JWT expired\"}"));

        Resultado r = servico.listarProdutos(TOKEN);

        assertThat(r.status()).isEqualTo(401);
        assertThat(cache.dados).isEmpty();
    }

    @Test
    void atualizacaoComVersaoCertaApagaOCacheDepoisDoCommit() {
        cache.dados.put(CatalogoService.chaveProduto(1), PRODUTO_1);
        cache.dados.put(CatalogoService.CHAVE_LISTA_PRODUTOS, "[" + PRODUTO_1 + "]");
        when(supabase.patch(contains("versao=eq.1"), anyString(), eq(TOKEN)))
                .thenReturn(ok("[{\"idproduto\":1,\"precovenda\":130.00,\"versao\":2}]"));

        Resultado r = servico.atualizarProduto(1, "{\"versao\":1,\"precovenda\":130.00}", TOKEN);

        assertThat(r.status()).isEqualTo(200);
        assertThat(r.cache()).isEqualTo("INVALIDADO");
        assertThat(cache.dados).isEmpty();
    }

    @Test
    void campoNaoEditavelNaoEhEnviadoAoBanco() {
        when(supabase.patch(anyString(), anyString(), eq(TOKEN))).thenReturn(ok("[{\"idproduto\":1,\"versao\":2}]"));

        servico.atualizarProduto(1, "{\"versao\":1,\"precovenda\":130.00,\"idproduto\":7,\"versao_extra\":1}", TOKEN);

        ArgumentCaptor<String> corpo = ArgumentCaptor.forClass(String.class);
        verify(supabase).patch(anyString(), corpo.capture(), eq(TOKEN));
        assertThat(corpo.getValue()).contains("precovenda").doesNotContain("idproduto").doesNotContain("versao");
    }

    @Test
    void versaoAntigaDa409EMantemOCache() {
        cache.dados.put(CatalogoService.chaveProduto(1), PRODUTO_1);
        when(supabase.patch(anyString(), anyString(), eq(TOKEN))).thenReturn(ok("[]"));
        when(supabase.rpc(eq("is_admin"), anyString(), eq(TOKEN))).thenReturn(ok("true"));
        when(supabase.get(contains("select=versao"), eq(TOKEN))).thenReturn(ok("[{\"versao\":2}]"));

        Resultado r = servico.atualizarProduto(1, "{\"versao\":1,\"precovenda\":130.00}", TOKEN);

        assertThat(r.status()).isEqualTo(409);
        assertThat(r.corpo()).contains("\"versaoAtual\":2");
        assertThat(cache.dados).containsKey(CatalogoService.chaveProduto(1));
    }

    @Test
    void clienteQueTentaAlterarRecebe403() {
        when(supabase.patch(anyString(), anyString(), eq(TOKEN))).thenReturn(ok("[]"));
        when(supabase.rpc(eq("is_admin"), anyString(), eq(TOKEN))).thenReturn(ok("false"));

        Resultado r = servico.atualizarProduto(1, "{\"versao\":1,\"precovenda\":1}", TOKEN);

        assertThat(r.status()).isEqualTo(403);
    }

    @Test
    void atualizacaoSemVersaoEhRecusadaSemIrAoBanco() {
        Resultado r = servico.atualizarProduto(1, "{\"precovenda\":130.00}", TOKEN);

        assertThat(r.status()).isEqualTo(400);
        verify(supabase, never()).patch(anyString(), anyString(), anyString());
    }

    @Test
    void vendaInvalidaOsProdutosVendidosEALista() {
        cache.dados.put(CatalogoService.chaveProduto(1), PRODUTO_1);
        cache.dados.put(CatalogoService.chaveProduto(2), "{}");
        cache.dados.put(CatalogoService.CHAVE_LISTA_PRODUTOS, "[]");

        servico.invalidarProdutos(List.of(1));

        assertThat(cache.dados).containsOnlyKeys(CatalogoService.chaveProduto(2));
    }
}
