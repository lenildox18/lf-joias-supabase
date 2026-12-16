---
type: "Conceito"
title: "Cache-aside"
description: "Padrão em que a aplicação lê do cache, busca no banco quando não acha e invalida a cópia ao escrever."
tags: ["cache", "redis"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: az-cache-aside
    resource: "https://learn.microsoft.com/azure/architecture/patterns/cache-aside"
    title: "Azure Architecture Center: Cache-Aside pattern"
  - id: api-catalogo
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java"
    title: "CatalogoService: cache-aside do catálogo"
  - id: api-controller
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoController.java"
    title: "CatalogoController: rotas e cabeçalho X-Cache"
---

No cache-aside a aplicação carrega o dado no cache sob demanda: tenta o cache; num MISS, lê do banco, guarda no cache e devolve. Ao alterar, grava no banco e depois remove a cópia do cache.[^az-cache-aside]

O padrão pode não servir para dados sensíveis num cache compartilhado por vários usuários; esses dados devem vir sempre da fonte.[^az-cache-aside]

# No LF Joias

- A [API do catálogo](../api/api-do-catalogo.md) aplica o padrão a produtos e serviços.[^api-catalogo]
- Pedidos e ordens de serviço nunca passam pelo cache, porque o Redis não aplica o RLS.[^api-catalogo]
- O cabeçalho `X-Cache` mostra `HIT`, `MISS`, `INVALIDADO` ou `BYPASS`.[^api-controller]

Veja [invalidação de cache](invalidacao-de-cache.md) e o [laboratório 3](../laboratorios/lab-3-cache-aside.md).

[^az-cache-aside]: Azure Architecture Center: Cache-Aside pattern
[^api-catalogo]: CatalogoService: cache-aside do catálogo
[^api-controller]: CatalogoController: rotas e cabeçalho X-Cache
