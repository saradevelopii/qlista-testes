*** Settings ***
Documentation    lista de tarefas (versão 1.7.0): prazo opcional, grupos por prazo, concluir com
...    desfazer, concluídas por dia e o que não existe nesse tipo de lista
Resource    ../resources/hooks.resource
Resource    ../keywords/navegacao_steps.resource
Resource    ../keywords/item_steps.resource
Resource    ../keywords/lista_steps.resource
Resource    ../keywords/tarefa_steps.resource
Resource    ../keywords/dialogo_steps.resource
Suite Setup    Configuracao Da Suite
Suite Teardown    Encerramento Da Suite
Test Setup    Configuracao De Cada Teste
Test Teardown    Encerramento De Cada Teste
Test Tags    regressao    tarefas


*** Test Cases ***
Cenário: A tela de tarefas esconde o que só faz sentido em compras
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Então o painel de orçamento não deve estar visível
    Então o botão de corredores não deve estar visível
    Então o botão de compartilhar não deve estar visível
    Então o formulário de tarefa deve estar visível
    Então o formulário de adicionar produto não deve estar visível

Cenário: Lista de tarefas vazia orienta a primeira tarefa
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Então a contagem deve ser "Nenhuma tarefa ainda"
    Então a mensagem de lista de tarefas vazia deve orientar o usuário

Cenário: Adicionar uma tarefa sem prazo
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Organizar o armário" sem prazo
    Então a tarefa "Organizar o armário" deve estar no grupo "Sem prazo"
    Então a contagem deve ser "1 tarefa para fazer"
    Então a tarefa "Organizar o armário" não deve ter botão de não encontrado

Cenário: Os prazos agrupam as tarefas em atrasadas, hoje, amanhã, próximos dias e sem prazo
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Dado que existe a tarefa "Renovar documento" que venceu há 2 dias
    Quando o usuário adiciona a tarefa "Ligar para o encanador" para hoje
    Quando o usuário adiciona a tarefa "Trocar a lâmpada" para amanhã
    Quando o usuário adiciona a tarefa "Comprar presente" para daqui a 5 dias
    Quando o usuário adiciona a tarefa "Organizar o armário" sem prazo
    Então os grupos de tarefas devem ser "Atrasadas, Hoje, Amanhã, Próximos dias, Sem prazo"
    Então a tarefa "Renovar documento" deve estar no grupo "Atrasadas"
    Então a tarefa "Ligar para o encanador" deve estar no grupo "Hoje"
    Então a tarefa "Trocar a lâmpada" deve estar no grupo "Amanhã"
    Então a tarefa "Comprar presente" deve estar no grupo "Próximos dias"
    Então a tarefa "Organizar o armário" deve estar no grupo "Sem prazo"
    Então a contagem deve ser "5 tarefas para fazer"

Cenário: Tarefa atrasada mostra há quantos dias venceu
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Dado que existe a tarefa "Renovar documento" que venceu há 2 dias
    Então a tarefa "Renovar documento" deve mostrar "Venceu há 2 dias"

Cenário: O campo de data só aparece em Escolher data e não aceita dias passados
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário seleciona o prazo "data" no formulário de tarefa
    Então o campo de data deve estar visível e não aceitar dias passados

Cenário: A dica de que o prazo não envia aviso aparece quando há prazo
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Então a dica de que o prazo não envia aviso deve estar escondida
    Quando o usuário seleciona o prazo "hoje" no formulário de tarefa
    Então a dica de que o prazo não envia aviso deve estar visível
    Quando o usuário seleciona o prazo "sem" no formulário de tarefa
    Então a dica de que o prazo não envia aviso deve estar escondida

Cenário: Concluir uma tarefa oferece desfazer
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Ligar para o encanador" para hoje
    Quando o usuário conclui a tarefa "Ligar para o encanador"
    Então o aviso "Tarefa concluída" com desfazer deve aparecer
    Então a tarefa "Ligar para o encanador" não deve mais existir na lista
    Quando o usuário clica em desfazer
    Então a tarefa "Ligar para o encanador" deve estar no grupo "Hoje"

Cenário: Tarefas concluídas ficam agrupadas por dia
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Ligar para o encanador" para hoje
    Quando o usuário conclui a tarefa "Ligar para o encanador"
    Quando o usuário expande a seção de concluídos
    Então a seção de concluídas deve mostrar "Concluídas (1)"
    Então os dias dos concluídos devem ser "Hoje"

Cenário: Editar o prazo muda a tarefa de grupo
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Organizar o armário" sem prazo
    Quando o usuário edita a tarefa "Organizar o armário" para o prazo "amanha"
    Então a tarefa "Organizar o armário" deve estar no grupo "Amanhã"

Cenário: Excluir uma tarefa pede confirmação
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Organizar o armário" sem prazo
    Quando o usuário exclui a tarefa "Organizar o armário"
    Então a tarefa "Organizar o armário" não deve mais existir na lista

Cenário: As tarefas continuam salvas depois de recarregar
    Dado que o aplicativo está aberto com a lista vazia
    Dado que existe uma lista de tarefas chamada "Casa" aberta
    Quando o usuário adiciona a tarefa "Ligar para o encanador" para hoje
    Quando o usuário recarrega o aplicativo
    Então a lista ativa deve ser "Casa"
    Então a tarefa "Ligar para o encanador" deve estar no grupo "Hoje"
