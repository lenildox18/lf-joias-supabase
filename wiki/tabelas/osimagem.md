---
type: "Tabela PostgreSQL"
title: "OSImagem"
description: "Caminho, no bucket os-fotos, de cada foto da peça recebida na banca."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
---

Caminho, no bucket os-fotos, de cada foto da peça recebida na banca.[^sql-storage]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idimagem` | integer | sim |  |
| `idos` | integer | sim |  |
| `caminho` | text | sim |  |
| `descricao` | character varying(100) | não |  |
| `criadoem` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |

# Restrições

- `osimagem_caminho_key`: `UNIQUE (caminho)`
- `osimagem_pkey`: `PRIMARY KEY (idimagem)`
- `osimagem_idos_fkey`: `FOREIGN KEY (idos) REFERENCES ordemservico(idos) ON DELETE CASCADE`
- `ck_osimagem_pasta`: `CHECK ((id_da_pasta(caminho) = idos))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `osimagem_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `osimagem_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_os(idos))` |  |

Políticas criadas em: [^sql-storage]

Relacionadas: [bucket os-fotos](../storage/os-fotos.md), [object storage](../conceitos/object-storage.md).

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
