*** Comments ***
steps de criar, renomear, excluir e alternar listas (abas dentro da pasta ativa) e do diálogo
Nova lista


*** Settings ***
Resource    ../pages/listas_page.resource
Resource    ../pages/dialogo_page.resource
Resource    ../pages/app_page.resource
Resource    ../resources/variaveis.resource
Resource    dialogo_steps.resource


*** Keywords ***
Quando o usuário cria uma nova lista de compras chamada "${nome_lista}"
    Criar Nova Lista    ${nome_lista}    compras

Quando o usuário cria uma nova lista de tarefas chamada "${nome_lista}"
    Criar Nova Lista    ${nome_lista}    tarefas

Dado que existe uma lista de tarefas chamada "${nome_lista}" aberta
    Criar Nova Lista    ${nome_lista}    tarefas

Dado que existem as listas de compras "${nome1}" e "${nome2}"
    Criar Nova Lista    ${nome1}    compras
    Criar Nova Lista    ${nome2}    compras

Então a lista "${nome_lista}" deve aparecer nas abas
    Aba Deve Existir    ${nome_lista}

Então a lista "${nome_lista}" não deve mais aparecer nas abas
    Aba Nao Deve Existir    ${nome_lista}

Então a lista ativa deve ser "${nome_esperado}"
    ${nome}=    Obter Nome Da Lista Ativa
    Should Be Equal As Strings    ${nome}    ${nome_esperado}

Quando o usuário alterna para a lista "${nome_lista}"
    Alternar Para A Lista    ${nome_lista}

Quando o usuário abre o diálogo de nova lista
    Abrir Dialogo De Nova Lista

Então o tipo Compras deve vir selecionado
    Wait For Elements State    ${RADIO_TIPO_COMPRAS}    checked    timeout=${TIMEOUT_PADRAO}

Então o nome sugerido da lista deve ser "${nome_esperado}"
    ${valor}=    Get Property    ${CAMPO_NOVA_LISTA_NOME}    value
    Should Be Equal As Strings    ${valor}    ${nome_esperado}

Quando o usuário escolhe o tipo Tarefas
    Escolher Tipo De Lista    tarefas

Quando o usuário escolhe o tipo Compras
    Escolher Tipo De Lista    compras

Então o aviso de que a lista fica só neste aparelho deve estar visível
    Wait For Elements State    ${AVISO_SO_NO_APARELHO}    visible    timeout=${TIMEOUT_PADRAO}

Então o aviso de que a lista fica só neste aparelho não deve estar visível
    Wait For Elements State    ${AVISO_SO_NO_APARELHO}    hidden    timeout=${TIMEOUT_PADRAO}

Quando o usuário cancela a criação da lista
    Click    ${BOTAO_CANCELAR_NOVA_LISTA}
    Wait For Elements State    ${DIALOGO_NOVA_LISTA}    hidden    timeout=${TIMEOUT_PADRAO}

Então a aba da lista "${nome_lista}" deve ter a marca de tarefas
    Aba Deve Ser De Tarefas    ${nome_lista}

Então a aba da lista "${nome_lista}" não deve ter a marca de tarefas
    Aba Nao Deve Ter Marca De Tarefas    ${nome_lista}

Quando o usuário renomeia a lista ativa para "${novo_nome}"
    Clicar Em Renomear A Lista Ativa
    Renomear Via Prompt    ${novo_nome}

Quando o usuário tenta excluir a lista ativa
    Clicar Em Excluir A Lista Ativa

Então a opção de excluir a lista deve estar desabilitada
    Opcao De Excluir Lista Deve Estar Desabilitada

Então o diálogo de confirmação deve mencionar a lista "${nome_lista}"
    Dialogo De Confirmacao Deve Estar Visivel Com Texto    ${nome_lista}
