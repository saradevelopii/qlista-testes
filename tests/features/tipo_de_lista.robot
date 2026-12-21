*** Settings ***
Documentation    escolha do tipo ao criar uma lista (compras ou tarefas, versão 1.7.0) e garantia
...    de que a lista de compras continua com tudo que tinha
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/lista_steps.resource
Resource    ../keywords/tarefa_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    tipo-de-lista


*** Test Cases ***
Cenário: O diálogo de nova lista começa em Compras com o nome sugerido
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o diálogo de nova lista
    Então o tipo Compras deve vir selecionado
    Então o nome sugerido da lista deve ser "Compras"
    Então o aviso de que a lista fica só neste aparelho não deve estar visível

Cenário: Escolher Tarefas sugere o nome Tarefas e avisa que fica só neste aparelho
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o diálogo de nova lista
    Quando o usuário escolhe o tipo Tarefas
    Então o nome sugerido da lista deve ser "Tarefas"
    Então o aviso de que a lista fica só neste aparelho deve estar visível
    Quando o usuário escolhe o tipo Compras
    Então o nome sugerido da lista deve ser "Compras"
    Então o aviso de que a lista fica só neste aparelho não deve estar visível

Cenário: Cancelar a criação não cria nenhuma lista
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o diálogo de nova lista
    Quando o usuário escolhe o tipo Tarefas
    Quando o usuário cancela a criação da lista
    Então a lista ativa deve ser "Minha Lista"
    Então a lista "Tarefas" não deve mais aparecer nas abas

Cenário: Só a aba de tarefas ganha a marca de tarefas
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário cria uma nova lista de tarefas chamada "Casa"
    Então a aba da lista "Casa" deve ter a marca de tarefas
    Então a aba da lista "Minha Lista" não deve ter a marca de tarefas

Cenário: O nome da lista é livre e o tipo não depende do nome
    [Documentation]    uma lista de tarefas pode se chamar Compras, e uma de compras, Tarefas;
    ...    o tipo vem só da escolha na criação
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário cria uma nova lista de tarefas chamada "Compras do mês"
    Então a aba da lista "Compras do mês" deve ter a marca de tarefas
    Então o formulário de tarefa deve estar visível

Cenário: A lista de compras mantém painel, corredores e formulário ao voltar das tarefas
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário cria uma nova lista de tarefas chamada "Casa"
    Então o painel de orçamento não deve estar visível
    Quando o usuário alterna para a lista "Minha Lista"
    Então o painel de orçamento deve estar visível
    Então o botão de corredores deve estar visível
    Então o botão de compartilhar deve estar visível
    Então o formulário de adicionar produto deve estar visível
    Então a mensagem "Nenhum item na sacola" deve aparecer

Cenário: Itens de compras e tarefas ficam separados entre as listas
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário cria uma nova lista de tarefas chamada "Casa"
    Então a tarefa "Arroz" não deve mais existir na lista
    Quando o usuário adiciona a tarefa "Ligar para o banco" sem prazo
    Quando o usuário alterna para a lista "Minha Lista"
    Então o produto "Arroz" deve aparecer na lista de pendentes
    Então o produto "Ligar para o banco" não deve mais existir na lista
