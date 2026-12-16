package br.edu.ifpb.lfjoias.config;

import java.nio.charset.StandardCharsets;

import javax.crypto.spec.SecretKeySpec;

import org.springframework.boot.autoconfigure.security.oauth2.resource.OAuth2ResourceServerProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;

/**
 * Como a API confere a assinatura do token de login do Supabase.
 */
@Configuration
public class JwtConfig {

    /**
     * Projetos com o segredo JWT antigo (HS256) definem SUPABASE_JWT_SECRET;
     * os demais validam pela lista pública de chaves (JWKS) do projeto.
     */
    @Bean
    JwtDecoder jwtDecoder(LfJoiasProperties props, OAuth2ResourceServerProperties resourceServer) {
        String segredo = props.jwtSecret();
        if (segredo != null && !segredo.isBlank()) {
            SecretKeySpec chave = new SecretKeySpec(segredo.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            return NimbusJwtDecoder.withSecretKey(chave).macAlgorithm(MacAlgorithm.HS256).build();
        }
        // O Supabase assina com ES256 (chaves de curva elíptica) ou RS256
        return NimbusJwtDecoder.withJwkSetUri(resourceServer.getJwt().getJwkSetUri())
                .jwsAlgorithms(algs -> {
                    algs.add(SignatureAlgorithm.ES256);
                    algs.add(SignatureAlgorithm.RS256);
                })
                .build();
    }
}
