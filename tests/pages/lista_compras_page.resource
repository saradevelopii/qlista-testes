*** Comments ***
page object da tela da lista: formulário de adicionar, autocompletar, linhas de item e
seção de concluídos. as linhas não têm id fixo, então o locator procura o texto em
.item__nome e sobe com xpath=ancestor::li até o item


*** Settings ***
Library    Browser


*** Variables ***
# --- formulário de adicionar (barra fixa embaixo) ---
${FORMULARIO}                id=formulario
${CAMPO_NOME}                 id=campo-nome
${CAMPO_QUANTIDADE}           id=campo-quantidade
${CAMPO_UNIDADE}               id=campo-unidade
${CAMPO_CATEGORIA}             id=campo-categoria
${CAMPO_PRECO}                 id=campo-preco
${BOTAO_ADICIONAR}             css=#formulario button[type="submit"]
${SELETOR_TIPO_PRECO}          id=seletor-tipo-preco
${OPCAO_PRECO_FECHADO}         css=#seletor-tipo-preco .seletor-preco__opcao[data-tipo="fechado"]
${OPCAO_PRECO_POR_KG_L}        css=#seletor-tipo-preco .seletor-preco__opcao[data-tipo="porKgL"]

# --- autocompletar ---
${LISTA_SUGESTOES}             id=sugestoes
${ITENS_SUGESTOES}             css=#sugestoes .sugestoes__item

# --- estados vazios ---
${MENSAGEM_VAZIO}              id=vazio
${MENSAGEM_VAZIO_PENDENTES}    id=vazio-pendentes

# --- pendentes ---
${LISTA_PENDENTES}             id=lista
${GRUPOS_DE_CORREDOR}          css=#lista .item-grupo

# --- concluídos ---
${SECAO_CONCLUIDOS}            id=secao-concluidos
${BOTAO_ALTERNAR_CONCLUIDOS}   id=alternar-concluidos
${TITULO_CONCLUIDOS}           id=concluidos-titulo
${BOTAO_LIMPAR_CONCLUIDOS}     id=limpar-concluidos
${LISTA_CONCLUIDOS}            id=lista-concluidos


*** Keywords ***
Preencher Nome Do Produto
    [Arguments]    ${nome}
    Fill Text    ${CAMPO_NOME}    ${nome}

Preencher Quantidade Do Produto
    [Arguments]    ${quantidade}
    Fill Text    ${CAMPO_QUANTIDADE}    ${quantidade}

Selecionar Unidade Do Produto
    [Arguments]    ${unidade}
    Select Options By    ${CAMPO_UNIDADE}    value    ${unidade}

Selecionar Categoria Do Produto
    [Arguments]    ${categoria_chave}
    Select Options By    ${CAMPO_CATEGORIA}    value    ${categoria_chave}

Preencher Preco Do Produto
    [Documentation]    campo com máscara: Type Text manda tecla por tecla, necessário pra
    ...    máscara formatar (1500 vira R$ 15,00)
    [Arguments]    ${digitos}
    Type Text    ${CAMPO_PRECO}    ${digitos}

Clicar Em Adicionar
    Click    ${BOTAO_ADICIONAR}

Adicionar Produto Simples
    [Documentation]    só o nome, o resto no padrão do formulário (cobre o 1 unidade implícito)
    [Arguments]    ${nome}
    Preencher Nome Do Produto    ${nome}
    Clicar Em Adicionar

Adicionar Produto Completo
    [Arguments]    ${nome}    ${quantidade}    ${unidade}    ${categoria_chave}    ${preco_digitos}=${EMPTY}
    Preencher Nome Do Produto    ${nome}
    Preencher Quantidade Do Produto    ${quantidade}
    Selecionar Unidade Do Produto    ${unidade}
    Selecionar Categoria Do Produto    ${categoria_chave}
    IF    "${preco_digitos}" != "${EMPTY}"
        Preencher Preco Do Produto    ${preco_digitos}
    END
    Clicar Em Adicionar

# --- achar a linha de um item pelo nome ---

