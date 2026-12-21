*** Settings ***
Documentation    marcar como comprado, excluir com confirmação, limpar concluídos e desfazer
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    item    concluidos    desfazer


*** Test Cases ***
Cenário: Marcar um produto como comprado o move visualmente para concluídos
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário marca o produto "Arroz" como comprado
    Então o produto "Arroz" deve estar marcado como comprado

Cenário: Excluir um produto exige confirmação antes de remover de vez
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário tenta excluir o produto "Arroz"
    Então o diálogo de confirmação deve mencionar o produto "Arroz"
    Quando o usuário confirma a exclusão
    Então o produto "Arroz" não deve mais existir na lista

Cenário: Cancelar a exclusão mantém o produto na lista
    Dado que o aplicativo está aberto com a lista vazia
    Dado que o produto "Arroz" já foi adicionado à lista
    Quando o usuário tenta excluir o produto "Arroz"
    Quando o usuário cancela a exclusão
    Então o produto "Arroz" deve aparecer na lista de pendentes

Cenário: Limpar concluídos remove todos os itens comprados de uma vez
    Dado que o aplicativo está aberto com a lista vazia
    Dado que os produtos "Arroz" e "Feijão" foram adicionados e marcados como comprados
    Quando o usuário expande a seção de concluídos
    Quando o usuário limpa os itens concluídos
    Então um aviso de itens removidos deve aparecer
    Então o produto "Arroz" não deve mais existir na lista
    Então o produto "Feijão" não deve mais existir na lista

Cenário: Desfazer a limpeza restaura os itens exatamente como estavam
    [Documentation]    o desfazer restaura tudo como estava antes da limpeza: os itens voltam
    ...    comprados, na seção de concluídos
    Dado que o aplicativo está aberto com a lista vazia
    Dado que os produtos "Arroz" e "Feijão" foram adicionados e marcados como comprados
    Quando o usuário expande a seção de concluídos
    Quando o usuário limpa os itens concluídos
    Quando o usuário clica em desfazer
    Então o produto "Arroz" deve estar marcado como comprado
    Então o produto "Feijão" deve estar marcado como comprado
