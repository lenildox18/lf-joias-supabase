---
titulo: Regras da wiki
tipo: esquema
fontes: [wiki/verificar_wiki.py]
processo: llm-wiki
---

# Regras da wiki (para o LLM que a mantém)

Esta wiki é mantida por um modelo de linguagem a partir do repositório.
Ela tem três camadas:

1. **Fontes**: os arquivos em `sql/`, `docs/`, `mongo/` e `api/`. O LLM **lê e não altera** essas fontes.
2. **Páginas**: os arquivos em `wiki/`. O LLM escreve e atualiza.
3. **Estas regras**: dizem como escrever, atualizar e revisar as páginas.

## Formato de cada página

- Começa com metadados YAML entre `---`: `titulo`, `tipo` (tabela, conceito, regra, indice, registro ou esquema), `fontes` (lista de arquivos do repositório) e `processo: llm-wiki`.
- Toda afirmação sobre o projeto termina com uma nota de rodapé (`[^nome]`) que aponta o arquivo de origem.
- Links entre páginas usam caminho relativo (`../tabelas/cliente.md`).
- Toda página aparece no [índice](index.md).

## Operações

- **Ingerir**: quando um arquivo-fonte muda, atualizar as páginas que o citam e registrar a mudança no [registro](log.md).
- **Consultar**: responder perguntas lendo as páginas, não as fontes; se faltar algo, ingerir primeiro.
- **Revisar**: rodar `python wiki/verificar_wiki.py` e corrigir o que ele apontar.

## O que a verificação garante e o que não garante

O script confere a **estrutura**: metadados, fontes que existem, links que
funcionam, notas de rodapé definidas e usadas, toda página no índice e toda
tabela do SQL com uma página. Ele **não** confere se o texto está certo.
Isso continua sendo trabalho de revisão humana, comparando a página com o
código citado.[^verificador]

[^verificador]: `wiki/verificar_wiki.py`
