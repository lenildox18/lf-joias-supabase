package br.edu.ifpb.lfjoias.catalogo;

import java.time.Duration;
import java.util.Iterator;
import java.util.Optional;
import java.util.Set;

import org.springframework.stereotype.Service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

import br.edu.ifpb.lfjoias.cache.CacheStore;
import br.edu.ifpb.lfjoias.config.LfJoiasProperties;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient.Resposta;

/**
 * CACHE-ASIDE do catálogo.
 *
 * Leitura:  Redis -> achou (HIT): devolve
 *                 -> não achou (MISS): Supabase -> guarda no Redis -> devolve
 * Escrita:  Supabase (commit) -> apaga as chaves no Redis
 *
 * Só o catálogo (produtos e serviços) passa pelo cache: é igual para todos
 * os usuários logados, muito lido e pouco alterado. Pedidos e ordens de
 * serviço NUNCA são guardados aqui, porque o Redis não aplica o RLS e uma
 * cópia compartilhada poderia ser entregue ao cliente errado.
 */
@Service
public class CatalogoService {

    static final String CHAVE_LISTA_PRODUTOS = "lfjoias:produtos";
    static final String CHAVE_SERVICOS = "lfjoias:servicos";

    /** Campos que o administrador pode alterar num produto. */
    private static final Set<String> CAMPOS_EDITAVEIS = Set.of("nome", "metal", "tipo", "precovenda", "estoque");

    private final CacheStore cache;
    private final SupabaseClient supabase;
    private final ObjectMapper json;
    private final Duration ttlProduto;
    private final Duration ttlLista;

    public CatalogoService(CacheStore cache, SupabaseClient supabase, ObjectMapper json, LfJoiasProperties props) {
        this.cache = cache;
        this.supabase = supabase;
        this.json = json;
        this.ttlProduto = Duration.ofSeconds(props.cache().ttlProduto());
        this.ttlLista = Duration.ofSeconds(props.cache().ttlLista());
    }

    static String chaveProduto(int id) {
        return "lfjoias:produto:" + id;
    }

    /** Resposta da API: status HTTP, corpo JSON e o que aconteceu no cache. */
    public record Resultado(int status, String corpo, String cache) { }

    // ------------------------------------------------------------ leitura

    public Resultado produto(int id, String token) {
        String chave = chaveProduto(id);
        Optional<String> emCache = cache.buscar(chave);
        if (emCache.isPresent()) {
            return new Resultado(200, emCache.get(), "HIT");
        }
        Resposta r = supabase.get("/produto?select=*&idproduto=eq." + id, token);
        if (!r.ok()) {
            return new Resultado(r.status().value(), r.corpo(), "MISS");
        }
        JsonNode linhas = ler(r.corpo());
        if (linhas.isEmpty()) {
            return new Resultado(404, "{\"erro\":\"Produto não encontrado\"}", "MISS");
        }
        String produto = linhas.get(0).toString();
        cache.guardar(chave, produto, ttlProduto);
        return new Resultado(200, produto, "MISS");
    }

    public Resultado listarProdutos(String token) {
        return lerLista(CHAVE_LISTA_PRODUTOS, "/produto?select=*&order=idproduto", token);
    }

    public Resultado listarServicos(String token) {
        return lerLista(CHAVE_SERVICOS, "/catalogoservico?select=*&order=idtiposervico", token);
    }

    private Resultado lerLista(String chave, String caminho, String token) {
        Optional<String> emCache = cache.buscar(chave);
        if (emCache.isPresent()) {
            return new Resultado(200, emCache.get(), "HIT");
        }
        Resposta r = supabase.get(caminho, token);
        if (r.ok()) {
            cache.guardar(chave, r.corpo(), ttlLista);
        }
        return new Resultado(r.status().value(), r.corpo(), "MISS");
    }

    // ------------------------------------------------------------ escrita

    /**
     * Atualiza um produto com BLOQUEIO OTIMISTA: só grava se a versão
     * enviada ainda for a do banco. Depois do commit, apaga o cache.
     */
    public Resultado atualizarProduto(int id, String corpoRequisicao, String token) {
        JsonNode entrada = ler(corpoRequisicao);
        JsonNode versao = entrada.get("versao");
        if (versao == null || !versao.canConvertToInt()) {
            return new Resultado(400, "{\"erro\":\"Informe a versao que você leu\"}", "BYPASS");
        }
        ObjectNode campos = json.createObjectNode();
        Iterator<String> nomes = entrada.fieldNames();
        while (nomes.hasNext()) {
            String nome = nomes.next();
            if (CAMPOS_EDITAVEIS.contains(nome)) {
                campos.set(nome, entrada.get(nome));
            }
        }
        if (campos.isEmpty()) {
            return new Resultado(400, "{\"erro\":\"Nenhum campo editável informado\"}", "BYPASS");
        }

        Resposta r = supabase.patch(
                "/produto?idproduto=eq." + id + "&versao=eq." + versao.asInt(), campos.toString(), token);
        if (!r.ok()) {
            return new Resultado(r.status().value(), r.corpo(), "BYPASS");
        }

        JsonNode alteradas = ler(r.corpo());
        if (alteradas.isEmpty()) {
            return explicarNenhumaLinha(id, token);
        }

        // O PostgREST só responde depois do commit: agora é seguro invalidar.
        cache.apagar(chaveProduto(id), CHAVE_LISTA_PRODUTOS);
        return new Resultado(200, alteradas.get(0).toString(), "INVALIDADO");
    }

    /** Após uma venda o estoque mudou: as cópias desses produtos ficam velhas. */
    public void invalidarProdutos(Iterable<Integer> ids) {
        for (Integer id : ids) {
            cache.apagar(chaveProduto(id));
        }
        cache.apagar(CHAVE_LISTA_PRODUTOS);
    }

    /**
     * Nenhuma linha alterada tem três causas possíveis:
     * o usuário não é administrador (o RLS filtrou), o produto não existe,
     * ou a versão mudou (outra pessoa salvou antes).
     */
    private Resultado explicarNenhumaLinha(int id, String token) {
        Resposta admin = supabase.rpc("is_admin", "{}", token);
        if (!admin.ok() || !"true".equals(admin.corpo().trim())) {
            return new Resultado(403, "{\"erro\":\"Apenas o administrador altera o catálogo\"}", "BYPASS");
        }
        Resposta atual = supabase.get("/produto?select=versao&idproduto=eq." + id, token);
        if (atual.ok() && !ler(atual.corpo()).isEmpty()) {
            return new Resultado(409,
                    "{\"erro\":\"Conflito: o produto foi alterado por outra pessoa\",\"versaoAtual\":"
                            + ler(atual.corpo()).get(0).get("versao") + "}",
                    "BYPASS");
        }
        return new Resultado(404, "{\"erro\":\"Produto não encontrado\"}", "BYPASS");
    }

    private JsonNode ler(String texto) {
        try {
            return json.readTree(texto == null || texto.isBlank() ? "{}" : texto);
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("JSON inválido", e);
        }
    }
}
