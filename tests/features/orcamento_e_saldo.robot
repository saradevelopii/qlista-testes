*** Settings ***
Documentation    painel de total, orçamento e saldo. o cenário de limpar o orçamento cobre um
...    bug que já aconteceu (o saldo antigo ficava preso na tela)
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/orcamento_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    orcamento    saldo


*** Test Cases ***
Cenário: Sem orçamento definido, o campo mostra o placeholder "Sem limite"
    Dado que o aplicativo está aberto com a lista vazia
    Então o campo de orçamento deve mostrar o placeholder "Sem limite"
    Então a linha de saldo não deve estar visível

Cenário: Definir um orçamento calcula o saldo em tempo real
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Café" com preço "1000" na categoria "mercearia"
    Quando o usuário define o orçamento como "20000"
    Então o saldo exibido deve ser "R$ 190,00"

Cenário: Limpar o orçamento reseta o saldo corretamente
    [Documentation]    bug corrigido: o saldo antigo continuava na tela depois de esvaziar o
    ...    orçamento, por uma regra de css que impedia de esconder o elemento. este
    ...    cenário garante que não volta
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Café" com preço "1000" na categoria "mercearia"
    Quando o usuário define o orçamento como "20000"
    Então o saldo exibido deve ser "R$ 190,00"
    Quando o usuário apaga completamente o campo de orçamento
    Então o campo de orçamento não deve manter nenhum valor antigo
    Então o campo de orçamento deve mostrar o placeholder "Sem limite"

Cenário: Orçamento perto do limite exibe alerta visual
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Carne" com preço "9000" na categoria "carnes"
    Quando o usuário define o orçamento como "10000"
    Então um alerta de "perto do limite" deve aparecer

Cenário: Orçamento estourado exibe um alerta mais forte
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Carne" com preço "15000" na categoria "carnes"
    Quando o usuário define o orçamento como "10000"
    Então um alerta de "orçamento estourado" deve aparecer

Cenário: Orçamento bem acima do gasto não exibe nenhum alerta
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Café" com preço "1000" na categoria "mercearia"
    Quando o usuário define o orçamento como "50000"
    Então nenhum alerta de orçamento deve estar visível
