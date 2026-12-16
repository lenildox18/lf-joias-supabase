---
type: "Laboratório"
title: "Laboratório 6: LLM Wiki"
description: "Esta wiki: conhecimento dos laboratórios mantido por um LLM no padrão OKF."
tags: ["llm-wiki", "okf"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: karpathy
    resource: "https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f"
    title: "Andrej Karpathy: LLM Wiki (gist)"
  - id: okf
    resource: "https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md"
    title: "Open Knowledge Format (OKF) v0.3: SPEC.md"
---

O laboratório pede uma base de conhecimento escrita e mantida por um LLM, na ideia de Andrej Karpathy, no formato Open Knowledge Format.[^karpathy][^okf]

# Conceitos

- [LLM Wiki](../conceitos/llm-wiki.md)
- [Open Knowledge Format](../conceitos/okf.md)

# Como esta wiki aplica a ideia

- **Fontes brutas** em `raw/`: cópias dos scripts, códigos, documentos e resultados de teste. O LLM lê e não altera.[^karpathy]
- **Páginas** como esta: escritas pelo LLM, ligadas entre si, cada afirmação com nota de rodapé para a fonte.[^okf]
- **Esquema** em `AGENTS.md`: regras de formato e as operações de ingestão, consulta e verificação.[^karpathy]
- `index.md` em cada pasta e `log.md` na raiz.[^okf]

A verificação usa o validador oficial do OKF e checagens próprias (páginas órfãs, notas sem fonte, tabelas sem página). As [consultas](../consultas/index.md) são respostas arquivadas de volta na wiki, como o padrão sugere.[^karpathy]

[^karpathy]: Andrej Karpathy: LLM Wiki (gist)
[^okf]: Open Knowledge Format (OKF) v0.3: SPEC.md
