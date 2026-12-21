# Qlista: testes automatizados

[![Validação da suíte](https://github.com/saradevelopii/qlista-testes/actions/workflows/validacao.yml/badge.svg)](https://github.com/saradevelopii/qlista-testes/actions/workflows/validacao.yml)

Testes de regressão do Qlista em Robot Framework com Browser Library (Playwright), cenários em Gherkin (português) e Page Object. Mais testes unitários em Node (cálculo, dados, tarefas) e uma regressão diferencial que compara a versão nova com a anterior.

> Projeto autoral. Todos os direitos reservados, veja [LICENSE](LICENSE).

## Resultado da última execução

Suíte de interface em Robot Framework:

![80 testes, 80 passaram](docs/resultado-robot.png)

Testes unitários em Node (os 2 pulados são os comparativos com a versão anterior, que dependem de `APP_ANTIGO`):

![41 passaram, 2 pulados, 0 falhas](docs/resultado-unitarios.png)

## Estrutura

```
tests/
  features/    cenários em Gherkin
  keywords/    steps (Dado, Quando, Então) ligando os cenários aos page objects
  pages/       page objects: locators e ações de baixo nível
  resources/   variáveis e hooks de setup e teardown
unit/          testes unitários de cálculo, regras de dados, importação de listas e tarefas (Node)
regressao-diferencial/   roteiro que roda na versão anterior e na nova e compara tela, dados salvos e envio ao banco (Python + Playwright)
```

| Feature | Cobre |
| --- | --- |
| `adicionar_item` | adicionar produto simples, completo, com preço e plural das unidades |
| `editar_item` | editar nome e quantidade, cancelar edição |
| `marcar_excluir_e_desfazer` | marcar comprado, excluir, limpar concluídos, desfazer |
| `orcamento_e_saldo` | orçamento, saldo e alertas, com a regressão do saldo preso na tela |
| `precos_e_reatividade` | preço fechado x por kg/L, total e saldo ao adicionar, editar e excluir |
| `corredores` | corredor personalizado (criar, renomear, excluir), arrasto e regra dos fixos |
| `compartilhar_e_menu_institucional` | menu de compartilhar e modal Sobre |
| `estado_vazio_e_autocomplete` | mensagens de lista vazia e autocompletar por histórico |
| `multiplas_listas` | abas de listas na pasta ativa: criar, alternar, renomear, excluir (a última não pode) e isolamento de itens |
| `nao_encontrado` | lupa com X, seção no fim da lista, contador do topo (singular e plural), foco ao tocar, volta ao corredor e concluir de dentro da seção |
| `concluidos_por_dia` | concluídos agrupados sob o cabeçalho do dia |
| `tipo_de_lista` | diálogo Nova lista (Compras por padrão, nome sugerido, aviso do Tarefas), marca só na aba de tarefas e a lista de compras intacta ao alternar |
| `tarefas` | tela de tarefas sem painel, Corredores e Compartilhar; prazo (sem prazo, hoje, amanhã, data), grupos, atrasadas, concluir com desfazer, concluídas por dia, editar prazo, excluir e persistência |

## Status

Suíte alinhada à versão 1.7.0 do Qlista (abas de listas e pastas, "não encontrado", concluídos por dia e listas de tarefas). O histórico de ajustes está no [CHANGELOG.md](CHANGELOG.md).

## Sobre o app testado

O código do Qlista é privado. Os testes de interface rodam contra qualquer endereço onde o app esteja servido (`BASE_URL`); para ver o app funcionando, use a [demonstração pública](https://qlista-demo.pages.dev/). Os cenários foram escritos para a versão completa do app, e a demonstração pode ter diferenças (por exemplo, a faixa "Demo").

## Instalação

```bash
pip install -r requirements.txt
rfbrowser init
```

## Configuração

Em `tests/resources/variaveis.resource`, ajuste `${BASE_URL}` para o app local (`npm start` na pasta do app) ou para a versão publicada.

## Execução

```bash
robot --dryrun --outputdir resultados tests/                 # só valida a sintaxe
robot --outputdir resultados tests/                          # suíte inteira
robot --outputdir resultados tests/features/precos_e_reatividade.robot
robot --outputdir resultados --include orcamento tests/      # por tag
robot --outputdir resultados --variable MODO_HEADLESS:False tests/   # com navegador visível
```

O relatório fica em `resultados/report.html` e o passo a passo, com print nas falhas, em `resultados/log.html`.

Testes unitários (Node 18 ou mais novo, sem dependências):

```bash
APP_DIR=../lista-de-compras node --test unit/*.test.mjs
```

Dois testes comparam a versão nova com a anterior e só rodam se `APP_ANTIGO` apontar para uma cópia da 1.6.1; sem ela, ficam como pulados:

```bash
APP_DIR=../lista-de-compras APP_ANTIGO=../qlista-1.6.1 node --test unit/*.test.mjs
```

## Regressão diferencial

Antes de publicar uma versão, `regressao-diferencial/` roda o mesmo roteiro de 50 passos da lista de compras na versão anterior e na nova, com dados salvos no formato antigo, e compara o HTML da tela, o `localStorage` e o que seria enviado ao Firebase. Diferença inesperada é regressão. Detalhes em [regressao-diferencial/README.md](regressao-diferencial/README.md).

## Decisões

- **Browser Library em vez de SeleniumLibrary**: o app tem bastante estado assíncrono (service worker, Firebase, animações do SortableJS) e a auto-espera do Playwright lida melhor com isso, além de simular melhor os eventos de mouse usados no arrastar e soltar.
- **Sem "E" nos cenários**: cada linha repete o verbo (`Quando`, `Então`), assim a suíte roda em qualquer versão do Robot sem depender do suporte a `Language: pt`.
- **Tarefa atrasada vem do estado do app**: o campo de data não aceita dia passado, então o cenário cria a tarefa vencida pela própria camada de estado do app (`loja.adicionarTarefa`), em vez de depender de relógio falso.
- **Isolamento**: o app guarda tudo no `localStorage`, então cada teste abre um contexto novo do Playwright, equivalente a uma aba anônima.
- **Arrasto é o teste mais frágil**: o SortableJS precisa de eventos de mousemove no caminho, por isso `Arrastar Corredor Para Posicao` move o mouse em passos. Em CI lento pode ser preciso aumentar os `steps`.

## Fora do escopo

- sincronização real com o Firebase (precisa de credenciais e rede);
- o conteúdo que vai pro clipboard ou pro WhatsApp: só se verifica a ação na interface;
- notificações de prazo (ainda não existem: o prazo só aparece na lista);
- ciclo de vida do service worker e da atualização automática, que pede dois deploys diferentes e é mais um teste de infraestrutura.
