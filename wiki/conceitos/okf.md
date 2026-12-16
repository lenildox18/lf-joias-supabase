---
type: "Conceito"
title: "Open Knowledge Format (OKF)"
description: "Especificação aberta que formaliza a LLM Wiki como pastas de Markdown com frontmatter YAML."
tags: ["okf", "llm-wiki"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: okf
    resource: "https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md"
    title: "Open Knowledge Format (OKF) v0.3: SPEC.md"
---

Um bundle OKF é uma árvore de arquivos Markdown. Cada conceito é um arquivo com frontmatter YAML cujo único campo obrigatório é `type`.[^okf]

# Regras usadas nesta wiki (v0.3)

- `index.md` e `log.md` são nomes reservados; o `index.md` da raiz declara `okf_version: "0.3"`.[^okf]
- `sources` lista as fontes de cada conceito; cada afirmação cita a fonte com nota de rodapé cujo rótulo é o `id` da fonte.[^okf]
- `generated` registra quem escreveu e quando; `verified` registra quem conferiu. O nível de confiança vem só de verificações iguais ou posteriores à última geração, e só `human:` dá o nível "revisado por humano".[^okf]
- `log.md` agrupa entradas por data, a mais recente primeiro, sem frontmatter.[^okf]
- Arquivos que não terminam em `.md` são assets, como as fontes brutas em `raw/`.[^okf]

As páginas desta wiki têm `generated` e nenhum `verified`: foram escritas por um LLM e ainda não foram conferidas por uma pessoa. Veja [LLM Wiki](llm-wiki.md).

[^okf]: Open Knowledge Format (OKF) v0.3: SPEC.md
