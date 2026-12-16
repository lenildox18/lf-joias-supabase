---
titulo: Cache-aside
tipo: conceito
fontes: [api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java, api/src/main/java/br/edu/ifpb/lfjoias/cache/RedisCacheStore.java, api/src/main/java/br/edu/ifpb/lfjoias/config/SecurityConfig.java]
processo: llm-wiki
---

# Cache-aside (laboratório 3)

```
Leitura: Redis -> achou (HIT): devolve
               -> não achou (MISS): Supabase -> guarda no Redis -> devolve
Escrita: Supabase (commit) -> apaga as chaves no Redis
```

A aplicação coordena o cache e o banco; o Redis não conhece o banco.[^servico]
O cabeçalho `X-Cache` mostra `HIT`, `MISS`, `INVALIDADO` ou `BYPASS`.

## Decisões

| Decisão | Motivo |
|---|---|
| Só o catálogo ([Produto](../tabelas/produto.md), [CatalogoServico](../tabelas/catalogoservico.md)) entra no cache | É igual para todos os usuários logados, muito lido e pouco alterado[^servico] |
| Pedidos e OS nunca entram | O Redis não aplica o RLS; uma cópia compartilhada poderia ir para o cliente errado[^servico] |
| O token é conferido antes de olhar o cache | O catálogo é só para usuários logados; sem isso, o cache entregaria a um visitante o que o banco negaria[^seguranca] |
| Apagar a chave depois da escrita, em vez de atualizar | A próxima leitura traz o valor confirmado no banco[^servico] |
| Venda apaga as chaves dos produtos vendidos | O estoque mudou[^servico] |
| Atualização de produto com `versao` | Bloqueio otimista: versão antiga recebe 409[^servico] |
| Redis com tempo limite curto e pausa após falha | Um Redis fora do ar vira MISS; a API continua pelo banco[^redis] |

[^servico]: `api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java`
[^seguranca]: `api/src/main/java/br/edu/ifpb/lfjoias/config/SecurityConfig.java`
[^redis]: `api/src/main/java/br/edu/ifpb/lfjoias/cache/RedisCacheStore.java`
