package br.edu.ifpb.lfjoias.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Configurações da aplicação (prefixo "lfjoias" no application.properties).
 */
@ConfigurationProperties(prefix = "lfjoias")
public record LfJoiasProperties(Supabase supabase, Cache cache, String jwtSecret) {

    /** URL do projeto e chave pública (publishable/anon), que só identifica o projeto. */
    public record Supabase(String url, String chavePublica) { }

    /** Tempo de vida das chaves no Redis, em segundos. */
    public record Cache(long ttlProduto, long ttlLista) { }
}
