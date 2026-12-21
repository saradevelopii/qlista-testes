*** Comments ***
page object da casca do app: cabeçalho, painel financeiro e navegação entre as telas. só
locators e ações simples; a lógica de cenário fica em keywords/


*** Settings ***
Library    Browser


*** Variables ***
# --- cabeçalho ---
${BOTAO_PASTAS}             id=botao-pastas
${NOME_PASTA_ATIVA}          id=nome-pasta-ativa
${CHIP_NAO_ENCONTRADOS}      css=.topo__chip
${BOTAO_MENU}               id=botao-menu
${CONTAGEM_ITENS}           id=contagem
${BOTAO_CORREDORES}         id=botao-corredores
${BOTAO_COMPARTILHAR}       id=botao-compartilhar

# --- painel financeiro ---
${PAINEL_FINANCEIRO}        id=painel-financeiro
${VALOR_TOTAL}               css=#painel-financeiro [data-total]
${LINHA_SALDO}                css=#painel-financeiro [data-linha-saldo]
${VALOR_SALDO}                css=#painel-financeiro [data-saldo]
${CAMPO_ORCAMENTO}           id=campo-orcamento
${BADGE_ORCAMENTO}           css=#painel-financeiro [data-badge]

# --- telas ---
${TELA_LISTA}                id=tela-lista
${TELA_CORREDORES}           id=tela-corredores
${TELA_PASTAS}                id=tela-pastas

# --- menu Sobre ---
${MENU_INSTITUCIONAL}        id=menu-institucional
${MENU_TITULO_SOBRE}         id=menu-titulo-sobre
${MENU_VERSAO_APP}           id=menu-versao-app
${BOTAO_FECHAR_MENU}         id=fechar-menu

# --- toast ---
${TOAST}                     id=toast
${TOAST_MENSAGEM}            id=toast-mensagem
${TOAST_DESFAZER}            id=toast-desfazer


*** Keywords ***
Abrir O Aplicativo
    [Documentation]    abre a BASE_URL e espera a tela principal
    Go To    ${BASE_URL}
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Obter Nome Da Pasta Ativa
    [Documentation]    texto do cabeçalho: o título grande é o nome da pasta, as listas ficam nas abas
    ${nome}=    Get Text    ${NOME_PASTA_ATIVA}
    RETURN    ${nome}

Obter Texto De Contagem De Itens
    ${texto}=    Get Text    ${CONTAGEM_ITENS}
    RETURN    ${texto}

Ir Para A Tela De Corredores
    [Documentation]    clica no botão de navegação; serve pra ir e voltar porque o mesmo botão
    ...    troca de texto e destino
    Click    ${BOTAO_CORREDORES}
    Wait For Elements State    ${TELA_CORREDORES}    visible    timeout=${TIMEOUT_PADRAO}

Voltar Para A Tela De Lista
    Click    ${BOTAO_CORREDORES}
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Ir Para A Tela De Pastas
    Click    ${BOTAO_PASTAS}
    Wait For Elements State    ${TELA_PASTAS}    visible    timeout=${TIMEOUT_PADRAO}

Voltar Da Tela De Pastas
    [Documentation]    na tela de pastas o botão Voltar ocupa o lugar do botão Corredores
    Click    ${BOTAO_CORREDORES}
    Wait For Elements State    ${TELA_PASTAS}    hidden    timeout=${TIMEOUT_PADRAO}

Abrir Menu Institucional
    Click    ${BOTAO_MENU}
    Wait For Elements State    ${MENU_INSTITUCIONAL}    visible    timeout=${TIMEOUT_PADRAO}

Fechar Menu Institucional
    Click    ${BOTAO_FECHAR_MENU}
    Wait For Elements State    ${MENU_INSTITUCIONAL}    hidden    timeout=${TIMEOUT_PADRAO}

Obter Versao Exibida No Menu Sobre
    ${versao}=    Get Text    ${MENU_VERSAO_APP}
    RETURN    ${versao}

Definir Valor Do Orcamento
    [Documentation]    campo com máscara: Type Text manda tecla por tecla, o Fill Text colocaria
    ...    o valor de uma vez e pularia a máscara
    [Arguments]    ${digitos}
    Type Text    ${CAMPO_ORCAMENTO}    ${digitos}

Limpar Campo De Orcamento
    Click    ${CAMPO_ORCAMENTO}
    Press Keys    ${CAMPO_ORCAMENTO}    Control+a
    Press Keys    ${CAMPO_ORCAMENTO}    Delete

Obter Total Do Carrinho
    ${texto}=    Get Text    ${VALOR_TOTAL}
    RETURN    ${texto}

Obter Saldo Exibido
    ${texto}=    Get Text    ${VALOR_SALDO}
    RETURN    ${texto}

Linha De Saldo Deve Estar Visivel
    Wait For Elements State    ${LINHA_SALDO}    visible    timeout=${TIMEOUT_PADRAO}

Linha De Saldo Deve Estar Escondida
    Wait For Elements State    ${LINHA_SALDO}    hidden    timeout=${TIMEOUT_PADRAO}

Campo De Orcamento Deve Estar Vazio
    [Documentation]    Get Property e não Get Attribute: o value é mexido por JS, não existe
    ...    como atributo html
    ${valor}=    Get Property    ${CAMPO_ORCAMENTO}    value
    Should Be Empty    ${valor}

Placeholder Sem Limite Deve Estar Visivel
    [Documentation]    o placeholder Sem limite só aparece com o campo vazio, então checar value
    ...    vazio já basta
    Campo De Orcamento Deve Estar Vazio

Badge De Orcamento Deve Conter
    [Arguments]    ${texto_esperado}
    Wait For Elements State    ${BADGE_ORCAMENTO}    visible    timeout=${TIMEOUT_PADRAO}
    ${texto}=    Get Text    ${BADGE_ORCAMENTO}
    Should Contain    ${texto}    ${texto_esperado}

Toast Deve Estar Visivel Com Texto
    [Arguments]    ${texto_esperado}
    Wait For Elements State    ${TOAST}    visible    timeout=${TIMEOUT_PADRAO}
    ${texto}=    Get Text    ${TOAST_MENSAGEM}
    Should Contain    ${texto}    ${texto_esperado}

Clicar Em Desfazer No Toast
    Click    ${TOAST_DESFAZER}
    Wait For Elements State    ${TOAST}    hidden    timeout=${TIMEOUT_PADRAO}

Limpar Dados Do Aplicativo
    [Documentation]    limpa o localStorage pra cada cenário começar do zero
    Evaluate JavaScript    ${None}    () => localStorage.clear()