Localizador Da Linha Do Item
    [Documentation]    monta o locator do li do item pelo nome exato, dentro da seção informada
    ...    (pendentes ou concluídos). sem escopar por seção, um item concluído
    ...    existiria no DOM mesmo fora de onde devia aparecer e esconderia bug
    [Arguments]    ${nome_produto}    ${secao}=pendentes
    ${id_secao}=    Set Variable If    "${secao}" == "pendentes"    lista    lista-concluidos
    ${locator}=    Set Variable
    ...    xpath=//*[@id="${id_secao}"]//span[@class="item__nome" and text()="${nome_produto}"]/ancestor::li[contains(concat(" ", normalize-space(@class), " "), " item ")]
    RETURN    ${locator}

Item Deve Estar Visivel Nos Pendentes
    [Arguments]    ${nome_produto}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=pendentes
    Wait For Elements State    ${linha}    visible    timeout=${TIMEOUT_PADRAO}

Item Deve Estar Visivel Nos Concluidos
    [Documentation]    a seção de concluídos precisa estar expandida antes (ver Expandir Secao
    ...    De Concluidos), senão o ul fica oculto e o item nunca fica visible
    [Arguments]    ${nome_produto}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=concluidos
    Wait For Elements State    ${linha}    visible    timeout=${TIMEOUT_PADRAO}

Item Nao Deve Existir
    [Documentation]    o produto não existe em nenhuma das duas seções; usado depois de excluir
    ...    de verdade
    [Arguments]    ${nome_produto}
    ${linha_pendentes}=    Localizador Da Linha Do Item    ${nome_produto}    secao=pendentes
    ${linha_concluidos}=    Localizador Da Linha Do Item    ${nome_produto}    secao=concluidos
    Wait For Elements State    ${linha_pendentes}    hidden    timeout=${TIMEOUT_PADRAO}
    Wait For Elements State    ${linha_concluidos}    hidden    timeout=${TIMEOUT_PADRAO}

Obter Detalhe Do Item
    [Documentation]    linha de detalhe abaixo do nome (ex: 1 unidade · Mercearia · R$ 5,00)
    [Arguments]    ${nome_produto}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=${secao}
    ${detalhe}=    Get Text    ${linha} >> .item__detalhe
    RETURN    ${detalhe}

Marcar Item Como Comprado
    [Arguments]    ${nome_produto}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=${secao}
    Click    ${linha} >> .item__marcar

Item Deve Estar Marcado Como Comprado
    [Arguments]    ${nome_produto}    ${secao}=concluidos
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=${secao}
    ${classe}=    Get Attribute    ${linha}    class
    Should Contain    ${classe}    item--feito

Abrir Edicao Do Item
    [Arguments]    ${nome_produto}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=${secao}
    Click    ${linha} >> .item__corpo
    ${em_edicao}=    Localizador Da Linha Em Edicao
    Wait For Elements State    ${em_edicao} >> .item__edicao    visible    timeout=${TIMEOUT_PADRAO}

Localizador Da Linha Em Edicao
    [Documentation]    com o formulário aberto a linha não mostra mais o nome (vira um campo),
    ...    então ela não pode ser achada pelo texto. só uma linha fica em edição por vez
    RETURN    css=li.item.item--edicao

Editar Nome No Formulario De Edicao
    [Arguments]    ${nome_produto_atual}    ${novo_nome}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Fill Text    ${linha} >> .item__edicao-campo--nome    ${novo_nome}

Editar Quantidade No Formulario De Edicao
    [Arguments]    ${nome_produto_atual}    ${nova_quantidade}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Fill Text    ${linha} >> .item__edicao-campo--numero >> nth=0    ${nova_quantidade}

Salvar Formulario De Edicao
    [Arguments]    ${nome_produto_atual}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Click    ${linha} >> .item__edicao-salvar

Cancelar Formulario De Edicao
    [Arguments]    ${nome_produto_atual}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Click    ${linha} >> .item__edicao-cancelar

Excluir Item
    [Documentation]    clica no × da linha, que abre a confirmação; confirmar ou cancelar fica
    ...    com quem chama (dialogo_page.resource)
    [Arguments]    ${nome_produto}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}    secao=${secao}
    Click    ${linha} >> .item__excluir

# --- concluídos ---

Expandir Secao De Concluidos
    Click    ${BOTAO_ALTERNAR_CONCLUIDOS}
    Wait For Elements State    ${LISTA_CONCLUIDOS}    visible    timeout=${TIMEOUT_PADRAO}

