*** Comments ***
steps do painel financeiro. o principal é a regressão do saldo preso com valor antigo
depois de limpar o orçamento (features/orcamento_e_saldo.robot)


*** Settings ***
Resource    ../pages/app_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Quando o usuário define o orçamento como "${digitos}"
    Definir Valor Do Orcamento    ${digitos}

Quando o usuário apaga completamente o campo de orçamento
    Limpar Campo De Orcamento

Então o total do carrinho deve ser "${valor_esperado}"
    ${total}=    Obter Total Do Carrinho
    Should Be Equal As Strings    ${total}    ${valor_esperado}

Então o saldo exibido deve ser "${valor_esperado}"
    Linha De Saldo Deve Estar Visivel
    ${saldo}=    Obter Saldo Exibido
    Should Contain    ${saldo}    ${valor_esperado}

Então a linha de saldo não deve estar visível
    Linha De Saldo Deve Estar Escondida

Então o campo de orçamento deve mostrar o placeholder "Sem limite"
    Placeholder Sem Limite Deve Estar Visivel

Então o campo de orçamento não deve manter nenhum valor antigo
    [Documentation]    depois de limpar, o campo (e o saldo calculado dele) tem que voltar a
    ...    zero de verdade, não só na aparência
    Campo De Orcamento Deve Estar Vazio
    Linha De Saldo Deve Estar Escondida

Então um alerta de "perto do limite" deve aparecer
    Badge De Orcamento Deve Conter    Perto do limite

Então um alerta de "orçamento estourado" deve aparecer
    Badge De Orcamento Deve Conter    Orçamento estourado

Então nenhum alerta de orçamento deve estar visível
    Wait For Elements State    ${BADGE_ORCAMENTO}    hidden    timeout=${TIMEOUT_PADRAO}
