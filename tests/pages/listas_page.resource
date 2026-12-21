*** Comments ***
page object das listas na navegação atual: abas de listas dentro da pasta ativa, diálogo
"Nova lista" (com a escolha entre compras e tarefas) e menu de opções da lista ativa (renomear
e excluir). só locators e ações simples


*** Settings ***
Library    Browser


*** Variables ***
# --- abas ---
${ABAS_LISTAS}                id=abas-listas
${ABA_NOVA_LISTA}             css=#abas-listas .aba-lista--nova .aba-lista__nome
${NOME_ABA_ATIVA}             css=#abas-listas .aba-lista--ativa .aba-lista__nome
${OPCOES_ABA_ATIVA}           css=#abas-listas .aba-lista--ativa .aba-lista__opcoes

# --- diálogo Nova lista ---
${DIALOGO_NOVA_LISTA}         id=dialogo-nova-lista
${CAMPO_NOVA_LISTA_NOME}      id=campo-nova-lista-nome
${AVISO_SO_NO_APARELHO}       id=aviso-tarefas
${BOTAO_CRIAR_LISTA}          css=#form-nova-lista button[type="submit"]
${BOTAO_CANCELAR_NOVA_LISTA}  id=nova-lista-cancelar
${CARTAO_TIPO_COMPRAS}        css=#form-nova-lista .tipo-lista:has(input[value="compras"])
${CARTAO_TIPO_TAREFAS}        css=#form-nova-lista .tipo-lista:has(input[value="tarefas"])
${RADIO_TIPO_COMPRAS}         css=#form-nova-lista input[value="compras"]
${RADIO_TIPO_TAREFAS}         css=#form-nova-lista input[value="tarefas"]

# --- menu de opções da lista ativa ---
${MENU_OPCOES_LISTA}          id=menu-opcoes-lista
${OPCAO_RENOMEAR_LISTA}       id=opcao-renomear-lista
${OPCAO_EXCLUIR_LISTA}        id=opcao-excluir-lista


*** Keywords ***
Abrir Dialogo De Nova Lista
    Click    ${ABA_NOVA_LISTA}
    Wait For Elements State    ${DIALOGO_NOVA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Escolher Tipo De Lista
    [Arguments]    ${tipo}
    IF    "${tipo}" == "tarefas"
        Click    ${CARTAO_TIPO_TAREFAS}
    ELSE
        Click    ${CARTAO_TIPO_COMPRAS}
    END

Criar Nova Lista
    [Documentation]    o tipo é escolhido só na criação e não muda depois; sem nome, o app sugere
    ...    "Compras" ou "Tarefas"
    [Arguments]    ${nome_lista}    ${tipo}=compras
    Abrir Dialogo De Nova Lista
    Escolher Tipo De Lista    ${tipo}
    Fill Text    ${CAMPO_NOVA_LISTA_NOME}    ${nome_lista}
    Click    ${BOTAO_CRIAR_LISTA}
    Wait For Elements State    ${DIALOGO_NOVA_LISTA}    hidden    timeout=${TIMEOUT_PADRAO}

Localizador Da Aba
    [Documentation]    a aba é o botão com o nome da lista; a de tarefas tem um ícone antes do
    ...    texto, que não atrapalha o normalize-space
    [Arguments]    ${nome_lista}
    ${locator}=    Set Variable
    ...    xpath=//*[@id="abas-listas"]//button[contains(@class, "aba-lista__nome") and normalize-space(.)="${nome_lista}"]
    RETURN    ${locator}

Aba Deve Existir
    [Arguments]    ${nome_lista}
    ${aba}=    Localizador Da Aba    ${nome_lista}
    Wait For Elements State    ${aba}    visible    timeout=${TIMEOUT_PADRAO}

Aba Nao Deve Existir
    [Arguments]    ${nome_lista}
    ${aba}=    Localizador Da Aba    ${nome_lista}
    Wait For Elements State    ${aba}    detached    timeout=${TIMEOUT_PADRAO}

Alternar Para A Lista
    [Arguments]    ${nome_lista}
    ${aba}=    Localizador Da Aba    ${nome_lista}
    Click    ${aba}

Obter Nome Da Lista Ativa
    ${nome}=    Get Text    ${NOME_ABA_ATIVA}
    RETURN    ${nome}

Aba Deve Ser De Tarefas
    [Documentation]    só a aba de tarefas tem o ícone e o nome acessível "..., lista de tarefas"
    [Arguments]    ${nome_lista}
    ${aba}=    Localizador Da Aba    ${nome_lista}
    ${rotulo}=    Get Attribute    ${aba}    aria-label
    Should Be Equal As Strings    ${rotulo}    ${nome_lista}, lista de tarefas

Aba Nao Deve Ter Marca De Tarefas
    [Documentation]    a aba de compras fica igual à de antes: só texto, sem aria-label extra
    [Arguments]    ${nome_lista}
    ${aba}=    Localizador Da Aba    ${nome_lista}
    ${rotulo}=    Get Attribute    ${aba}    aria-label
    Should Be Equal    ${rotulo}    ${None}

Abrir Opcoes Da Lista Ativa
    Click    ${OPCOES_ABA_ATIVA}
    Wait For Elements State    ${MENU_OPCOES_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Clicar Em Renomear A Lista Ativa
    Abrir Opcoes Da Lista Ativa
    Click    ${OPCAO_RENOMEAR_LISTA}

Clicar Em Excluir A Lista Ativa
    Abrir Opcoes Da Lista Ativa
    Click    ${OPCAO_EXCLUIR_LISTA}

Opcao De Excluir Lista Deve Estar Desabilitada
    [Documentation]    não dá pra excluir a última lista da pasta
    Abrir Opcoes Da Lista Ativa
    ${desabilitado}=    Get Attribute    ${OPCAO_EXCLUIR_LISTA}    disabled
    Should Not Be Equal    ${desabilitado}    ${None}
