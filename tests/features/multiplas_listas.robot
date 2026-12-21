*** Settings ***
Documentation    criar, renomear, excluir e alternar listas (abas da pasta ativa), com os itens
...    isolados entre elas
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/lista_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    listas


*** Test Cases ***
Cenário: Criar uma lista de compras adiciona uma aba e abre a lista nova
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário cria uma nova lista de compras chamada "Farmácia"
    Então a lista "Farmácia" deve aparecer nas abas
    Então a lista ativa deve ser "Farmácia"

Cenário: Alternar entre listas muda a lista ativa
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário cria uma nova lista de compras chamada "Farmácia"
    Quando o usuário alterna para a lista "Minha Lista"
    Então a lista ativa deve ser "Minha Lista"
    Quando o usuário alterna para a lista "Farmácia"
    Então a lista ativa deve ser "Farmácia"

Cenário: Itens de uma lista não aparecem em outra lista
    [Documentation]    cada lista tem os próprios itens, é o ponto principal da feature
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário cria uma nova lista de compras chamada "Farmácia"
    Então o produto "Arroz" não deve mais existir na lista
    Quando o usuário adiciona o produto "Dipirona" sem preencher mais nada
    Então o produto "Dipirona" deve aparecer na lista de pendentes
    Quando o usuário alterna para a lista "Minha Lista"
    Então o produto "Arroz" deve aparecer na lista de pendentes
    Então o produto "Dipirona" não deve mais existir na lista

Cenário: Renomear a lista ativa atualiza o nome da aba
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário renomeia a lista ativa para "Mercado do Mês"
    Então a lista "Mercado do Mês" deve aparecer nas abas
    Então a lista "Minha Lista" não deve mais aparecer nas abas
    Então a lista ativa deve ser "Mercado do Mês"

Cenário: Não é possível excluir a única lista da pasta
    Dado que o aplicativo está aberto com a lista vazia
    Então a opção de excluir a lista deve estar desabilitada

Cenário: Excluir uma lista secundária remove a aba
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existem as listas de compras "Farmácia" e "Feira"
    Quando o usuário tenta excluir a lista ativa
    Então o diálogo de confirmação deve mencionar a lista "Feira"
    Quando o usuário confirma a exclusão
    Então a lista "Feira" não deve mais aparecer nas abas
    Então a lista "Farmácia" deve aparecer nas abas
