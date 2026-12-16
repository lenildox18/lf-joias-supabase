package br.edu.ifpb.lfjoias.catalogo;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import br.edu.ifpb.lfjoias.catalogo.CatalogoService.Resultado;

/**
 * Rotas do catálogo. O cabeçalho X-Cache mostra o que aconteceu:
 * HIT (veio do Redis), MISS (veio do banco e foi guardado),
 * INVALIDADO (escrita apagou as cópias) ou BYPASS (não usa cache).
 */
@RestController
public class CatalogoController {

    private final CatalogoService catalogo;

    public CatalogoController(CatalogoService catalogo) {
        this.catalogo = catalogo;
    }

    @GetMapping("/produtos")
    public ResponseEntity<String> listarProdutos(@AuthenticationPrincipal Jwt usuario) {
        return responder(catalogo.listarProdutos(usuario.getTokenValue()));
    }

    @GetMapping("/produtos/{id}")
    public ResponseEntity<String> produto(@PathVariable int id, @AuthenticationPrincipal Jwt usuario) {
        return responder(catalogo.produto(id, usuario.getTokenValue()));
    }

    /** Corpo: {"versao": 3, "precovenda": 130.00} */
    @PutMapping("/produtos/{id}")
    public ResponseEntity<String> atualizarProduto(@PathVariable int id, @RequestBody String corpo,
                                                   @AuthenticationPrincipal Jwt usuario) {
        return responder(catalogo.atualizarProduto(id, corpo, usuario.getTokenValue()));
    }

    @GetMapping("/servicos")
    public ResponseEntity<String> listarServicos(@AuthenticationPrincipal Jwt usuario) {
        return responder(catalogo.listarServicos(usuario.getTokenValue()));
    }

    @GetMapping("/status")
    public ResponseEntity<String> status() {
        return ResponseEntity.ok().contentType(MediaType.APPLICATION_JSON).body("{\"status\":\"ok\"}");
    }

    static ResponseEntity<String> responder(Resultado r) {
        return ResponseEntity.status(r.status())
                .contentType(MediaType.APPLICATION_JSON)
                .header("X-Cache", r.cache())
                .body(r.corpo());
    }
}
