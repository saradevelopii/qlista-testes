*** Comments ***
page object da tela de corredores. os fixos têm só nome e alça; os personalizados também
têm Renomear e Excluir. sobre o arrasto: o SortableJS precisa de eventos de mousemove no
caminho, então Arrastar Corredor Para Posicao move o mouse em passos; um drag and drop de
um passo só não funciona direito aqui


*** Settings ***
Library    Browser
Library    Collections


*** Variables ***
${PAINEL_CORREDORES}          id=painel-corredores
${LISTA_CORREDORES}            css=#painel-corredores .corredores__lista
${CAMPO_NOVO_CORREDOR}        id=campo-novo-corredor
${FORM_NOVO_CORREDOR}          id=form-novo-corredor
${BOTAO_ADICIONAR_CORREDOR}   css=#form-novo-corredor button[type="submit"]


*** Keywords ***
Criar Novo Corredor
    [Arguments]    ${nome_corredor}
    Fill Text    ${CAMPO_NOVO_CORREDOR}    ${nome_corredor}
    Click    ${BOTAO_ADICIONAR_CORREDOR}

Localizador Da Linha Do Corredor
    [Arguments]    ${nome_corredor}
    ${locator}=    Set Variable
    ...    xpath=//span[@class="corredores__nome" and text()="${nome_corredor}"]/ancestor::li[contains(concat(" ", normalize-space(@class), " "), " corredores__item ")]
    RETURN    ${locator}

Corredor Deve Aparecer Na Lista
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    Wait For Elements State    ${linha}    visible    timeout=${TIMEOUT_PADRAO}

Corredor Nao Deve Aparecer Na Lista
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    Wait For Elements State    ${linha}    hidden    timeout=${TIMEOUT_PADRAO}

Corredor Deve Ter Acoes De Renomear E Excluir
    [Documentation]    só corredor personalizado tem essas ações; serve pra confirmar que os
    ...    fixos não ganham os botões
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    Wait For Elements State    ${linha} >> .corredores__acao >> nth=0    visible    timeout=${TIMEOUT_PADRAO}

Corredor Nao Deve Ter Acoes De Renomear E Excluir
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    ${quantidade}=    Get Element Count    ${linha} >> .corredores__acao
    Should Be Equal As Integers    ${quantidade}    0

Clicar Em Renomear Corredor
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    Click    ${linha} >> .corredores__acao >> nth=0

Clicar Em Excluir Corredor
    [Arguments]    ${nome_corredor}
    ${linha}=    Localizador Da Linha Do Corredor    ${nome_corredor}
    Click    ${linha} >> .corredores__acao--excluir

Obter Ordem Atual Dos Corredores
    [Documentation]    nomes dos corredores na ordem da tela, pra checar reordenação
    ${elementos}=    Get Elements    css=#painel-corredores .corredores__nome
    ${nomes}=    Create List
    FOR    ${elemento}    IN    @{elementos}
        ${nome}=    Get Text    ${elemento}
        Append To List    ${nomes}    ${nome}
    END
    RETURN    ${nomes}

Arrastar Corredor Para Posicao
    [Documentation]    arrasta o corredor de origem até a posição do destino. o mouse precisa
    ...    andar em passos intermediários, senão o SortableJS não reconhece o
    ...    arrasto
    [Arguments]    ${nome_corredor_origem}    ${nome_corredor_destino}
    ${linha_origem}=    Localizador Da Linha Do Corredor    ${nome_corredor_origem}
    ${linha_destino}=    Localizador Da Linha Do Corredor    ${nome_corredor_destino}
    ${alca_origem}=    Set Variable    ${linha_origem} >> .corredores__alca
    ${caixa_origem}=    Get BoundingBox    ${alca_origem}
    ${caixa_destino}=    Get BoundingBox    ${linha_destino}

    ${origem_x}=    Evaluate    ${caixa_origem}[x] + ${caixa_origem}[width] / 2
    ${origem_y}=    Evaluate    ${caixa_origem}[y] + ${caixa_origem}[height] / 2
    ${destino_x}=    Evaluate    ${caixa_destino}[x] + ${caixa_destino}[width] / 2
    ${destino_y}=    Evaluate    ${caixa_destino}[y] + ${caixa_destino}[height] / 2

    Mouse Move    ${origem_x}    ${origem_y}
    Mouse Button    down
    Mouse Move    ${origem_x}    ${origem_y}    steps=3
    Mouse Move    ${destino_x}    ${destino_y}    steps=10
    Mouse Move    ${destino_x}    ${destino_y}    steps=3
    Mouse Button    up
