---
type: "Laboratório"
title: "Laboratório 4: object storage no Supabase"
description: "Fotos de produtos e de peças da banca em buckets privados, com o caminho guardado no banco."
tags: ["storage", "supabase"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

O laboratório tira os arquivos binários do banco: as fotos vão para buckets do Supabase Storage e o PostgreSQL guarda só o caminho.[^sql-storage]

# Conceitos

- [Object storage](../conceitos/object-storage.md)

# O que foi feito no LF Joias

- Buckets privados [produtos](../storage/produtos.md) e [os-fotos](../storage/os-fotos.md).[^sql-storage]
- Tabelas [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md), com RLS e um `CHECK` que exige o arquivo na pasta do próprio produto ou OS.[^sql-storage]
- Função [id_da_pasta](../funcoes/id_da_pasta.md), usada nas políticas de `storage.objects`.[^sql-storage]

# Resultado

Os testes 40 a 46 cobrem o Storage e passaram no projeto Supabase.[^res-supabase]

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
