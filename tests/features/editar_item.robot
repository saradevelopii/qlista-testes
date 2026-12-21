*** Settings ***
Documentation    editar nome e quantidade de um item. cobre também o bug do clique duplo (a
...    edição tinha que fechar no primeiro Salvar)
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    item    editar


*** Test Cases ***
Cenário: Editar o nome de um produto atualiza a lista imediatamente
    [Documentation]    regressão do clique duplo: um clique em Salvar já fecha a edição
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário edita o produto "Arroz" para se chamar "Arroz Integral"
    Então o produto "Arroz Integral" deve aparecer na lista de pendentes
    Então o produto "Arroz" não deve mais existir na lista

Cenário: Editar a quantidade de um produto atualiza o detalhe exibido
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Feijão" já foi adicionado à lista
    Quando o usuário edita a quantidade do produto "Feijão" para "3"
    Então o produto "Feijão" deve mostrar o detalhe "3 unidades"

Cenário: Cancelar a edição não altera o produto
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Café" já foi adicionado à lista
    Quando o usuário abre a edição do produto "Café"
    Quando o usuário digita "Café Descafeinado" no campo de nome da edição do produto "Café"
    Quando o usuário cancela a edição do produto "Café"
    Então o produto "Café" deve aparecer na lista de pendentes
    Então o produto "Café Descafeinado" não deve mais existir na lista
