---
type: "Conceito"
title: "Object storage"
description: "Arquivos guardados em buckets fora do banco, com o caminho no banco e acesso controlado por políticas."
tags: ["storage", "supabase"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: supa-storage
    resource: "https://supabase.com/docs/guides/storage/security/access-control"
    title: "Supabase: Storage Access Control"
  - id: supa-download
    resource: "https://supabase.com/docs/guides/storage/serving/downloads"
    title: "Supabase: Serving assets from Storage"
  - id: sql-storage
    resource: "/raw/sql/05_storage_imagens.sql"
    title: "Script 05: buckets, políticas e tabelas de imagem"
---

O Supabase Storage controla o acesso aos arquivos com políticas de RLS na tabela `storage.objects`; sem política, nenhum envio ou leitura é permitido em buckets privados.[^supa-storage] Para entregar um arquivo de bucket privado, a aplicação gera uma URL assinada, que vale por tempo limitado.[^supa-download]

# No LF Joias

| Bucket | Caminho | Quem baixa | Quem envia |
|---|---|---|---|
| [produtos](../storage/produtos.md) | `<idProduto>/<arquivo>` | qualquer usuário logado | administrador |
| [os-fotos](../storage/os-fotos.md) | `<idOS>/<arquivo>` | dono da OS e administrador | administrador |

Os dois buckets são privados, aceitam só JPEG, PNG ou WebP e até 5 MB.[^sql-storage] O banco guarda o caminho em [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md); a URL não é guardada porque expira.[^sql-storage] Veja o [laboratório 4](../laboratorios/lab-4-object-storage.md).

[^supa-storage]: Supabase: Storage Access Control
[^supa-download]: Supabase: Serving assets from Storage
[^sql-storage]: Script 05: buckets, políticas e tabelas de imagem
