---
titulo: Object storage
tipo: conceito
fontes: [sql/05_storage_imagens.sql]
processo: llm-wiki
---

# Object storage (laboratório 4)

Arquivos binários dentro do banco deixam o banco e os backups pesados. As
fotos ficam em buckets do Supabase Storage; o banco guarda só o caminho do
arquivo em [ProdutoImagem](../tabelas/produtoimagem.md) e
[OSImagem](../tabelas/osimagem.md).[^lab4]

| Bucket | Conteúdo | Caminho | Quem baixa | Quem envia |
|---|---|---|---|---|
| `produtos` | fotos da vitrine | `<idProduto>/<arquivo>` | qualquer usuário logado | admin |
| `os-fotos` | estado da peça ao chegar na banca | `<idOS>/<arquivo>` | dono da OS e admin | admin |

Os dois buckets são privados, aceitam só imagens JPEG, PNG ou WebP e até
5 MB por arquivo.[^lab4] Um `CHECK` garante que o caminho gravado está na
pasta do próprio produto ou OS.[^lab4]

Duas camadas de proteção: o RLS das tabelas de imagem protege os registros;
as políticas em `storage.objects` protegem os arquivos.[^lab4] Para exibir
uma foto, a aplicação pede uma URL assinada de curta duração; a URL não é
guardada no banco porque expira.

[^lab4]: `sql/05_storage_imagens.sql`
