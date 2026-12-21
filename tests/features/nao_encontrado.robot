*** Settings ***
Documentation    item "não encontrado" (versões 1.6.0 e 1.6.1): a lupa com X marca o item, ele vai
...    para uma seção no fim da lista, continua pendente, o contador do topo leva até ela e
...    tirar a marca devolve o item ao corredor
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/nao_encontrado_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    nao-encontrado


*** Test Cases ***
Cenário: Marcar como não encontrado leva o item para a seção no fim da lista
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como não encontrado
    Então o produto "Arroz" deve estar na seção de não encontrados
    Então o produto "Arroz" deve mostrar o selo "Não encontrado · hoje"
    Então o cabeçalho da seção deve mostrar "Não encontrados (1)"

Cenário: O item não encontrado continua pendente
    [Documentation]    não encontrado não é comprado: o item continua entre os pendentes e não
    ...    vai para os concluídos
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como não encontrado
    Então o produto "Arroz" deve aparecer na lista de pendentes

Cenário: O contador do topo mostra quantos itens não foram encontrados
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Dado que o produto "Feijão" já foi adicionado à lista
    Então o contador de não encontrados não deve aparecer
    Quando o usuário marca o produto "Arroz" como não encontrado
    Então o contador do topo deve mostrar "1 item não encontrado"
    Quando o usuário marca o produto "Feijão" como não encontrado
    Então o contador do topo deve mostrar "2 itens não encontrados"

Cenário: Tocar no contador leva até a seção e põe o foco nela
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como não encontrado
    Quando o usuário toca no contador de não encontrados
    Então o foco deve estar na seção de não encontrados

Cenário: Tirar a marca devolve o item ao corredor de origem
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Arroz" com quantidade "1" unidade "un" na categoria "mercearia"
    Quando o usuário marca o produto "Arroz" como não encontrado
    Então o produto "Arroz" deve estar na seção de não encontrados
    Quando o usuário tira a marca de não encontrado do produto "Arroz"
    Então o produto "Arroz" não deve estar na seção de não encontrados
    Então o produto "Arroz" deve estar no corredor "Mercearia"
    Então o contador de não encontrados não deve aparecer

Cenário: Dá para concluir um item de dentro da seção de não encontrados
    [Documentation]    achou depois de tudo: marcar como comprado tira o item da seção e leva
    ...    para os concluídos
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como não encontrado
    Quando o usuário conclui o produto "Arroz" de dentro da seção de não encontrados
    Então o produto "Arroz" deve estar nos concluídos
    Então o contador de não encontrados não deve aparecer
