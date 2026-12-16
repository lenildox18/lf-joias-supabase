---
type: "Bucket de Storage"
title: "Bucket os-fotos"
description: "Fotos do estado da peça ao entrar na banca; só o dono da OS e o administrador acessam."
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

Bucket privado, até 5 MB por arquivo, só JPEG, PNG ou WebP. Caminho `<idOS>/<arquivo>`.[^sql-storage]

# Políticas em storage.objects

| Política | Comando | Regra |
|---|---|---|
| `lfjoias_osfotos_leitura` | SELECT | administrador ou dono da OS da pasta |
| `lfjoias_osfotos_envio` | INSERT | administrador, com pasta numérica |
| `lfjoias_osfotos_alterar` | UPDATE | administrador |
| `lfjoias_osfotos_apagar` | DELETE | administrador |

A regra de leitura usa [is_owner_os](../funcoes/is_owner_os.md) com [id_da_pasta](../funcoes/id_da_pasta.md).[^sql-storage] Nos testes 42 e 45, o dono da OS acessou a foto e outro cliente não.[^res-supabase] O registro fica em [OSImagem](../tabelas/osimagem.md).

[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
