*** Settings ***
Documentation    mensagens de lista vazia e de tudo comprado, e o autocompletar pelo histórico
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    estado-vazio    autocomplete


*** Test Cases ***
Cenário: Lista recém-criada mostra a mensagem de "Nenhum item na sacola"
    Dado que o aplicativo está aberto com a lista vazia
    Então a mensagem "Nenhum item na sacola" deve aparecer
    Então a mensagem de primeiro item deve orientar o usuário

Cenário: Marcar todos os itens como comprados mostra a mensagem de pendentes vazios
    [Documentation]    lista com itens mas todos concluídos: a mensagem tem que ser outra, não a
    ...    de nenhum item
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como comprado
    Então a mensagem de "tudo comprado" deve orientar o usuário

Cenário: Digitar o nome de um produto já usado antes sugere ele no autocompletar
    [Documentation]    o histórico é alimentado a cada item adicionado, então Arroz Integral
    ...    precisa ter sido usado antes de aparecer como sugestão
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz Integral" já foi adicionado à lista
    Quando o usuário digita "arr" no campo de produto sem enviar
    Então uma sugestão contendo "Arroz Integral" deve aparecer

Cenário: Escolher uma sugestão preenche o nome do produto automaticamente
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz Integral" já foi adicionado à lista
    Quando o usuário digita "arr" no campo de produto sem enviar
    Quando o usuário escolhe a primeira sugestão
    Então o campo de nome do produto deve conter "Arroz Integral"

Cenário: Digitar um texto sem nenhum histórico correspondente não mostra sugestões
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário digita "xyzxyz" no campo de produto sem enviar
    Então a lista de sugestões não deve aparecer
