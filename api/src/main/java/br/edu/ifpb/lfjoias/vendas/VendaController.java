package br.edu.ifpb.lfjoias.vendas;

import java.util.ArrayList;
import java.util.List;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import br.edu.ifpb.lfjoias.catalogo.CatalogoService;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient;
import br.edu.ifpb.lfjoias.supabase.SupabaseClient.Resposta;

/**
 * Compras e pedidos. Nada aqui usa o cache: são dados pessoais,
 * protegidos pelo RLS, e o preço/estoque precisam ser os do banco.
 */
@RestController
public class VendaController {

    private final SupabaseClient supabase;
    private final CatalogoService catalogo;
    private final ObjectMapper json;

    public VendaController(SupabaseClient supabase, CatalogoService catalogo, ObjectMapper json) {
        this.supabase = supabase;
        this.catalogo = catalogo;
        this.json = json;
    }

    /**
     * Corpo: {"itens": [{"idProduto": 1, "quantidade": 2}]}
     * Chama a função registrar_venda (laboratório 5): pedido, itens e baixa
     * de estoque numa transação. Depois, apaga do cache os produtos vendidos,
     * cujo estoque mudou.
     */
    @PostMapping("/vendas")
    public ResponseEntity<String> comprar(@RequestBody String corpo, @AuthenticationPrincipal Jwt usuario)
            throws JsonProcessingException {
        JsonNode itens = json.readTree(corpo).path("itens");
        if (!itens.isArray() || itens.isEmpty()) {
            return resposta(400, "{\"erro\":\"Informe os itens da compra\"}");
        }
        String parametros = json.createObjectNode().set("p_itens", itens).toString();
        Resposta r = supabase.rpc("registrar_venda", parametros, usuario.getTokenValue());
        if (r.ok()) {
            List<Integer> vendidos = new ArrayList<>();
            itens.forEach(i -> vendidos.add(i.path("idProduto").asInt()));
            catalogo.invalidarProdutos(vendidos);
            return resposta(201, "{\"idPedido\":" + r.corpo().trim() + "}");
        }
        return resposta(r.status().value(), r.corpo());
    }

    /** Pedidos do usuário logado. O RLS garante que só voltam os dele. */
    @GetMapping("/meus-pedidos")
    public ResponseEntity<String> meusPedidos(@AuthenticationPrincipal Jwt usuario) {
        Resposta r = supabase.get("/pedidovenda?select=*,itenspedido(*)&order=datapedido.desc",
                usuario.getTokenValue());
        return resposta(r.status().value(), r.corpo());
    }

    private static ResponseEntity<String> resposta(int status, String corpo) {
        return ResponseEntity.status(status)
                .contentType(MediaType.APPLICATION_JSON)
                .header("X-Cache", "BYPASS")
                .body(corpo);
    }
}
