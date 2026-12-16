---
type: "API"
title: "API do catálogo"
description: "API Spring Boot que serve o catálogo com cache-aside em Redis e repassa compras ao Supabase."
tags: ["api", "cache", "redis"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: api-supabase
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/supabase/SupabaseClient.java"
    title: "SupabaseClient: chamadas com o token do usuário"
  - id: api-seguranca
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/config/SecurityConfig.java"
    title: "SecurityConfig: token antes do cache"
  - id: api-controller
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoController.java"
    title: "CatalogoController: rotas e cabeçalho X-Cache"
  - id: api-vendas
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/vendas/VendaController.java"
    title: "VendaController: compras e pedidos sem cache"
  - id: api-config
    resource: "/raw/api/src/main/resources/application.properties"
    title: "Configuração da API"
  - id: res-api-testes
    resource: "/raw/resultados/testes_api.txt"
    title: "Resultado de mvn test da API"
  - id: res-api-execucao
    resource: "/raw/resultados/execucao_api.txt"
    title: "Execução da API com Redis"
---

A API não guarda senha do banco: chama a API REST do Supabase com o token do usuário, então o RLS vale em toda consulta.[^api-supabase] Toda rota, menos `/status`, exige o token, conferido antes de olhar o cache.[^api-seguranca]

# Rotas

| Rota | O que faz | Cache |
|---|---|---|
| `GET /produtos` | lista o catálogo | sim |
| `GET /produtos/{id}` | um produto | sim |
| `PUT /produtos/{id}` | administrador altera; corpo com `versao` | apaga as chaves |
| `GET /servicos` | catálogo da banca | sim |
| `POST /vendas` | compra por [registrar_venda](../funcoes/registrar_venda.md) | apaga as chaves dos produtos vendidos |
| `GET /meus-pedidos` | pedidos do usuário logado | nunca |
| `GET /status` | saúde da API, sem login | não |

Rotas e cabeçalho `X-Cache`: controladores da API.[^api-controller][^api-vendas] Tempos de vida: 600 s para produto e 120 s para listas; tempo limite do Redis de 300 ms.[^api-config]

# Comportamento verificado

- 13 testes unitários sem falha.[^res-api-testes]
- Execução com Redis real: 401 sem token, MISS, HIT, INVALIDADO após o PUT, MISS na leitura seguinte, e 200 com o Redis desligado.[^res-api-execucao]
- Limitação: nessa execução a API REST do Supabase foi imitada por um servidor local.[^res-api-execucao]

Conceitos: [cache-aside](../conceitos/cache-aside.md) e [invalidação de cache](../conceitos/invalidacao-de-cache.md).

[^api-supabase]: SupabaseClient: chamadas com o token do usuário
[^api-seguranca]: SecurityConfig: token antes do cache
[^api-controller]: CatalogoController: rotas e cabeçalho X-Cache
[^api-vendas]: VendaController: compras e pedidos sem cache
[^api-config]: Configuração da API
[^res-api-testes]: Resultado de mvn test da API
[^res-api-execucao]: Execução da API com Redis
