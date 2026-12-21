*** Comments ***
steps da tela de corredores, incluindo a regra de que só corredor personalizado pode ser
renomeado ou excluído


*** Settings ***
Library    Collections
Resource    ../pages/corredores_page.resource
Resource    ../pages/dialogo_page.resource
Resource    ../resources/variaveis.resource
Resource    dialogo_steps.resource


*** Keywords ***
Quando o usuário cria o corredor "${nome_corredor}"
    Criar Novo Corredor    ${nome_corredor}

Então o corredor "${nome_corredor}" deve aparecer na lista de corredores
    Corredor Deve Aparecer Na Lista    ${nome_corredor}

Então o corredor "${nome_corredor}" não deve mais aparecer na lista de corredores
    Corredor Nao Deve Aparecer Na Lista    ${nome_corredor}

Então o corredor "${nome_corredor}" deve ter as ações de renomear e excluir
    Corredor Deve Ter Acoes De Renomear E Excluir    ${nome_corredor}

Então o corredor fixo "${nome_corredor}" não deve ter ações de renomear ou excluir
    [Documentation]    corredores fixos (Hortifrúti, Padaria etc.) são do sistema, não do
    ...    usuário
    Corredor Nao Deve Ter Acoes De Renomear E Excluir    ${nome_corredor}

Quando o usuário clica em renomear o corredor "${nome_corredor}"
    Clicar Em Renomear Corredor    ${nome_corredor}

Quando o usuário tenta excluir o corredor "${nome_corredor}"
    Clicar Em Excluir Corredor    ${nome_corredor}

Então o diálogo de confirmação deve mencionar o corredor "${nome_corredor}"
    Dialogo De Confirmacao Deve Estar Visivel Com Texto    ${nome_corredor}

Quando o usuário arrasta o corredor "${origem}" para a posição do corredor "${destino}"
    Arrastar Corredor Para Posicao    ${origem}    ${destino}

Então a ordem dos corredores deve ser
    [Documentation]    recebe os nomes esperados em ordem, ex: ... deve ser    Padaria
    ...    Hortifrúti. compara só os primeiros N, não precisa listar todos
    [Arguments]    @{ordem_esperada}
    ${ordem_atual}=    Obter Ordem Atual Dos Corredores
    ${quantidade_esperada}=    Get Length    ${ordem_esperada}
    FOR    ${indice}    IN RANGE    ${quantidade_esperada}
        ${nome_atual}=    Get From List    ${ordem_atual}    ${indice}
        ${nome_esperado}=    Get From List    ${ordem_esperada}    ${indice}
        Should Be Equal As Strings    ${nome_atual}    ${nome_esperado}
        ...    msg=Posição ${indice}: esperado "${nome_esperado}", obtido "${nome_atual}"
    END
