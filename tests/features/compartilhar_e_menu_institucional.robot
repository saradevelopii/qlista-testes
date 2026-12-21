*** Settings ***
Documentation    menu de compartilhar (um botão, três opções) e o Sobre com nome e versão.
...    clipboard, WhatsApp e Web Share só são checados até onde a UI do app mostra; o
...    que acontece fora do app não é escopo de teste de UI
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/compartilhar_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    compartilhar    menu


*** Test Cases ***
Cenário: Abrir o menu de compartilhamento mostra as três opções
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário abre o menu de compartilhamento
    Então o menu deve mostrar as opções de texto, WhatsApp e copiar link

Cenário: Escolher compartilhar como texto fecha o menu
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário abre o menu de compartilhamento
    Quando o usuário escolhe compartilhar como texto
    Então o menu de compartilhamento deve fechar

Cenário: Escolher enviar o link pelo WhatsApp fecha o menu
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o menu de compartilhamento
    Quando o usuário escolhe enviar o link pelo WhatsApp
    Então o menu de compartilhamento deve fechar

Cenário: Escolher copiar o link fecha o menu
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o menu de compartilhamento
    Quando o usuário escolhe copiar o link
    Então o menu de compartilhamento deve fechar

Cenário: O botão de compartilhar some nas telas de Corredores e Pastas
    [Documentation]    compartilhar e o formulário de adicionar só existem com uma lista aberta;
    ...    nas outras telas ficam escondidos
    Dado que o aplicativo está aberto com a lista vazia
    Então o botão de compartilhar deve estar visível
    Quando o usuário navega para a tela de Corredores
    Então o botão de compartilhar não deve estar visível
    Quando o usuário volta para a tela de Lista
    Então o botão de compartilhar deve estar visível
    Quando o usuário navega para a tela de Pastas
    Então o botão de compartilhar não deve estar visível

Cenário: O menu institucional exibe o nome e a versão do app
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o menu institucional
    Então o modal Sobre deve exibir o nome "Qlista"
    Então o modal Sobre deve exibir uma versão no formato SemVer

Cenário: Fechar o menu institucional esconde o modal
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário abre o menu institucional
    Quando o usuário fecha o menu institucional
