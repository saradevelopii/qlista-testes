# Histórico de ajustes da suíte

## Unidades cm e m (1.7.2)

- Testes unitários do preço por metro, dos nomes por extenso e da regressão das unidades antigas em `unit/comprimento.test.mjs`.
- A regressão diferencial contra a 1.7.1 mostrou só as diferenças esperadas: as duas opções novas no seletor e o número da versão.

## Enfeite de fim de ano (1.7.1)

- Testes unitários do período do enfeite (24 a 31 de dezembro) em `unit/natal.test.mjs`.
- A regressão diferencial foi rodada com o relógio fixo dentro e fora do período, para provar que o enfeite só muda a aparência. `regressao.py` aceita a variável `RELOGIO_FIXO`.

## Alinhamento com a 1.7.0

- Locators da navegação antiga ("Minhas Listas") trocados pelos das abas de listas e pastas.
- Novos cenários: tipo de lista (compras ou tarefas), tarefas com prazo, "não encontrado" e concluídos por dia.
- Cenários de edição passaram a achar a linha pelo formulário aberto (`li.item--edicao`): com o formulário aberto, o nome do item deixa de existir como texto e o locator por nome não encontra a linha.
- Teste unitário passou a ler a pasta da versão anterior de `APP_ANTIGO`, sem caminho fixo.
- Adicionados os testes unitários de tarefas e a regressão diferencial entre a 1.6.1 e a 1.7.0.
