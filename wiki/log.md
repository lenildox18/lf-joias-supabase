# Registro de alterações

## 2026-12-16
* **Verificação**: `tools/lint.py` rodado sobre o bundle completo (validador oficial OKF v0.3 e checagens da LLM Wiki).
* **Consulta**: arquivadas as respostas [Por que pedidos não entram no cache?](consultas/por-que-pedidos-nao-entram-no-cache.md), [O que os testes acharam na primeira versão das políticas?](consultas/o-que-os-testes-acharam-na-primeira-versao.md) e [Relacional ou documentos para o LF Joias?](consultas/relacional-ou-documentos.md).
* **Ingestão**: resultados de testes em `raw/resultados/` (Supabase 46 de 46, primeira versão 38 de 46, MongoDB 13 de 13, API 13 testes e execução com Redis); atualizadas as páginas dos [laboratórios](laboratorios/index.md).
* **Ingestão**: código da API em `raw/api/`; criadas [API do catálogo](api/api-do-catalogo.md), [cache-aside](conceitos/cache-aside.md), [invalidação de cache](conceitos/invalidacao-de-cache.md) e [CAP](conceitos/cap.md).
* **Ingestão**: scripts do MongoDB em `raw/mongo/`; criadas as [coleções](colecoes/index.md), [embutir ou referenciar](conceitos/embutir-ou-referenciar.md) e [compensação](conceitos/compensacao.md).
* **Ingestão**: scripts SQL 01 a 05 e testes em `raw/sql/` e `raw/tests/`; geradas as páginas de [tabelas](tabelas/index.md) e [funções](funcoes/index.md) a partir do catálogo do banco; criados os conceitos de RLS, ACID, bloqueio otimista e object storage e os [buckets](storage/index.md).
* **Ingestão**: `raw/docs/MINIMUNDO.md` e `raw/docs/EXPLICACAO-POLITICAS.md`; criadas [LF Joias](dominio/lf-joias.md) e [regras de negócio](dominio/regras-de-negocio.md).
* **Inicialização**: estrutura do bundle, [esquema](AGENTS.md), conceitos [LLM Wiki](conceitos/llm-wiki.md) e [OKF](conceitos/okf.md).