Clicar Em Limpar Concluidos
    Click    ${BOTAO_LIMPAR_CONCLUIDOS}

Obter Titulo Da Secao De Concluidos
    ${texto}=    Get Text    ${TITULO_CONCLUIDOS}
    RETURN    ${texto}

Secao De Concluidos Nao Deve Estar Visivel
    Wait For Elements State    ${SECAO_CONCLUIDOS}    hidden    timeout=${TIMEOUT_PADRAO}

# --- estados vazios ---

Mensagem De Lista Vazia Deve Estar Visivel
    Wait For Elements State    ${MENSAGEM_VAZIO}    visible    timeout=${TIMEOUT_PADRAO}

Mensagem De Pendentes Vazios Deve Estar Visivel
    Wait For Elements State    ${MENSAGEM_VAZIO_PENDENTES}    visible    timeout=${TIMEOUT_PADRAO}

# --- autocompletar ---

Digitar No Campo Nome Sem Enviar
    [Arguments]    ${texto}
    Fill Text    ${CAMPO_NOME}    ${texto}

Sugestao Deve Aparecer Com Texto
    [Arguments]    ${texto_esperado}
    Wait For Elements State    ${LISTA_SUGESTOES}    visible    timeout=${TIMEOUT_PADRAO}
    ${textos}=    Get Text    ${ITENS_SUGESTOES}
    Should Contain    ${textos}    ${texto_esperado}

Clicar Na Primeira Sugestao
    Click    css=#sugestoes .sugestoes__item >> nth=0

Campo De Nome Deve Conter
    [Documentation]    Get Property e não Get Attribute (ver Campo De Orcamento Deve Estar
    ...    Vazio)
    [Arguments]    ${texto_esperado}
    ${valor}=    Get Property    ${CAMPO_NOME}    value
    Should Be Equal As Strings    ${valor}    ${texto_esperado}

# --- tipo de preço (fechado x por kg/L) ---

Escolher Tipo De Preco No Formulario
    [Arguments]    ${tipo}
    ${opcao}=    Set Variable If    "${tipo}" == "fechado"    ${OPCAO_PRECO_FECHADO}    ${OPCAO_PRECO_POR_KG_L}
    Click    ${opcao}

Adicionar Produto Com Tipo De Preco
    [Arguments]    ${nome}    ${quantidade}    ${unidade}    ${tipo}    ${preco_digitos}
    Preencher Nome Do Produto    ${nome}
    Preencher Quantidade Do Produto    ${quantidade}
    Selecionar Unidade Do Produto    ${unidade}
    IF    "${unidade}" in ["g", "ml", "kg", "L"]
        Escolher Tipo De Preco No Formulario    ${tipo}
    END
    Preencher Preco Do Produto    ${preco_digitos}
    Clicar Em Adicionar

Seletor De Tipo De Preco Deve Estar Visivel
    Wait For Elements State    ${SELETOR_TIPO_PRECO}    visible    timeout=${TIMEOUT_PADRAO}

Seletor De Tipo De Preco Deve Estar Escondido
    Wait For Elements State    ${SELETOR_TIPO_PRECO}    hidden    timeout=${TIMEOUT_PADRAO}

Campo De Preco Deve Ter Placeholder
    [Arguments]    ${esperado}
    ${placeholder}=    Get Property    ${CAMPO_PRECO}    placeholder
    Should Be Equal As Strings    ${placeholder}    ${esperado}

Editar Preco No Formulario De Edicao
    [Documentation]    o campo vem preenchido (precoInput), então limpa antes pra máscara
    ...    recomeçar
    [Arguments]    ${nome_produto_atual}    ${digitos}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Fill Text    ${linha} >> .item__edicao-campo--numero >> nth=1    ${EMPTY}
    Type Text    ${linha} >> .item__edicao-campo--numero >> nth=1    ${digitos}

Preco Da Edicao Deve Estar Preenchido Com
    [Arguments]    ${nome_produto_atual}    ${esperado}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    ${valor}=    Get Property    ${linha} >> .item__edicao-campo--numero >> nth=1    value
    Should Contain    ${valor}    ${esperado}

