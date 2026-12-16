# Conceitos

* [ACID](acid.md) - Atomicidade, consistência, isolamento e durabilidade aplicados à venda do LF Joias.
* [Bloqueio otimista](bloqueio-otimista.md) - Evitar a atualização perdida conferindo, na hora de salvar, se a versão lida ainda é a do banco.
* [Cache-aside](cache-aside.md) - Padrão em que a aplicação lê do cache, busca no banco quando não acha e invalida a cópia ao escrever.
* [CAP](cap.md) - Num sistema distribuído com partição de rede, escolher entre consistência e disponibilidade.
* [Compensação](compensacao.md) - Desfazer à mão, na aplicação, as operações já feitas quando um passo seguinte falha.
* [Embutir ou referenciar](embutir-ou-referenciar.md) - A decisão central da modelagem em documentos: guardar o dado relacionado dentro do documento ou ligar por id.
* [GRANT e RLS](grant-e-rls.md) - GRANT decide se a role pode tentar a operação na tabela; o RLS decide quais linhas ela alcança.
* [Invalidação de cache](invalidacao-de-cache.md) - Quando e em que ordem apagar a cópia do cache para não servir dado velho.
* [LLM Wiki](llm-wiki.md) - Base de conhecimento em Markdown que um LLM escreve e mantém a partir de fontes brutas.
* [Object storage](object-storage.md) - Arquivos guardados em buckets fora do banco, com o caminho no banco e acesso controlado por políticas.
* [Open Knowledge Format (OKF)](okf.md) - Especificação aberta que formaliza a LLM Wiki como pastas de Markdown com frontmatter YAML.
* [Row Level Security](row-level-security.md) - Filtro por linha aplicado pelo PostgreSQL a cada consulta, conforme o usuário.
* [SECURITY DEFINER](security-definer.md) - Função que roda com os privilégios do dono, usada pelas políticas para consultar tabelas protegidas.
* [Testar RLS trocando de role](testar-rls-trocando-de-role.md) - Por que testar políticas como dono da tabela não prova nada, e como o teste do LF Joias simula cada usuário.
* [USING e WITH CHECK](using-e-with-check.md) - As duas expressões de uma política: quais linhas existentes o comando alcança e quais linhas podem ser gravadas.
