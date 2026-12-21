*** Comments ***
steps da lista de tarefas: tela, formulário, prazos, grupos, concluir com desfazer e o que não
deve aparecer nesse tipo de lista


*** Settings ***
Library    String
Resource    ../pages/tarefas_page.resource
Resource    ../pages/lista_compras_page.resource
Resource    ../pages/app_page.resource
Resource    ../pages/dialogo_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Então a contagem deve ser "${texto_esperado}"
    ${texto}=    Obter Texto De Contagem De Itens
    Should Be Equal As Strings    ${texto}    ${texto_esperado}

Então o formulário de tarefa deve estar visível
    Wait For Elements State    ${FORMULARIO_TAREFA}    visible    timeout=${TIMEOUT_PADRAO}

Então o painel de orçamento não deve estar visível
    Wait For Elements State    ${PAINEL_FINANCEIRO}    hidden    timeout=${TIMEOUT_PADRAO}

Então o painel de orçamento deve estar visível
    Wait For Elements State    ${PAINEL_FINANCEIRO}    visible    timeout=${TIMEOUT_PADRAO}

Então o botão de corredores não deve estar visível
    Wait For Elements State    ${BOTAO_CORREDORES}    hidden    timeout=${TIMEOUT_PADRAO}

Então o botão de corredores deve estar visível
    Wait For Elements State    ${BOTAO_CORREDORES}    visible    timeout=${TIMEOUT_PADRAO}

Então a mensagem de lista de tarefas vazia deve orientar o usuário
    Wait For Elements State    ${MENSAGEM_VAZIO}    visible    timeout=${TIMEOUT_PADRAO}
    ${texto}=    Get Text    ${MENSAGEM_VAZIO}
    Should Contain    ${texto}    Sem tarefas por aqui

Quando o usuário adiciona a tarefa "${nome}" sem prazo
    Adicionar Tarefa    ${nome}    sem

Quando o usuário adiciona a tarefa "${nome}" para hoje
    Adicionar Tarefa    ${nome}    hoje

Quando o usuário adiciona a tarefa "${nome}" para amanhã
    Adicionar Tarefa    ${nome}    amanha

Quando o usuário adiciona a tarefa "${nome}" para daqui a ${dias} dias
    ${data}=    Obter Data Em Dias    ${dias}
    Adicionar Tarefa    ${nome}    data    ${data}

Dado que existe a tarefa "${nome}" que venceu há ${dias} dias
    Adicionar Tarefa Atrasada Pelo Aplicativo    ${nome}    ${dias}

Então os grupos de tarefas devem ser "${grupos}"
    @{lista}=    Split String    ${grupos}    ,${SPACE}
    Titulos Dos Grupos Devem Ser    @{lista}

Então a tarefa "${nome}" deve estar no grupo "${grupo}"
    Grupo Deve Conter A Tarefa    ${grupo}    ${nome}

Então a tarefa "${nome}" deve aparecer na lista de pendentes
    Item Deve Estar Visivel Nos Pendentes    ${nome}

Então a tarefa "${nome}" não deve mais existir na lista
    Item Nao Deve Existir    ${nome}

Então a tarefa "${nome}" deve mostrar "${detalhe}"
    Detalhe Da Tarefa Deve Ser    ${nome}    ${detalhe}

Então a tarefa "${nome}" não deve ter botão de não encontrado
    ${linha}=    Localizador Da Linha Do Item    ${nome}
    ${quantidade}=    Get Element Count    ${linha} >> .item__nao-encontrado
    Should Be Equal As Integers    ${quantidade}    0

Quando o usuário seleciona o prazo "${prazo}" no formulário de tarefa
    Selecionar Prazo No Formulario    ${prazo}

Então a dica de que o prazo não envia aviso deve estar visível
    Dica Do Prazo Deve Estar Visivel

Então a dica de que o prazo não envia aviso deve estar escondida
    Dica Do Prazo Deve Estar Escondida

Então o campo de data deve estar visível e não aceitar dias passados
    Campo De Data Deve Estar Visivel
    Campo De Data Deve Ter Como Minimo Hoje

Quando o usuário conclui a tarefa "${nome}"
    Marcar Item Como Comprado    ${nome}

Então o aviso "Tarefa concluída" com desfazer deve aparecer
    Toast Deve Estar Visivel Com Texto    Tarefa concluída

Então a seção de concluídas deve mostrar "${titulo}"
    ${texto}=    Obter Titulo Da Secao De Concluidos
    Should Be Equal As Strings    ${texto}    ${titulo}

Então os dias dos concluídos devem ser "${dias}"
    @{lista}=    Split String    ${dias}    ,${SPACE}
    Dias Dos Concluidos Devem Ser    @{lista}

Quando o usuário exclui a tarefa "${nome}"
    Excluir Item    ${nome}
    Confirmar Acao Destrutiva

Quando o usuário edita a tarefa "${nome}" para o prazo "${prazo}"
    Abrir Edicao Do Item    ${nome}
    ${linha}=    Localizador Da Linha Em Edicao
    Select Options By    ${linha} >> select    value    ${prazo}
    Salvar Formulario De Edicao    ${nome}

Quando o usuário recarrega o aplicativo
    Reload
    Wait For Elements State    ${TELA_LISTA}    visible    timeout=${TIMEOUT_PADRAO}
