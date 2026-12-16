package br.edu.ifpb.lfjoias.cache;

import java.time.Duration;
import java.time.Instant;
import java.util.Arrays;
import java.util.Optional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

/**
 * Cache em Redis que nunca derruba a API.
 *
 * Se o Redis falhar (fora do ar ou lento além do tempo limite configurado),
 * a operação é tratada como MISS e a API segue lendo do banco. Depois de uma
 * falha, o Redis fica 10 segundos sem ser consultado, para que cada
 * requisição não espere o tempo limite de novo.
 */
@Component
public class RedisCacheStore implements CacheStore {

    private static final Logger log = LoggerFactory.getLogger(RedisCacheStore.class);
    private static final Duration PAUSA_APOS_FALHA = Duration.ofSeconds(10);

    private final StringRedisTemplate redis;
    private volatile Instant pausadoAte = Instant.EPOCH;

    public RedisCacheStore(StringRedisTemplate redis) {
        this.redis = redis;
    }

    @Override
    public Optional<String> buscar(String chave) {
        if (pausado()) return Optional.empty();
        try {
            return Optional.ofNullable(redis.opsForValue().get(chave));
        } catch (RuntimeException e) {
            falhou("buscar", e);
            return Optional.empty();
        }
    }

    @Override
    public void guardar(String chave, String valor, Duration validade) {
        if (pausado()) return;
        try {
            redis.opsForValue().set(chave, valor, validade);
        } catch (RuntimeException e) {
            falhou("guardar", e);
        }
    }

    @Override
    public void apagar(String... chaves) {
        // A invalidação é tentada mesmo durante a pausa: é a operação mais importante.
        try {
            redis.delete(Arrays.asList(chaves));
        } catch (RuntimeException e) {
            falhou("apagar", e);
        }
    }

    private boolean pausado() {
        return Instant.now().isBefore(pausadoAte);
    }

    private void falhou(String operacao, RuntimeException e) {
        pausadoAte = Instant.now().plus(PAUSA_APOS_FALHA);
        log.warn("Redis indisponível ao {}: {}. Seguindo sem cache por {}s.",
                operacao, e.getMessage(), PAUSA_APOS_FALHA.toSeconds());
    }
}
