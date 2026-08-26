# LF Joias — Sistema de Gestão Integrada (Varejo e Oficina)

Projeto acadêmico das disciplinas de Banco de Dados 1 e Banco de Dados 2 (IFPB — ADS).

- **Banco de Dados 1**: modelagem do domínio (cadastro único de clientes, catálogo de
  produtos/estoque, pedidos de venda, ordens de serviço da banca).
- **Banco de Dados 2**: migração do schema para PostgreSQL/Supabase, com Row Level
  Security garantindo que cada cliente só acesse os próprios pedidos e ordens de
  serviço, enquanto o administrador da loja tem acesso irrestrito.

## Estrutura do repositório

```
lf-joias-supabase/
├── README.md
├── sql/
│   ├── 01_schema_e_dados.sql      -- criação das tabelas + dados de exemplo
│   └── 02_rls_e_policies.sql      -- ativação do RLS + políticas de acesso
└── docs/
    ├── MINIMUNDO.md                -- descrição textual do domínio de negócio
    └── EXPLICACAO-POLITICAS.md     -- explicação detalhada do RLS implementado
```

## Como rodar

1. Criar um projeto no [Supabase](https://supabase.com).
2. Abrir o **SQL Editor** do projeto.
3. Rodar `sql/01_schema_e_dados.sql` (cria as tabelas e insere os dados de exemplo).
4. Rodar `sql/02_rls_e_policies.sql` (ativa RLS e cria as políticas de acesso).
5. Ativar o primeiro administrador manualmente (instruções no fim do próprio script
   `02_rls_e_policies.sql`).

## Regra de negócio de segurança

> Cada cliente só pode ver, criar e editar os próprios pedidos de venda e as próprias
> ordens de serviço. Um cliente nunca tem acesso aos dados de outro cliente. O
> administrador da loja tem acesso total a todos os registros.

Detalhes de como isso foi implementado em `docs/EXPLICACAO-POLITICAS.md`.
