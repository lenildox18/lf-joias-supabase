---
titulo: ProdutoImagem
tipo: tabela
fontes: [sql/05_storage_imagens.sql]
processo: llm-wiki
---

# ProdutoImagem

Caminho, no bucket produtos, de cada foto de produto. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idimagem` | integer | sim |  |
| `idproduto` | integer | sim |  |
| `caminho` | text | sim |  |
| `criadoem` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |

## Restrições

- `produtoimagem_caminho_key`: `UNIQUE (caminho)`
- `produtoimagem_pkey`: `PRIMARY KEY (idimagem)`
- `produtoimagem_idproduto_fkey`: `FOREIGN KEY (idproduto) REFERENCES produto(idproduto) ON DELETE CASCADE`
- `ck_produtoimagem_pasta`: `CHECK ((id_da_pasta(caminho) = idproduto))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `produtoimagem_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `produtoimagem_leitura` | SELECT | authenticated | `true` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [Object storage](../conceitos/object-storage.md)

[^esquema]: `sql/05_storage_imagens.sql`
[^politicas]: `sql/05_storage_imagens.sql`
