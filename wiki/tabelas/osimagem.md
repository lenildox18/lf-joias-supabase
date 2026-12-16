---
titulo: OSImagem
tipo: tabela
fontes: [sql/05_storage_imagens.sql]
processo: llm-wiki
---

# OSImagem

Caminho, no bucket os-fotos, de cada foto da peça recebida na banca. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idimagem` | integer | sim |  |
| `idos` | integer | sim |  |
| `caminho` | text | sim |  |
| `descricao` | character varying(100) | não |  |
| `criadoem` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |

## Restrições

- `osimagem_caminho_key`: `UNIQUE (caminho)`
- `osimagem_pkey`: `PRIMARY KEY (idimagem)`
- `osimagem_idos_fkey`: `FOREIGN KEY (idos) REFERENCES ordemservico(idos) ON DELETE CASCADE`
- `ck_osimagem_pasta`: `CHECK ((id_da_pasta(caminho) = idos))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `osimagem_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `osimagem_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_os(idos))` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [Object storage](../conceitos/object-storage.md)

[^esquema]: `sql/05_storage_imagens.sql`
[^politicas]: `sql/05_storage_imagens.sql`
