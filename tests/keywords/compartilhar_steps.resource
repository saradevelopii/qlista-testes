*** Comments ***
steps do menu de compartilhar. copiar link e Web Share não são conferidos até o clipboard
ou o app de fora; aqui só se testa que a ação certa foi disparada (o menu fecha e a opção
escolhida é a correta)


*** Settings ***
Resource    ../pages/compartilhar_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Quando o usuário abre o menu de compartilhamento
    Abrir Menu De Compartilhamento

Então o menu deve mostrar as opções de texto, WhatsApp e copiar link
    Menu De Compartilhamento Deve Ter As Tres Opcoes

Quando o usuário escolhe compartilhar como texto
    Escolher Compartilhar Como Texto

Quando o usuário escolhe enviar o link pelo WhatsApp
    Escolher Link Pelo Whatsapp

Quando o usuário escolhe copiar o link
    Escolher Copiar Link

Então o menu de compartilhamento deve fechar
    Wait For Elements State    ${MENU_COMPARTILHAR}    hidden    timeout=${TIMEOUT_PADRAO}
