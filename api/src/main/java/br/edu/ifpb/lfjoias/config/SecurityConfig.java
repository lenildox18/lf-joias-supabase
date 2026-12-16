package br.edu.ifpb.lfjoias.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

/**
 * Toda rota (menos /status) exige o token de login do Supabase.
 *
 * Isso importa para o cache: o catálogo só pode ser lido por usuários
 * autenticados (regra 7 do minimundo). Como uma resposta servida do Redis
 * nem chega ao banco, a API precisa conferir o token ANTES de olhar o cache;
 * senão um visitante leria pelo cache o que o RLS negaria no banco.
 */
@Configuration
public class SecurityConfig {

    @Bean
    SecurityFilterChain filtros(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.GET, "/status").permitAll()
                .anyRequest().authenticated())
            .oauth2ResourceServer(o -> o.jwt(jwt -> { }));
        return http.build();
    }
}