Escolher Tipo De Preco Na Edicao
    [Arguments]    ${nome_produto_atual}    ${tipo}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    Click    ${linha} >> .seletor-preco__opcao[data-tipo="${tipo}"]

Tipo De Preco Da Edicao Deve Estar Ativo
    [Arguments]    ${nome_produto_atual}    ${tipo}    ${secao}=pendentes
    ${linha}=    Localizador Da Linha Em Edicao
    ${pressionado}=    Get Attribute    ${linha} >> .seletor-preco__opcao[data-tipo="${tipo}"]    aria-pressed
    Should Be Equal As Strings    ${pressionado}    true

# --- agrupamento: cabeçalho de corredor, de prazo ou de não encontrados ---

Item Deve Estar Sob O Cabecalho
    [Documentation]    cada grupo é um li.item-grupo-container com o cabeçalho (div.item-grupo) e
    ...    a lista de itens; vale pra corredor, grupo de prazo e seção Não encontrados
    [Arguments]    ${titulo_do_grupo}    ${nome_produto}
    ${linha}=    Set Variable
    ...    xpath=//*[@id="lista"]//li[contains(@class, "item-grupo-container")][./div[contains(@class, "item-grupo") and contains(normalize-space(.), "${titulo_do_grupo}")]]//span[@class="item__nome" and text()="${nome_produto}"]
    Wait For Elements State    ${linha}    visible    timeout=${TIMEOUT_PADRAO}

Item Nao Deve Estar Sob O Cabecalho
    [Arguments]    ${titulo_do_grupo}    ${nome_produto}
    ${linha}=    Set Variable
    ...    xpath=//*[@id="lista"]//li[contains(@class, "item-grupo-container")][./div[contains(@class, "item-grupo") and contains(normalize-space(.), "${titulo_do_grupo}")]]//span[@class="item__nome" and text()="${nome_produto}"]
    Wait For Elements State    ${linha}    detached    timeout=${TIMEOUT_PADRAO}

# --- não encontrado ---

Clicar Na Lupa Do Item
    [Documentation]    a mesma tecla marca e, no item já marcado, tira a marca de não encontrado
    [Arguments]    ${nome_produto}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}
    Click    ${linha} >> .item__nao-encontrado

Item Deve Estar Marcado Como Nao Encontrado
    [Arguments]    ${nome_produto}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}
    ${classe}=    Get Attribute    ${linha}    class
    Should Contain    ${classe}    item--nao-encontrado

Item Nao Deve Estar Marcado Como Nao Encontrado
    [Arguments]    ${nome_produto}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}
    ${classe}=    Get Attribute    ${linha}    class
    Should Not Contain    ${classe}    item--nao-encontrado

Selo De Nao Encontrado Deve Mostrar
    [Arguments]    ${nome_produto}    ${esperado}
    ${linha}=    Localizador Da Linha Do Item    ${nome_produto}
    ${texto}=    Get Text    ${linha} >> .item__selo
    Should Contain    ${texto}    ${esperado}

Chip De Nao Encontrados Deve Mostrar
    [Arguments]    ${esperado}
    Wait For Elements State    ${CHIP_NAO_ENCONTRADOS}    visible    timeout=${TIMEOUT_PADRAO}
    ${texto}=    Get Text    ${CHIP_NAO_ENCONTRADOS}
    Should Contain    ${texto}    ${esperado}

Chip De Nao Encontrados Nao Deve Existir
    Wait For Elements State    ${CHIP_NAO_ENCONTRADOS}    detached    timeout=${TIMEOUT_PADRAO}

Clicar No Chip De Nao Encontrados
    Click    ${CHIP_NAO_ENCONTRADOS}

Secao De Nao Encontrados Deve Estar Em Foco
    [Documentation]    o chip leva até a seção e põe o foco nela (tabindex -1)
    ${em_foco}=    Evaluate JavaScript    ${None}    () => document.activeElement && document.activeElement.id
    Should Be Equal As Strings    ${em_foco}    secao-nao-encontrados

Cabecalho De Nao Encontrados Deve Mostrar
    [Arguments]    ${esperado}
    ${texto}=    Get Text    id=secao-nao-encontrados
    Should Contain    ${texto}    ${esperado}
