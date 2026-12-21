*** Settings ***
Documentation    adicionar produto, com e sem os campos opcionais (quantidade, unidade,
...    categoria e preço)
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/orcamento_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    item    adicionar


*** Test Cases ***
Cenário: Adicionar um produto informando só o nome usa os valores padrão
    [Documentation]    quantidade em branco vira 1 unidade
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Arroz" sem preencher mais nada
    Então o produto "Arroz" deve aparecer na lista de pendentes
    Então o produto "Arroz" deve mostrar o detalhe "1 unidade"

Cenário: Adicionar um produto completo, com quantidade, unidade e categoria
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Leite" com quantidade "2" unidade "L" na categoria "laticinios"
    Então o produto "Leite" deve aparecer na lista de pendentes
    Então o produto "Leite" deve mostrar o detalhe "2 litros"
    Então o produto "Leite" deve mostrar o detalhe "Laticínios e frios"

Cenário: Adicionar um produto com preço reflete no total do carrinho
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Café" com preço "1000" na categoria "mercearia"
    Então o produto "Café" deve mostrar o detalhe "R$ 10,00"
    Então o total do carrinho deve ser "R$ 10,00"

Cenário: Adicionar múltiplos produtos do mesmo corredor agrupa todos sob o mesmo cabeçalho
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Arroz" com quantidade "1" unidade "un" na categoria "mercearia"
    Quando o usuário adiciona o produto "Feijão" com quantidade "1" unidade "un" na categoria "mercearia"
    Então o produto "Arroz" deve aparecer na lista de pendentes
    Então o produto "Feijão" deve aparecer na lista de pendentes

Cenário: A mensagem de lista vazia some assim que o primeiro produto é adicionado
    Dado que o aplicativo está aberto com a lista vazia
    Então a mensagem "Nenhum item na sacola" deve aparecer
    Quando o usuário adiciona o produto "Arroz" sem preencher mais nada
    Então o produto "Arroz" deve aparecer na lista de pendentes

Cenário: A unidade vai para o plural quando a quantidade passa de 1
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário adiciona o produto "Caixa de Leite" com quantidade "3" unidade "caixa" na categoria "laticinios"
    Quando o usuário adiciona o produto "Refri" com quantidade "1" unidade "L" na categoria "mercearia"
    Quando o usuário adiciona o produto "Carne" com quantidade "5" unidade "kg" na categoria "carnes"
    Então o produto "Caixa de Leite" deve mostrar o detalhe "3 caixas"
    Então o produto "Refri" deve mostrar o detalhe "1 litro"
    Então o produto "Carne" deve mostrar o detalhe "5 kg"
