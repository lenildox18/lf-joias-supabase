---
type: "Tabela PostgreSQL"
title: "OrdemServico"
description: "Conserto (Reparo) ou fabricação (Encomenda) de uma peça na banca."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-esquema
    resource: "/raw/sql/01_schema_e_dados.sql"
    title: "Script 01: esquema e dados de exemplo"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

Conserto (Reparo) ou fabricação (Encomenda) de uma peça na banca.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1] [^sql-transacoes]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idos` | integer | sim |  |
| `idcliente` | integer | sim |  |
| `idtiposervico` | integer | sim |  |
| `natureza` | character varying(20) | sim |  |
| `descricaopeca` | character varying(255) | sim |  |
| `observacoes` | text | não |  |
| `dataentrada` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |
| `previsaoentrega` | date | não |  |
| `dataconclusao` | timestamp without time zone | não |  |
| `valororcamento` | numeric(10,2) | não |  |
| `status` | character varying(30) | não | `'Aguardando Aprovacao'::character varying` |
| `versao` | integer | sim | `1` |

# Restrições

- `ordemservico_pkey`: `PRIMARY KEY (idos)`
- `fk_os_cliente`: `FOREIGN KEY (idcliente) REFERENCES cliente(idcliente)`
- `fk_os_tipo`: `FOREIGN KEY (idtiposervico) REFERENCES catalogoservico(idtiposervico)`
- `ordemservico_natureza_check`: `CHECK (((natureza)::text = ANY ((ARRAY['Reparo'::character varying, 'Encomenda'::character varying])::text[])))`
- `ordemservico_status_check`: `CHECK (((status)::text = ANY ((ARRAY['Aguardando Aprovacao'::character varying, 'Na Banca'::character varying, 'Fundição'::character varying, 'Acabamento'::character varying, 'Pronto'::character varying, 'Entregue'::character varying])::text[])))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `ordemservico_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `ordemservico_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_cliente(idcliente))` |  |
| `ordemservico_solicitar` | INSERT | authenticated |  | `(is_owner_cliente(idcliente) AND ((status)::text = 'Aguardando Aprovacao'::text) AND (valororcamento IS NULL) AND (previsaoentrega IS NULL) AND (dataconclusao IS NULL))` |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [USING e WITH CHECK](../conceitos/using-e-with-check.md), [atualizar_os](../funcoes/atualizar_os.md), [ordens_servico no MongoDB](../colecoes/ordens_servico.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-transacoes]: Script 04: venda transacional e versão
[^sql-rls-v2]: Script 03: políticas por comando
