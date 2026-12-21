*** Settings ***
Documentation    tela de corredores: só corredor personalizado pode ser renomeado ou excluído
...    (os fixos não) e a reordenação por arrasto
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/corredor_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    corredores


*** Test Cases ***
Cenário: Criar um corredor personalizado o adiciona ao final da lista
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário cria o corredor "Açougue do Bairro"
    Então o corredor "Açougue do Bairro" deve aparecer na lista de corredores

Cenário: Corredor personalizado ganha ações de renomear e excluir
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário cria o corredor "Açougue do Bairro"
    Então o corredor "Açougue do Bairro" deve ter as ações de renomear e excluir

Cenário: Corredores fixos do sistema não têm ações de renomear ou excluir
    [Documentation]    os corredores fixos são padrão do sistema, o usuário não edita
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Então o corredor fixo "Hortifrúti" não deve ter ações de renomear ou excluir
    Então o corredor fixo "Padaria" não deve ter ações de renomear ou excluir

Cenário: Renomear um corredor personalizado atualiza o nome exibido
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário cria o corredor "Açougue do Bairro"
    Quando o usuário clica em renomear o corredor "Açougue do Bairro"
    Quando o usuário digita "Açougue Premium" como novo nome e salva
    Então o corredor "Açougue Premium" deve aparecer na lista de corredores
    Então o corredor "Açougue do Bairro" não deve mais aparecer na lista de corredores

Cenário: Excluir um corredor personalizado exige confirmação
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário cria o corredor "Açougue do Bairro"
    Quando o usuário tenta excluir o corredor "Açougue do Bairro"
    Então o diálogo de confirmação deve mencionar o corredor "Açougue do Bairro"
    Quando o usuário confirma a exclusão
    Então o corredor "Açougue do Bairro" não deve mais aparecer na lista de corredores

Cenário: Cancelar a exclusão mantém o corredor personalizado
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário cria o corredor "Açougue do Bairro"
    Quando o usuário tenta excluir o corredor "Açougue do Bairro"
    Quando o usuário cancela a exclusão
    Então o corredor "Açougue do Bairro" deve aparecer na lista de corredores

Cenário: Arrastar um corredor para outra posição reordena a lista
    [Documentation]    o arrasto é o teste mais sensível a timing (ver
    ...    corredores_page.resource). se ficar instável no CI, aumentar os steps do
    ...    mouse
    [Tags]    regressao    corredores    arrastar    fragil
    Dado que o aplicativo está aberto com a lista vazia
    Quando o usuário navega para a tela de Corredores
    Quando o usuário arrasta o corredor "Padaria" para a posição do corredor "Hortifrúti"
    Então a ordem dos corredores deve ser    Padaria    Hortifrúti
