*** Settings ***
Documentation    itens concluídos agrupados por dia, com a data do dia no cabeçalho
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/tarefa_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    concluidos


*** Test Cases ***
Cenário: Itens comprados hoje aparecem sob o cabeçalho Hoje
    Dado que o aplicativo está aberto com a lista vazia
    Dado que os produtos "Arroz" e "Feijão" foram adicionados e marcados como comprados
    Quando o usuário expande a seção de concluídos
    Então os dias dos concluídos devem ser "Hoje"
