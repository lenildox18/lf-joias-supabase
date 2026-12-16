# LF Joias — Sistema de Gestão Integrada (Varejo e Oficina)

Projeto acadêmico das disciplinas de Banco de Dados 1 e Banco de Dados 2 (IFPB — ADS).
Autor: Lenildo Rodrigues Pessoa Filho.

- **Banco de Dados 1**: modelagem do domínio (cadastro único de clientes, catálogo de
  produtos/estoque, pedidos de venda, ordens de serviço da banca).
- **Banco de Dados 2**: o mesmo domínio levado ao Supabase e trabalhado em seis
  laboratórios.

| Lab. | Tema | Onde está |
|---|---|---|
| 1 | Row Level Security no Supabase | `sql/02_rls_e_policies.sql`, `sql/03_rls_por_comando.sql` |
| 2 | Modelo de documentos (MongoDB) | `mongo/` |
| 3 | Cache-aside com Redis | `api/` (Spring Boot) |
| 4 | Object storage (Supabase Storage) | `sql/05_storage_imagens.sql` |
| 5 | ACID, bloqueio otimista e CAP | `sql/04_transacoes_e_versao.sql` |
| 6 | LLM Wiki (padrão Karpathy, formato OKF v0.3) | `wiki/` |

Os testes automáticos dos laboratórios 1, 4 e 5 estão em `tests/testes_rls.sql`.

## Estrutura do repositório

```
lf-joias-supabase/
├── README.md
├── sql/
│   ├── 01_schema_e_dados.sql       -- tabelas + dados de exemplo
│   ├── 02_rls_e_policies.sql       -- lab 1: RLS (primeira versão, FOR ALL)
│   ├── 03_rls_por_comando.sql      -- lab 1: políticas por comando (versão atual)
│   ├── 04_transacoes_e_versao.sql  -- lab 5: venda transacional e versão
│   └── 05_storage_imagens.sql      -- lab 4: buckets, políticas e tabelas de imagem
├── tests/
│   ├── testes_rls.sql              -- testes automáticos (RLS, venda, versão, Storage)
│   └── local/supabase_stub.sql     -- só para rodar os scripts fora do Supabase
├── mongo/                          -- lab 2: coleções, dados, operações e testes (mongosh)
├── api/                            -- lab 3: API Spring Boot com cache Redis
├── wiki/                           -- lab 6: LLM Wiki no formato OKF v0.3 (fontes em wiki/raw/)
└── docs/
    ├── MINIMUNDO.md                -- descrição do domínio de negócio
    └── EXPLICACAO-POLITICAS.md     -- explicação detalhada do RLS
```

## Como rodar (Supabase)

1. Criar um projeto no [Supabase](https://supabase.com) e abrir o **SQL Editor**.
2. Rodar, nesta ordem: `sql/01_schema_e_dados.sql`, `sql/02_rls_e_policies.sql`,
   `sql/03_rls_por_comando.sql`, `sql/04_transacoes_e_versao.sql`,
   `sql/05_storage_imagens.sql`.
3. Rodar `tests/testes_rls.sql`. O resultado é uma tabela com cada teste e o total
   (`46 de 46 OK`). Os testes criam usuários e dados temporários e desfazem tudo no fim.
4. Para usar com logins reais: criar os usuários em **Authentication > Users**, ligar
   cada cliente ao seu login e cadastrar o administrador:

   ```sql
   UPDATE Cliente SET user_id = '<uuid do usuário>' WHERE idCliente = 1;
   INSERT INTO Administrador (idUsuario) VALUES ('<uuid do administrador>');
   ```

Os laboratórios 2 e 3 têm instruções próprias em `mongo/README.md` e `api/README.md`.
A wiki é verificada com `python wiki/tools/lint.py` (validador oficial do OKF e checagens da LLM Wiki).

## Regra de negócio de segurança

> Cada cliente só vê os próprios pedidos e ordens de serviço e nunca acessa os dados de
> outro cliente. O cliente compra pela função `registrar_venda` e pode abrir uma
> solicitação de serviço, mas quem altera status, valores e prazos é o administrador,
> que tem acesso total. O catálogo pode ser consultado por qualquer usuário logado.

Detalhes em `docs/EXPLICACAO-POLITICAS.md` e na wiki (`wiki/index.md`).
