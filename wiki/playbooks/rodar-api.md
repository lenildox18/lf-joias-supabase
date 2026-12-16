---
type: "Playbook"
title: "Rodar a API do catálogo"
description: "Como testar e subir a API Spring Boot com Redis."
tags: ["api", "testes"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: api-readme
    resource: "/raw/api/README.md"
    title: "README da API do catálogo"
  - id: res-api-testes
    resource: "/raw/resultados/testes_api.txt"
    title: "Resultado de mvn test da API"
  - id: res-api-execucao
    resource: "/raw/resultados/execucao_api.txt"
    title: "Execução da API com Redis"
---

# Gatilho

Para demonstrar o cache-aside ou depois de alterar a API.

# Passos

1. Tenha Java 21, Maven e um Redis (por exemplo `docker run -d -p 6379:6379 redis:7`).[^api-readme]
2. Testes: `cd api` e `mvn test`; o esperado é 13 testes sem falha.[^api-readme][^res-api-testes]
3. Para subir: defina `SUPABASE_PUBLISHABLE_KEY` e rode `mvn spring-boot:run`.[^api-readme]
4. Chame `GET /produtos/1` duas vezes com o token de um usuário logado e veja `X-Cache: MISS` e depois `HIT`.[^res-api-execucao]

[^api-readme]: README da API do catálogo
[^res-api-testes]: Resultado de mvn test da API
[^res-api-execucao]: Execução da API com Redis
