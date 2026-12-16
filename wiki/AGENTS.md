# Esquema da wiki (instruções para o LLM que a mantém)

Esta é a camada de **esquema** de uma LLM Wiki no padrão de Andrej Karpathy, gravada como
um bundle **Open Knowledge Format (OKF) v0.3**. Leia este arquivo antes de qualquer operação.

## Camadas

| Camada | Onde | Quem escreve |
|---|---|---|
| Fontes brutas | `raw/` | ninguém altera; o LLM só lê |
| Wiki | todas as pastas de conceitos (`laboratorios/`, `conceitos/`, `tabelas/`...) | o LLM |
| Esquema | este arquivo | o aluno e o LLM, juntos |

`raw/` é uma cópia dos arquivos do repositório `lenildox18/lf-joias-supabase` e dos
resultados de testes. Ao ingerir uma versão nova de uma fonte, substitua o arquivo em `raw/`
inteiro, nunca edite trechos dele.

## Formato de cada página (OKF v0.3)

1. Arquivo `.md` que começa com `---` e frontmatter YAML.
2. Campos: `type` (obrigatório), `title`, `description` (uma frase), `tags` (lista YAML),
   `generated: { by: "<ferramenta>/<modelo>", at: "<data-hora UTC>" }` e `sources`.
3. Cada entrada de `sources` tem `id`, `resource` (caminho com `/` a partir da raiz do bundle,
   por exemplo `/raw/sql/03_rls_por_comando.sql`, ou URL) e `title`.
4. Toda afirmação sobre o projeto ou sobre um conceito termina com uma nota de rodapé cujo
   rótulo é o `id` de uma fonte: `texto.[^sql-rls-v2]`. Nunca use rótulos numéricos.
5. Links entre páginas são relativos ao arquivo: `../conceitos/acid.md`.
6. **Não** escreva `verified`. Só uma pessoa pode registrar
   `verified: { by: "human:<id>", at: "<data-hora>" }` depois de conferir a página.
7. `index.md` e `log.md` são reservados: o índice de cada pasta não tem frontmatter (só o da
   raiz, com `okf_version: "0.3"`), e o log agrupa por data, a mais recente primeiro.

### Tipos usados

`Laboratório`, `Conceito`, `Domínio`, `Regra de Negócio`, `Tabela PostgreSQL`,
`Função PostgreSQL`, `Coleção MongoDB`, `Bucket de Storage`, `API`, `Playbook`, `Consulta`.

## Operações

### Ingerir uma fonte

1. Copie a fonte nova ou atualizada para `raw/`.
2. Leia a fonte e liste as páginas afetadas (uma fonte costuma tocar várias).
3. Atualize ou crie essas páginas; ajuste `sources`, notas de rodapé e `generated.at`.
4. Atualize o `index.md` das pastas alteradas.
5. Acrescente uma entrada `**Ingestão**` no `log.md`.

As páginas de `tabelas/` e `funcoes/` são geradas a partir do catálogo do banco depois de
aplicar os scripts de `raw/sql/`, com `tools/gerador/build.py`; regenere-as em vez de editar à mão.
O gerador também guarda o texto das demais páginas (`tools/gerador/paginas_*.py`) e o registro
de fontes (`tools/gerador/fontes.py`).

### Consultar

1. Leia `index.md` para achar as páginas relevantes; responda a partir delas, citando-as.
2. Se a resposta for útil para outras pessoas, arquive-a em `consultas/` com `type: Consulta`
   e registre `**Consulta**` no `log.md`.

### Verificar (lint)

1. Rode `python tools/lint.py` na raiz do bundle. Ele roda o validador oficial do OKF e
   checagens da LLM Wiki: páginas órfãs, notas sem fonte, fontes sem nota, links quebrados,
   tabelas dos scripts sem página e páginas fora do índice.
2. Corrija o que ele apontar e registre `**Verificação**` no `log.md`.
3. O lint confere a estrutura. Se o texto corresponde à fonte continua sendo revisão humana.

## Avisos esperados do validador OKF

`W120` para `AGENTS.md`, `README.md` e os `.md` dentro de `raw/`: são documentação e fontes
brutas, não conceitos. A especificação permite esses arquivos (seção 3.2).
