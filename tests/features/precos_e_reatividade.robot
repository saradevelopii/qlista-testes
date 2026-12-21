*** Settings ***
Documentation    preço fechado x por kg/L e total e saldo atualizando na hora ao adicionar,
...    editar e excluir. os valores digitados são em centavos (850 vira R$ 8,50)
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/orcamento_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    preco    calculo


*** Test Cases ***
Cenário: Unidade sem medida não oferece tipo de preço e multiplica pela quantidade
    Dado que o aplicativo está aberto com a lista vazia
    Então o seletor de tipo de preço deve estar escondido
    Então o campo de preço deve sugerir "Preço un."
    Quando o usuário adiciona o produto "Coca-Cola" de "3" "un" com preço fechado "1000"
    Então o total do carrinho deve ser "R$ 30,00"

Cenário: Escolher g, ml, kg ou L mostra o seletor e muda a dica do campo
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário seleciona a unidade "g" no formulário
    Então o seletor de tipo de preço deve estar visível
    Então o campo de preço deve sugerir "Preço da embalagem"
    Quando o usuário seleciona a unidade "un" no formulário
    Então o seletor de tipo de preço deve estar escondido

Cenário: Preço fechado em gramas usa o valor digitado como total
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Presunto" de "170" "g" com preço fechado "850"
    Então o produto "Presunto" deve mostrar o detalhe "R$ 8,50"
    Então o total do carrinho deve ser "R$ 8,50"

Cenário: Preço fechado em litros usa o valor digitado como total
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Coca 2L" de "2" "L" com preço fechado "1000"
    Então o total do carrinho deve ser "R$ 10,00"

Cenário: Preço por kg converte gramas e calcula proporcionalmente
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Queijo" de "400" "g" com preço porKgL "5000"
    Então o produto "Queijo" deve mostrar o detalhe "R$ 20,00"
    Então o total do carrinho deve ser "R$ 20,00"

Cenário: Editar a quantidade recalcula o total e o saldo na hora
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário define o orçamento como "10000"
    Quando o usuário adiciona o produto "Queijo" de "400" "g" com preço porKgL "5000"
    Então o saldo exibido deve ser "R$ 80,00"
    Quando o usuário altera o produto "Queijo" para quantidade "600"
    Então o total do carrinho deve ser "R$ 30,00"
    Então o saldo exibido deve ser "R$ 70,00"

Cenário: Editar o preço recalcula o total
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Queijo" de "400" "g" com preço porKgL "5000"
    Quando o usuário edita o preço do produto "Queijo" para "6000"
    Então o total do carrinho deve ser "R$ 24,00"

Cenário: Ao editar, o preço e o tipo digitados voltam exatamente como estavam
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Queijo" de "400" "g" com preço porKgL "5000"
    Então a edição do produto "Queijo" deve vir com o preço "50,00" e tipo "porKgL"

Cenário: Excluir um produto devolve o valor ao saldo
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário define o orçamento como "10000"
    Quando o usuário adiciona o produto "Presunto" de "170" "g" com preço fechado "850"
    Então o saldo exibido deve ser "R$ 91,50"
    Quando o usuário tenta excluir o produto "Presunto"
    Quando o usuário confirma a exclusão
    Então o total do carrinho deve ser "R$ 0,00"
    Então o saldo exibido deve ser "R$ 100,00"
