---
type: "Conceito"
title: "LLM Wiki"
description: "Base de conhecimento em Markdown que um LLM escreve e mantém a partir de fontes brutas."
tags: ["llm-wiki"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: karpathy
    resource: "https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f"
    title: "Andrej Karpathy: LLM Wiki (gist)"
---

Na proposta de Andrej Karpathy, o LLM não apenas busca trechos na hora da pergunta: ele compila as fontes numa wiki persistente e mantém essa wiki.[^karpathy]

# Três camadas

1. **Fontes brutas:** documentos originais, que o LLM lê e nunca altera.[^karpathy]
2. **Wiki:** páginas em Markdown escritas e atualizadas pelo LLM (resumos, conceitos, entidades, comparações).[^karpathy]
3. **Esquema:** um arquivo como `AGENTS.md` com a estrutura, as convenções e os fluxos de trabalho.[^karpathy]

# Operações

- **Ingerir:** ler uma fonte nova, escrever ou atualizar as páginas afetadas, o índice e o log.[^karpathy]
- **Consultar:** responder a partir da wiki, com citações, e arquivar respostas úteis como páginas novas.[^karpathy]
- **Verificar (lint):** procurar contradições, afirmações velhas, páginas órfãs e referências faltando.[^karpathy]

`index.md` é o catálogo de conteúdo e `log.md` o registro cronológico.[^karpathy] Esta wiki segue o formato [OKF](okf.md); veja o [laboratório 6](../laboratorios/lab-6-llm-wiki.md).

[^karpathy]: Andrej Karpathy: LLM Wiki (gist)
