*** Comments ***
page object dos diálogos de confirmação (excluir item, lista ou corredor) e de prompt de
texto (renomear), que no lugar do window.prompt nativo


*** Settings ***
Library    Browser


*** Variables ***
# --- confirmação ---
${DIALOGO_CONFIRMAR}          id=dialogo-remover
${DIALOGO_CONFIRMAR_MENSAGEM}    id=dialogo-mensagem
${DIALOGO_CONFIRMAR_CANCELAR}    id=dialogo-cancelar
${DIALOGO_CONFIRMAR_BOTAO}       id=dialogo-remover-botao

# --- prompt (renomear) ---
${DIALOGO_PROMPT}             id=dialogo-prompt
${DIALOGO_PROMPT_MENSAGEM}    id=dialogo-prompt-mensagem
${DIALOGO_PROMPT_CAMPO}       id=dialogo-prompt-campo
${DIALOGO_PROMPT_CANCELAR}    id=dialogo-prompt-cancelar
${DIALOGO_PROMPT_SALVAR}      id=dialogo-prompt-salvar


*** Keywords ***
Dialogo De Confirmacao Deve Estar Visivel Com Texto
    [Arguments]    ${texto_esperado}
    Wait For Elements State    ${DIALOGO_CONFIRMAR}    visible    timeout=${TIMEOUT_PADRAO}
    ${texto}=    Get Text    ${DIALOGO_CONFIRMAR_MENSAGEM}
    Should Contain    ${texto}    ${texto_esperado}

Confirmar Acao Destrutiva
    Click    ${DIALOGO_CONFIRMAR_BOTAO}
    Wait For Elements State    ${DIALOGO_CONFIRMAR}    hidden    timeout=${TIMEOUT_PADRAO}

Cancelar Acao Destrutiva
    Click    ${DIALOGO_CONFIRMAR_CANCELAR}
    Wait For Elements State    ${DIALOGO_CONFIRMAR}    hidden    timeout=${TIMEOUT_PADRAO}

Dialogo De Prompt Deve Estar Visivel Com Valor
    [Documentation]    Get Property e não Get Attribute (ver Campo De Orcamento Deve Estar
    ...    Vazio)
    [Arguments]    ${valor_esperado}
    Wait For Elements State    ${DIALOGO_PROMPT}    visible    timeout=${TIMEOUT_PADRAO}
    ${valor}=    Get Property    ${DIALOGO_PROMPT_CAMPO}    value
    Should Be Equal As Strings    ${valor}    ${valor_esperado}

Preencher Novo Nome No Prompt
    [Arguments]    ${novo_nome}
    Fill Text    ${DIALOGO_PROMPT_CAMPO}    ${novo_nome}

Salvar Prompt
    Click    ${DIALOGO_PROMPT_SALVAR}
    Wait For Elements State    ${DIALOGO_PROMPT}    hidden    timeout=${TIMEOUT_PADRAO}

Cancelar Prompt
    Click    ${DIALOGO_PROMPT_CANCELAR}
    Wait For Elements State    ${DIALOGO_PROMPT}    hidden    timeout=${TIMEOUT_PADRAO}

Renomear Via Prompt
    [Documentation]    preenche e salva, pro caso em que o cenário não precisa olhar o estado do
    ...    meio
    [Arguments]    ${novo_nome}
    Preencher Novo Nome No Prompt    ${novo_nome}
    Salvar Prompt
