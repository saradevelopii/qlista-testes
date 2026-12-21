*** Comments ***
steps dos dois diálogos genéricos (confirmação e prompt de renomear). ficam à parte porque
servem pra item, lista e corredor


*** Settings ***
Resource    ../pages/dialogo_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Quando o usuário confirma a exclusão
    Confirmar Acao Destrutiva

Quando o usuário cancela a exclusão
    Cancelar Acao Destrutiva

Quando o usuário digita "${novo_nome}" como novo nome e salva
    Renomear Via Prompt    ${novo_nome}

Quando o usuário cancela o prompt de renomear
    Cancelar Prompt
