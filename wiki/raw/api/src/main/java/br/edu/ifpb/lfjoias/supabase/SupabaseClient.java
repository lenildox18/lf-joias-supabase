package br.edu.ifpb.lfjoias.supabase;

import org.springframework.http.HttpStatusCode;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import br.edu.ifpb.lfjoias.config.LfJoiasProperties;

/**
 * Acesso ao banco pela API REST do Supabase (PostgREST).
 *
 * Toda chamada leva o token do usuário que fez a requisição. Assim o
 * PostgreSQL recebe o usuário certo em auth.uid() e o RLS continua valendo:
 * a API não tem senha do banco nem um "superusuário" que ignore as políticas.
 */
@Component
public class SupabaseClient {

    private final RestClient http;

    public SupabaseClient(LfJoiasProperties props, RestClient.Builder builder) {
        this.http = builder
                .baseUrl(props.supabase().url() + "/rest/v1")
                .defaultHeader("apikey", props.supabase().chavePublica())
                .build();
    }

    /** GET em uma tabela/visão. Ex.: caminho = "produto?select=*&idproduto=eq.1" */
    public Resposta get(String caminho, String token) {
        return http.get().uri(caminho)
                .header("Authorization", "Bearer " + token)
                .accept(MediaType.APPLICATION_JSON)
                .exchange((req, res) -> new Resposta(res.getStatusCode(), corpo(res)));
    }

    /** PATCH que devolve as linhas alteradas (lista vazia = nenhuma linha). */
    public Resposta patch(String caminho, String json, String token) {
        return http.patch().uri(caminho)
                .header("Authorization", "Bearer " + token)
                .header("Prefer", "return=representation")
                .contentType(MediaType.APPLICATION_JSON)
                .body(json)
                .exchange((req, res) -> new Resposta(res.getStatusCode(), corpo(res)));
    }

    /** Chama uma função do banco. Ex.: rpc("registrar_venda", "{\"p_itens\": [...]}") */
    public Resposta rpc(String funcao, String json, String token) {
        return http.post().uri("/rpc/" + funcao)
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .body(json)
                .exchange((req, res) -> new Resposta(res.getStatusCode(), corpo(res)));
    }

    private static String corpo(org.springframework.http.client.ClientHttpResponse res) throws java.io.IOException {
        return new String(res.getBody().readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
    }

    /** Status HTTP e corpo JSON devolvidos pelo Supabase. */
    public record Resposta(HttpStatusCode status, String corpo) {
        public boolean ok() {
            return status.is2xxSuccessful();
        }
    }
}
