# Funções PostgreSQL

* [atualizar_os](atualizar_os.md) - Atualiza uma OS só se a versão lida ainda for a do banco; senão, erro de conflito.
* [cancelar_pedido](cancelar_pedido.md) - Só para o administrador: devolve o estoque e marca o pedido como Cancelado.
* [id_da_pasta](id_da_pasta.md) - Lê o número da pasta de um caminho de arquivo; devolve NULL se não for número.
* [incrementar_versao](incrementar_versao.md) - Gatilho que soma 1 na coluna versao a cada UPDATE.
* [is_admin](is_admin.md) - O usuário logado está na tabela Administrador?
* [is_owner_cliente](is_owner_cliente.md) - O cliente informado pertence ao usuário logado?
* [is_owner_os](is_owner_os.md) - A ordem de serviço informada pertence ao usuário logado?
* [is_owner_pedido](is_owner_pedido.md) - O pedido informado pertence, via cliente, ao usuário logado?
* [registrar_venda](registrar_venda.md) - Cria pedido e itens e baixa o estoque numa transação, com o preço do banco.
