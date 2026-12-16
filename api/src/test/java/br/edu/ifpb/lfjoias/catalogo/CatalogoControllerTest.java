package br.edu.ifpb.lfjoias.catalogo;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import br.edu.ifpb.lfjoias.catalogo.CatalogoService.Resultado;
import br.edu.ifpb.lfjoias.config.SecurityConfig;

/** Sem token de login, nem o cache é consultado. */
@WebMvcTest(CatalogoController.class)
@Import(SecurityConfig.class)
class CatalogoControllerTest {

    @Autowired
    MockMvc mvc;

    @MockitoBean
    CatalogoService catalogo;

    @MockitoBean
    JwtDecoder jwtDecoder;

    @Test
    void semTokenRecebe401() throws Exception {
        mvc.perform(get("/produtos/1")).andExpect(status().isUnauthorized());
    }

    @Test
    void comTokenRecebeOProdutoEOCabecalhoXCache() throws Exception {
        when(catalogo.produto(eq(1), anyString())).thenReturn(new Resultado(200, "{\"idproduto\":1}", "HIT"));

        mvc.perform(get("/produtos/1").with(jwt()))
                .andExpect(status().isOk())
                .andExpect(header().string("X-Cache", "HIT"));
    }

    @Test
    void statusEhPublico() throws Exception {
        mvc.perform(get("/status")).andExpect(status().isOk());
    }
}
