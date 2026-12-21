*** Comments ***
hooks do navegador: uma instância pra suíte toda (rápido) e um contexto novo por teste,
que equivale a uma aba anônima e isola localStorage e service worker. sem isso uma lista
criada num teste vazaria pro próximo


*** Settings ***
Library    Browser
Resource    variaveis.resource
Resource    ../pages/app_page.resource


*** Keywords ***
Configuracao Da Suite
    [Documentation]    uma vez antes de todos os testes do arquivo: abre o navegador (contexto e
    ...    página são por teste)
    New Browser    browser=${NAVEGADOR}    headless=${MODO_HEADLESS}

Encerramento Da Suite
    [Documentation]    uma vez depois de todos
    Close Browser    ALL

Configuracao De Cada Teste
    [Documentation]    antes de cada teste: contexto novo (estado limpo de verdade, sem depender
    ...    do localStorage.clear() rodar antes do app ler o estado antigo) e abre o
    ...    app
    New Context    viewport={'width': ${VIEWPORT_MOBILE_LARGURA}, 'height': ${VIEWPORT_MOBILE_ALTURA}}
    New Page    ${BASE_URL}
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Configuracao De Cada Teste Em Viewport Desktop
    [Documentation]    variante pra suítes que precisam validar o layout de tela grande
    New Context    viewport={'width': ${VIEWPORT_DESKTOP_LARGURA}, 'height': ${VIEWPORT_DESKTOP_ALTURA}}
    New Page    ${BASE_URL}
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}

Encerramento De Cada Teste
    [Documentation]    depois de cada teste: print se falhou e fecha o contexto (descarta
    ...    localStorage, cookies e service worker daquela aba)
    Run Keyword If Test Failed    Take Screenshot
    Close Context
