# Laboratório 3 — API do catálogo com cache-aside (Spring Boot + Redis)

A API fica entre o cliente e o Supabase e guarda o catálogo no Redis.
Explicação das decisões: `../wiki/conceitos/cache-aside.md`.

```
Leitura: Redis -> achou (HIT): devolve
               -> não achou (MISS): Supabase -> guarda no Redis -> devolve
Escrita: Supabase (commit) -> apaga as chaves no Redis
```

| Rota | O que faz | Cache |
|---|---|---|
| `GET /produtos` | lista o catálogo | sim (2 min) |
| `GET /produtos/{id}` | um produto | sim (10 min) |
| `PUT /produtos/{id}` | admin altera; corpo com `versao` (bloqueio otimista, 409 se mudou) | apaga as chaves |
| `GET /servicos` | catálogo da banca | sim (2 min) |
| `POST /vendas` | compra pela função `registrar_venda` | apaga as chaves dos produtos vendidos |
| `GET /meus-pedidos` | pedidos do usuário logado | nunca (dados pessoais) |
| `GET /status` | saúde da API (sem login) | — |

O cabeçalho `X-Cache` mostra `HIT`, `MISS`, `INVALIDADO` ou `BYPASS`.

## Segurança

- A API não tem senha do banco. Ela chama a API REST do Supabase repassando o token do
  usuário, então o RLS continua valendo em toda consulta.
- Toda rota, menos `/status`, exige o token. Ele é conferido **antes** de olhar o
  cache; senão um visitante leria pelo Redis o catálogo que o banco não mostra a ele.
- Pedidos e OS nunca vão para o Redis: o cache não aplica o RLS.

## Como rodar

Precisa de Java 21, Maven e um Redis (`docker run -d -p 6379:6379 redis:7`).

```bash
cd api
# Windows PowerShell: $env:SUPABASE_PUBLISHABLE_KEY="..."
export SUPABASE_PUBLISHABLE_KEY="<chave publishable/anon do projeto>"
mvn spring-boot:run
```

Variáveis opcionais: `SUPABASE_URL`, `SUPABASE_JWT_SECRET` (projetos com o segredo JWT
antigo), `REDIS_HOST`, `REDIS_PORT`.

Para chamar as rotas é preciso o token de um usuário logado no Supabase
(`Authorization: Bearer <token>`). Testes: `mvn test`.
