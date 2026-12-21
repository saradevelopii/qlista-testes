*** Comments ***
page object do menu de compartilhar: um botão que abre três opções (texto, link pelo
WhatsApp e copiar link)


*** Settings ***
Library    Browser


*** Variables ***
${MENU_COMPARTILHAR}              id=menu-compartilhar
${OPCAO_COMPARTILHAR_TEXTO}       id=opcao-compartilhar-texto
${OPCAO_LINK_WHATSAPP}            id=opcao-link-whatsapp
${OPCAO_LINK_COPIAR}              id=opcao-link-copiar
${BOTAO_FECHAR_COMPARTILHAR}      id=fechar-menu-compartilhar


*** Keywords ***
Abrir Menu De Compartilhamento
    Click    ${BOTAO_COMPARTILHAR}
    Wait For Elements State    ${MENU_COMPARTILHAR}    visible    timeout=${TIMEOUT_PADRAO}

Menu De Compartilhamento Deve Ter As Tres Opcoes
    Wait For Elements State    ${OPCAO_COMPARTILHAR_TEXTO}    visible    timeout=${TIMEOUT_PADRAO}
    Wait For Elements State    ${OPCAO_LINK_WHATSAPP}    visible    timeout=${TIMEOUT_PADRAO}
    Wait For Elements State    ${OPCAO_LINK_COPIAR}    visible    timeout=${TIMEOUT_PADRAO}

Escolher Compartilhar Como Texto
    Click    ${OPCAO_COMPARTILHAR_TEXTO}

Escolher Link Pelo Whatsapp
    Click    ${OPCAO_LINK_WHATSAPP}

Escolher Copiar Link
    Click    ${OPCAO_LINK_COPIAR}

Fechar Menu De Compartilhamento
    Click    ${BOTAO_FECHAR_COMPARTILHAR}
    Wait For Elements State    ${MENU_COMPARTILHAR}    hidden    timeout=${TIMEOUT_PADRAO}
