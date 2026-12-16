---
type: "Conceito"
title: "Invalidação de cache"
description: "Quando e em que ordem apagar a cópia do cache para não servir dado velho."
tags: ["cache"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: az-cache-aside
    resource: "https://learn.microsoft.com/azure/architecture/patterns/cache-aside"
    title: "Azure Architecture Center: Cache-Aside pattern"
  - id: az-caching
    resource: "https://learn.microsoft.com/azure/architecture/best-practices/caching"
    title: "Azure Architecture Center: Caching guidance"
  - id: api-catalogo
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java"
    title: "CatalogoService: cache-aside do catálogo"
  - id: api-vendas
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/vendas/VendaController.java"
    title: "VendaController: compras e pedidos sem cache"
  - id: api-config
    resource: "/raw/api/src/main/resources/application.properties"
    title: "Configuração da API"
  - id: res-api-execucao
    resource: "/raw/resultados/execucao_api.txt"
    title: "Execução da API com Redis"
---

- A ordem importa: atualize o banco antes de remover o item do cache. Se remover antes, outra leitura pode buscar o valor antigo e recolocá-lo no cache.[^az-cache-aside]
- Mesmo assim, entre a escrita e a próxima leitura existe uma janela curta em que alguém pode ver o dado antigo; um tempo de expiração limita quanto tempo uma cópia velha sobrevive.[^az-cache-aside][^az-caching]

# No LF Joias

- A atualização de produto apaga as chaves depois que o Supabase confirma a escrita.[^api-catalogo]
- Uma venda apaga as chaves dos produtos vendidos, porque o estoque mudou.[^api-vendas]
- As chaves expiram em 600 segundos (produto) e 120 segundos (listas).[^api-config]
- Na execução real, a leitura seguinte a uma atualização foi MISS.[^res-api-execucao]

[^az-cache-aside]: Azure Architecture Center: Cache-Aside pattern
[^az-caching]: Azure Architecture Center: Caching guidance
[^api-catalogo]: CatalogoService: cache-aside do catálogo
[^api-vendas]: VendaController: compras e pedidos sem cache
[^api-config]: Configuração da API
[^res-api-execucao]: Execução da API com Redis
