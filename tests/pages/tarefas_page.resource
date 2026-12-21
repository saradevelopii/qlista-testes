*** Comments ***
page object da lista de tarefas: formulário de adicionar (nome + prazo), grupos por prazo,
linhas de tarefa e o que some nesse tipo de lista (painel financeiro, Corredores, Compartilhar).
as linhas de tarefa usam as mesmas classes dos itens de compras, então o locator de linha de
lista_compras_page.resource também vale aqui


*** Settings ***
Library    Browser
Library    DateTime
Resource    lista_compras_page.resource
Resource    app_page.resource


*** Variables ***
${FORMULARIO_TAREFA}          id=formulario-tarefa
${CAMPO_TAREFA_NOME}          id=campo-tarefa-nome
${CAMPO_TAREFA_PRAZO}         id=campo-tarefa-prazo
${CAMPO_TAREFA_DATA}          id=campo-tarefa-data
${DICA_DO_PRAZO}              id=dica-prazo
${BOTAO_ADICIONAR_TAREFA}     css=#formulario-tarefa button[type="submit"]
${CABECALHOS_DE_GRUPO}        css=#lista .item-grupo
${DIAS_DOS_CONCLUIDOS}        css=#lista-concluidos .concluidos__dia


*** Keywords ***
Adicionar Tarefa
    [Documentation]    prazo: sem, hoje, amanha ou data (esta pede também a data AAAA-MM-DD)
    [Arguments]    ${nome}    ${prazo}=sem    ${data}=${EMPTY}
    Fill Text    ${CAMPO_TAREFA_NOME}    ${nome}
    Select Options By    ${CAMPO_TAREFA_PRAZO}    value    ${prazo}
    IF    "${prazo}" == "data"
        Fill Text    ${CAMPO_TAREFA_DATA}    ${data}
    END
    Click    ${BOTAO_ADICIONAR_TAREFA}

Adicionar Tarefa Atrasada Pelo Aplicativo
    [Documentation]    o campo de data não aceita dia passado, então uma tarefa atrasada só
    ...    existe se o prazo dela passou: aqui ela é criada pela própria camada de
    ...    estado do app, com prazo de N dias atrás
    [Arguments]    ${nome}    ${dias_atras}
    ${prazo}=    Obter Data Em Dias    -${dias_atras}
    ${dados}=    Create Dictionary    nome=${nome}    prazo=${prazo}
    Evaluate JavaScript    ${None}
    ...    async (dados) => { const m = await import(new URL('js/loja.js', location.href).href); m.loja.adicionarTarefa(dados); }
    ...    arg=${dados}

Obter Data Em Dias
    [Documentation]    data local de hoje + N dias, no formato AAAA-MM-DD
    [Arguments]    ${dias}
    ${data}=    Get Current Date    result_format=%Y-%m-%d    increment=${dias} days
    RETURN    ${data}

Obter Textos De Todos
    [Documentation]    texto de cada elemento que casa com o seletor css, na ordem da tela (o
    ...    Get Text da Browser Library exige um único elemento)
    [Arguments]    ${seletor_css}
    ${textos}=    Evaluate JavaScript    ${None}
    ...    (seletor) => Array.from(document.querySelectorAll(seletor)).map((e) => e.textContent.trim())
    ...    arg=${seletor_css}
    RETURN    ${textos}

Titulos Dos Grupos Devem Ser
    [Arguments]    @{titulos_esperados}
    ${textos}=    Obter Textos De Todos    \#lista .item-grupo
    Should Be Equal    ${textos}    ${titulos_esperados}

Grupo Deve Conter A Tarefa
    [Documentation]    a tarefa está dentro do grupo de título informado
    [Arguments]    ${titulo_do_grupo}    ${nome}
    Item Deve Estar Sob O Cabecalho    ${titulo_do_grupo}    ${nome}

Dica Do Prazo Deve Estar Visivel
    Wait For Elements State    ${DICA_DO_PRAZO}    visible    timeout=${TIMEOUT_PADRAO}

Dica Do Prazo Deve Estar Escondida
    Wait For Elements State    ${DICA_DO_PRAZO}    hidden    timeout=${TIMEOUT_PADRAO}

Selecionar Prazo No Formulario
    [Arguments]    ${prazo}
    Select Options By    ${CAMPO_TAREFA_PRAZO}    value    ${prazo}

Campo De Data Deve Estar Visivel
    Wait For Elements State    ${CAMPO_TAREFA_DATA}    visible    timeout=${TIMEOUT_PADRAO}

Campo De Data Deve Ter Como Minimo Hoje
    ${minimo}=    Get Attribute    ${CAMPO_TAREFA_DATA}    min
    ${hoje}=    Obter Data Em Dias    0
    Should Be Equal As Strings    ${minimo}    ${hoje}

Detalhe Da Tarefa Deve Ser
    [Arguments]    ${nome}    ${esperado}
    ${detalhe}=    Obter Detalhe Do Item    ${nome}
    Should Be Equal As Strings    ${detalhe}    ${esperado}

Dias Dos Concluidos Devem Ser
    [Arguments]    @{esperados}
    ${textos}=    Obter Textos De Todos    \#lista-concluidos .concluidos__dia
    Should Be Equal    ${textos}    ${esperados}
