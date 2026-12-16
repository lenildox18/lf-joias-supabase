# LLM Wiki dos laboratórios de Banco de Dados 2

**Aluno:** Lenildo Rodrigues Pessoa Filho
**Disciplina:** Banco de Dados 2, IFPB, Análise e Desenvolvimento de Sistemas
**Atividade:** criar uma LLM Wiki seguindo a ideia de Karpathy e o padrão OKF (Open Knowledge
Format) com o conhecimento tratado nos laboratórios da disciplina.

## O que é

Uma base de conhecimento em Markdown escrita e mantida por um LLM (Claude) a partir de fontes
brutas: os scripts, códigos e resultados de teste do projeto LF Joias, que aplica os seis
laboratórios da disciplina.

| Ideia de Karpathy | Onde está aqui |
|---|---|
| Fontes brutas, imutáveis | `raw/` |
| Wiki escrita pelo LLM | `laboratorios/`, `conceitos/`, `dominio/`, `tabelas/`, `funcoes/`, `colecoes/`, `storage/`, `api/`, `playbooks/`, `consultas/` |
| Esquema com regras e fluxos | `AGENTS.md` |
| Índice de conteúdo | `index.md` na raiz e em cada pasta |
| Registro cronológico | `log.md` |
| Ingerir, consultar, verificar | `AGENTS.md` e `tools/lint.py` |

| Regra do OKF v0.3 | Como foi aplicada |
|---|---|
| Pasta de Markdown com frontmatter YAML e `type` obrigatório | todas as páginas de conceito |
| `okf_version` no `index.md` da raiz | `okf_version: "0.3"` |
| Proveniência em `sources` e notas de rodapé com o `id` da fonte | todas as afirmações citam a fonte |
| `generated` para autoria; `verified` só por quem conferiu | `generated` pelo LLM; nenhum `verified` |
| `index.md` por pasta e `log.md` com a data mais recente primeiro | sim |

## Por onde começar

Abra `index.md` (no GitHub ou no Obsidian, que mostra os links como grafo).

## Verificar

Requer Python 3.9+ e PyYAML (`pip install pyyaml`). Na pasta da wiki:

```
python tools/lint.py
```

O lint roda o validador oficial do OKF (`tools/okf_validate.py`, copiado do repositório
`open-knowledge-format/open-knowledge-format`, licença Apache 2.0 em
`tools/LICENSE-APACHE-2.0.txt`) e as checagens da LLM Wiki.

## Código-fonte

Repositório: https://github.com/lenildox18/lf-joias-supabase (os laboratórios estão no pull
request #1). `raw/` é uma cópia desses arquivos no commit `e2da127`.
