*** Comments ***
steps de "não encontrado": marcar a lupa, seção no fim da lista, contador do topo, voltar ao
corredor e concluir de lá


*** Settings ***
Resource    ../pages/lista_compras_page.resource
Resource    ../pages/app_page.resource
Resource    ../resources/variaveis.resource


*** Keywords ***
Quando o usuário marca o produto "${nome}" como não encontrado
    Clicar Na Lupa Do Item    ${nome}

Quando o usuário tira a marca de não encontrado do produto "${nome}"
    Clicar Na Lupa Do Item    ${nome}

Então o produto "${nome}" deve estar na seção de não encontrados
    Item Deve Estar Sob O Cabecalho    Não encontrados    ${nome}
    Item Deve Estar Marcado Como Nao Encontrado    ${nome}

Então o produto "${nome}" não deve estar na seção de não encontrados
    Item Nao Deve Estar Sob O Cabecalho    Não encontrados    ${nome}

Então o produto "${nome}" deve estar no corredor "${corredor}"
    Item Deve Estar Sob O Cabecalho    ${corredor}    ${nome}

Então o produto "${nome}" deve mostrar o selo "${texto}"
    Selo De Nao Encontrado Deve Mostrar    ${nome}    ${texto}

Então o cabeçalho da seção deve mostrar "${texto}"
    Cabecalho De Nao Encontrados Deve Mostrar    ${texto}

Então o contador do topo deve mostrar "${texto}"
    Chip De Nao Encontrados Deve Mostrar    ${texto}

Então o contador de não encontrados não deve aparecer
    Chip De Nao Encontrados Nao Deve Existir

Quando o usuário toca no contador de não encontrados
    Clicar No Chip De Nao Encontrados

Então o foco deve estar na seção de não encontrados
    Secao De Nao Encontrados Deve Estar Em Foco

Quando o usuário conclui o produto "${nome}" de dentro da seção de não encontrados
    Marcar Item Como Comprado    ${nome}

Então o produto "${nome}" deve estar nos concluídos
    Expandir Secao De Concluidos
    Item Deve Estar Visivel Nos Concluidos    ${nome}
