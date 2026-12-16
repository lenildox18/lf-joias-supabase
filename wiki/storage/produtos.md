---
type: "Bucket de Storage"
title: "Bucket produtos"
description: "Fotos da vitrine; qualquer usuário logado baixa e só o administrador envia."
tags: ["storage"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

Bucket privado, até 5 MB por arquivo, só JPEG, PNG ou WebP. Caminho `<idProduto>/<arquivo>`.[^sql-storage]

# Políticas em storage.objects

| Política | Comando | Regra |
|---|---|---|
| `lfjoias_produtos_leitura` | SELECT | qualquer usuário logado |
| `lfjoias_produtos_envio` | INSERT | administrador, com pasta numérica |
| `lfjoias_produtos_alterar` | UPDATE | administrador |
| `lfjoias_produtos_apagar` | DELETE | administrador |

Fonte das políticas: script 05.[^sql-storage] O registro de cada foto fica em [ProdutoImagem](../tabelas/produtoimagem.md). O teste 44 confirma que um cliente não envia foto de produto.[^res-supabase]

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
