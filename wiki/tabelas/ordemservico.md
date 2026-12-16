---
titulo: OrdemServico
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# OrdemServico

Conserto (Reparo) ou fabricação (Encomenda) de uma peça na banca. [^esquema]

## Colunas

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

## Restrições

- `ordemservico_pkey`: `PRIMARY KEY (idos)`
- `fk_os_cliente`: `FOREIGN KEY (idcliente) REFERENCES cliente(idcliente)`
- `fk_os_tipo`: `FOREIGN KEY (idtiposervico) REFERENCES catalogoservico(idtiposervico)`
- `ordemservico_natureza_check`: `CHECK (((natureza)::text = ANY ((ARRAY['Reparo'::character varying, 'Encomenda'::character varying])::text[])))`
- `ordemservico_status_check`: `CHECK (((status)::text = ANY ((ARRAY['Aguardando Aprovacao'::character varying, 'Na Banca'::character varying, 'Fundição'::character varying, 'Acabamento'::character varying, 'Pronto'::character varying, 'Entregue'::character varying])::text[])))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `ordemservico_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `ordemservico_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_cliente(idcliente))` |  |
| `ordemservico_solicitar` | INSERT | authenticated |  | `(is_owner_cliente(idcliente) AND ((status)::text = 'Aguardando Aprovacao'::text) AND (valororcamento IS NULL) AND (previsaoentrega IS NULL) AND (dataconclusao IS NULL))` |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [ACID e bloqueio otimista](../conceitos/acid-e-bloqueio-otimista.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
