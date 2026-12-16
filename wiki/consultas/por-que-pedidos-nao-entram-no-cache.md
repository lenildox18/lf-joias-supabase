---
type: "Consulta"
title: "Por que pedidos não entram no cache?"
description: "Resposta arquivada: o Redis não aplica o RLS, então uma cópia compartilhada poderia ir para o cliente errado."
tags: ["cache", "rls"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: az-cache-aside
    resource: "https://learn.microsoft.com/azure/architecture/patterns/cache-aside"
    title: "Azure Architecture Center: Cache-Aside pattern"
  - id: api-catalogo
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java"
    title: "CatalogoService: cache-aside do catálogo"
  - id: api-vendas
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/vendas/VendaController.java"
    title: "VendaController: compras e pedidos sem cache"
---

**Pergunta:** se o cache deixa a leitura mais rápida, por que a API não guarda os pedidos no Redis?

**Resposta:** porque o filtro por cliente está no banco. O RLS decide, linha a linha, o que cada usuário vê.[^sql-rls-v2] Uma cópia no Redis é igual para quem a buscar, e o Redis não conhece as políticas. A orientação geral do padrão é não usar cache compartilhado para dados sensíveis.[^az-cache-aside] Por isso a API só guarda o catálogo, que é igual para todos os usuários logados, e lê pedidos sempre do Supabase com o token do usuário.[^api-catalogo][^api-vendas]

Páginas relacionadas: [cache-aside](../conceitos/cache-aside.md) e [Row Level Security](../conceitos/row-level-security.md).

[^sql-rls-v2]: Script 03: políticas por comando
[^az-cache-aside]: Azure Architecture Center: Cache-Aside pattern
[^api-catalogo]: CatalogoService: cache-aside do catálogo
[^api-vendas]: VendaController: compras e pedidos sem cache
