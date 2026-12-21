*** Comments ***
steps do ciclo de vida do item: adicionar, editar, marcar como comprado, excluir, limpar
concluídos e desfazer


*** Settings ***
Resource    ../pages/lista_compras_page.resource
Resource    ../pages/dialogo_page.resource
Resource    ../pages/app_page.resource
Resource    ../resources/variaveis.resource
Resource    dialogo_steps.resource


*** Keywords ***
Quando o usuário adiciona o produto "${nome}" sem preencher mais nada
    Adicionar Produto Simples    ${nome}

Quando o usuário adiciona o produto "${nome}" com quantidade "${quantidade}" unidade "${unidade}" na categoria "${categoria}"
    Adicionar Produto Completo    ${nome}    ${quantidade}    ${unidade}    ${categoria}

Quando o usuário adiciona o produto "${nome}" com preço "${preco_digitos}" na categoria "${categoria}"
    Adicionar Produto Completo    ${nome}    1    un    ${categoria}    ${preco_digitos}

Então o produto "${nome}" deve aparecer na lista de pendentes
    Item Deve Estar Visivel Nos Pendentes    ${nome}

Então o produto "${nome}" não deve mais existir na lista
    Item Nao Deve Existir    ${nome}

Então o produto "${nome}" deve mostrar o detalhe "${detalhe_esperado}"
    ${detalhe}=    Obter Detalhe Do Item    ${nome}
    Should Contain    ${detalhe}    ${detalhe_esperado}

Dado que o produto "${nome}" já foi adicionado à lista
    Adicionar Produto Simples    ${nome}
    Item Deve Estar Visivel Nos Pendentes    ${nome}

Quando o usuário abre a edição do produto "${nome}"
    Abrir Edicao Do Item    ${nome}

Quando o usuário digita "${novo_nome}" no campo de nome da edição do produto "${nome_atual}"
    Editar Nome No Formulario De Edicao    ${nome_atual}    ${novo_nome}

Quando o usuário cancela a edição do produto "${nome}"
    Cancelar Formulario De Edicao    ${nome}

Quando o usuário edita o produto "${nome_atual}" para se chamar "${novo_nome}"
    Abrir Edicao Do Item    ${nome_atual}
    Editar Nome No Formulario De Edicao    ${nome_atual}    ${novo_nome}
    Salvar Formulario De Edicao    ${nome_atual}

Quando o usuário edita a quantidade do produto "${nome}" para "${nova_quantidade}"
    Abrir Edicao Do Item    ${nome}
    Editar Quantidade No Formulario De Edicao    ${nome}    ${nova_quantidade}
    Salvar Formulario De Edicao    ${nome}

Quando o usuário marca o produto "${nome}" como comprado
    Marcar Item Como Comprado    ${nome}

Então o produto "${nome}" deve estar marcado como comprado
    Item Deve Estar Marcado Como Comprado    ${nome}

Quando o usuário tenta excluir o produto "${nome}"
    Excluir Item    ${nome}

Então o diálogo de confirmação deve mencionar o produto "${nome}"
    Dialogo De Confirmacao Deve Estar Visivel Com Texto    ${nome}

Dado que os produtos "${nome1}" e "${nome2}" foram adicionados e marcados como comprados
    Adicionar Produto Simples    ${nome1}
    Adicionar Produto Simples    ${nome2}
    Marcar Item Como Comprado    ${nome1}
    Marcar Item Como Comprado    ${nome2}

Quando o usuário expande a seção de concluídos
    Expandir Secao De Concluidos

Quando o usuário limpa os itens concluídos
    Clicar Em Limpar Concluidos

Então um aviso de itens removidos deve aparecer
    Toast Deve Estar Visivel Com Texto    Itens removidos da lista

Quando o usuário clica em desfazer
    Clicar Em Desfazer No Toast

Então a seção de concluídos não deve mais estar visível
    Secao De Concluidos Nao Deve Estar Visivel

Quando o usuário digita "${texto}" no campo de produto sem enviar
    Digitar No Campo Nome Sem Enviar    ${texto}

Então uma sugestão contendo "${nome_esperado}" deve aparecer
    Sugestao Deve Aparecer Com Texto    ${nome_esperado}

Então a lista de sugestões não deve aparecer
    Wait For Elements State    ${LISTA_SUGESTOES}    hidden    timeout=${TIMEOUT_PADRAO}

Quando o usuário escolhe a primeira sugestão
    Clicar Na Primeira Sugestao

Então o campo de nome do produto deve conter "${texto_esperado}"
    Campo De Nome Deve Conter    ${texto_esperado}

Então a mensagem de "tudo comprado" deve orientar o usuário
    Mensagem De Pendentes Vazios Deve Estar Visivel

Quando o usuário adiciona o produto "${nome}" de "${quantidade}" "${unidade}" com preço ${tipo} "${digitos}"
    [Documentation]    tipo é fechado ou porKgL
    Adicionar Produto Com Tipo De Preco    ${nome}    ${quantidade}    ${unidade}    ${tipo}    ${digitos}

Então o seletor de tipo de preço deve estar visível
    Seletor De Tipo De Preco Deve Estar Visivel

Então o seletor de tipo de preço deve estar escondido
    Seletor De Tipo De Preco Deve Estar Escondido

Quando o usuário seleciona a unidade "${unidade}" no formulário
    Selecionar Unidade Do Produto    ${unidade}

Então o campo de preço deve sugerir "${texto}"
    Campo De Preco Deve Ter Placeholder    ${texto}

Quando o usuário edita o preço do produto "${nome}" para "${digitos}"
    Abrir Edicao Do Item    ${nome}
    Editar Preco No Formulario De Edicao    ${nome}    ${digitos}
    Salvar Formulario De Edicao    ${nome}

Quando o usuário altera o produto "${nome}" para quantidade "${quantidade}"
    Abrir Edicao Do Item    ${nome}
    Editar Quantidade No Formulario De Edicao    ${nome}    ${quantidade}
    Salvar Formulario De Edicao    ${nome}

Então a edição do produto "${nome}" deve vir com o preço "${esperado}" e tipo "${tipo}"
    Abrir Edicao Do Item    ${nome}
    Preco Da Edicao Deve Estar Preenchido Com    ${nome}    ${esperado}
    Tipo De Preco Da Edicao Deve Estar Ativo    ${nome}    ${tipo}
    Cancelar Formulario De Edicao    ${nome}
