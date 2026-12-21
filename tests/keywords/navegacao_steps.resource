*** Comments ***
steps de navegação e estado geral, usados como Dado em quase toda feature (ex: começar com
a lista vazia)


*** Settings ***
Resource    ../pages/app_page.resource
Resource    ../pages/lista_compras_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Dado que o aplicativo está aberto com a lista vazia
    Limpar Dados Do Aplicativo
    Reload
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}
    Mensagem De Lista Vazia Deve Estar Visivel

Então a mensagem "Nenhum item na sacola" deve aparecer
    Mensagem De Lista Vazia Deve Estar Visivel
    ${texto}=    Obter Texto De Contagem De Itens
    Should Be Equal As Strings    ${texto}    Nenhum item na sacola

Então a mensagem de primeiro item deve orientar o usuário
    ${elemento}=    Set Variable    id=vazio
    ${texto}=    Get Text    ${elemento}
    Should Contain    ${texto}    Adicione seu primeiro item

Quando o usuário navega para a tela de Corredores
    Ir Para A Tela De Corredores

Quando o usuário volta para a tela de Lista
    Voltar Para A Tela De Lista

Quando o usuário navega para a tela de Pastas
    Ir Para A Tela De Pastas

Quando o usuário volta da tela de Pastas
    Voltar Da Tela De Pastas

Então o botão de compartilhar não deve estar visível
    Wait For Elements State    ${BOTAO_COMPARTILHAR}    hidden    timeout=${TIMEOUT_PADRAO}

Então o formulário de adicionar produto não deve estar visível
    Wait For Elements State    ${FORMULARIO}    hidden    timeout=${TIMEOUT_PADRAO}

Então o botão de compartilhar deve estar visível
    Wait For Elements State    ${BOTAO_COMPARTILHAR}    visible    timeout=${TIMEOUT_PADRAO}

Então o formulário de adicionar produto deve estar visível
    Wait For Elements State    ${FORMULARIO}    visible    timeout=${TIMEOUT_PADRAO}

Quando o usuário abre o menu institucional
    Abrir Menu Institucional

Quando o usuário fecha o menu institucional
    Fechar Menu Institucional

Então o modal Sobre deve exibir o nome "Qlista"
    ${titulo}=    Get Text    ${MENU_TITULO_SOBRE}
    Should Contain    ${titulo}    Qlista

Então o modal Sobre deve exibir uma versão no formato SemVer
    ${versao}=    Obter Versao Exibida No Menu Sobre
    Should Match Regexp    ${versao}    ^\\d+\\.\\d+\\.\\d+$
