package br.edu.ifpb.lfjoias.cache;

import java.time.Duration;
import java.util.Optional;

/**
 * O que a API precisa de um cache. A implementação real usa Redis
 * ({@link RedisCacheStore}); os testes usam uma versão em memória.
 */
public interface CacheStore {

    /** Valor guardado, ou vazio se não existir (ou se o cache estiver fora do ar). */
    Optional<String> buscar(String chave);

    /** Guarda o valor com tempo de vida. Falhas são ignoradas. */
    void guardar(String chave, String valor, Duration validade);

    /** Apaga as chaves (invalidação). Falhas são ignoradas. */
    void apagar(String... chaves);
}
