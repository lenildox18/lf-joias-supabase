---
type: "Laboratório"
title: "Laboratório 3: cache-aside com Redis"
description: "API Spring Boot que guarda o catálogo no Redis e nunca guarda dados pessoais."
tags: ["cache", "redis", "api"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: api-catalogo
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java"
    title: "CatalogoService: cache-aside do catálogo"
  - id: api-seguranca
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/config/SecurityConfig.java"
    title: "SecurityConfig: token antes do cache"
  - id: api-supabase
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/supabase/SupabaseClient.java"
    title: "SupabaseClient: chamadas com o token do usuário"
  - id: api-redis
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/cache/RedisCacheStore.java"
    title: "RedisCacheStore: cache que nunca derruba a API"
  - id: res-api-testes
    resource: "/raw/resultados/testes_api.txt"
    title: "Resultado de mvn test da API"
  - id: res-api-execucao
    resource: "/raw/resultados/execucao_api.txt"
    title: "Execução da API com Redis"
---

O laboratório coloca um cache entre os clientes e o banco. A [API do catálogo](../api/api-do-catalogo.md) consulta o Redis antes do Supabase e apaga as cópias quando o dado muda.[^api-catalogo]

# Conceitos

- [Cache-aside](../conceitos/cache-aside.md)
- [Invalidação de cache](../conceitos/invalidacao-de-cache.md)
- [CAP](../conceitos/cap.md): por que o catálogo tolera atraso e a venda não.

# Decisões no LF Joias

- Só o catálogo (produtos e serviços) entra no cache; pedidos e ordens de serviço nunca, porque o Redis não aplica o RLS.[^api-catalogo]
- O token do usuário é conferido antes de olhar o cache.[^api-seguranca]
- A API chama o Supabase com o token do usuário, então o RLS continua valendo.[^api-supabase]
- Se o Redis falhar, a leitura vira MISS e a API segue pelo banco.[^api-redis]

# Resultado

`mvn test`: 13 testes, nenhuma falha.[^res-api-testes] Numa execução com Redis real e uma imitação do Supabase, a sequência foi 401 sem token, MISS, HIT, INVALIDADO, MISS, e a API continuou respondendo com o Redis desligado.[^res-api-execucao]

Como repetir: [rodar a API](../playbooks/rodar-api.md). Pergunta frequente: [por que pedidos não entram no cache](../consultas/por-que-pedidos-nao-entram-no-cache.md).

[^api-catalogo]: CatalogoService: cache-aside do catálogo
[^api-seguranca]: SecurityConfig: token antes do cache
[^api-supabase]: SupabaseClient: chamadas com o token do usuário
[^api-redis]: RedisCacheStore: cache que nunca derruba a API
[^res-api-testes]: Resultado de mvn test da API
[^res-api-execucao]: Execução da API com Redis
