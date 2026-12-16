---
type: "Tabela PostgreSQL"
title: "ProdutoImagem"
description: "Caminho, no bucket produtos, de cada foto de produto."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
---

Caminho, no bucket produtos, de cada foto de produto.[^sql-storage]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idimagem` | integer | sim |  |
| `idproduto` | integer | sim |  |
| `caminho` | text | sim |  |
| `criadoem` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |

# Restrições

- `produtoimagem_caminho_key`: `UNIQUE (caminho)`
- `produtoimagem_pkey`: `PRIMARY KEY (idimagem)`
- `produtoimagem_idproduto_fkey`: `FOREIGN KEY (idproduto) REFERENCES produto(idproduto) ON DELETE CASCADE`
- `ck_produtoimagem_pasta`: `CHECK ((id_da_pasta(caminho) = idproduto))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `produtoimagem_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `produtoimagem_leitura` | SELECT | authenticated | `true` |  |

Políticas criadas em: [^sql-storage]

Relacionadas: [bucket produtos](../storage/produtos.md), [object storage](../conceitos/object-storage.md).

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
