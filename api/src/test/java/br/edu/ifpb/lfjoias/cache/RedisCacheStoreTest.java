package br.edu.ifpb.lfjoias.cache;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Duration;

import org.junit.jupiter.api.Test;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;

/** Se o Redis cair, a API continua funcionando, só que sem cache. */
class RedisCacheStoreTest {

    @Test
    @SuppressWarnings("unchecked")
    void redisForaDoArViraMissEPausaAsConsultas() {
        StringRedisTemplate template = mock(StringRedisTemplate.class);
        ValueOperations<String, String> valores = mock(ValueOperations.class);
        when(template.opsForValue()).thenReturn(valores);
        when(valores.get(anyString())).thenThrow(new RedisConnectionFailureException("Redis fora do ar"));
        RedisCacheStore cache = new RedisCacheStore(template);

        assertThat(cache.buscar("lfjoias:produto:1")).isEmpty();   // falha tratada como MISS
        assertThat(cache.buscar("lfjoias:produto:1")).isEmpty();   // em pausa: nem tenta
        cache.guardar("lfjoias:produto:1", "{}", Duration.ofMinutes(1));

        verify(valores, times(1)).get(anyString());
    }
}
