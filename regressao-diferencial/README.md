# Regressão diferencial

Roda o mesmo roteiro na versão anterior e na nova do app e compara, passo a passo, o HTML da tela, o `localStorage` e o que seria publicado no Firebase (o Firebase é trocado por um duplo falso que só registra o que recebeu).

Serve para provar que uma mudança não alterou o que já existia: listas, itens e envio ao banco da versão anterior precisam sair iguais.

## O roteiro

50 passos da lista de compras, com dados semeados no formato antigo (inclusive campos legados `precoUnitario` e `comprado`): adicionar com preço, por kg e em gramas, autocompletar, editar e cancelar, concluir e desmarcar, "não encontrado", excluir com confirmação, limpar concluídos e desfazer, orçamento, corredores, listas, pastas, compartilhar e recarregar. Ids e horários são normalizados antes de comparar.

## Como usar

```bash
pip install playwright && playwright install chromium

# a versão anterior e a nova, cada uma servida em uma porta
(cd ../../versao-anterior && python3 -m http.server 8801 &)
(cd ../../lista-de-compras && python3 -m http.server 8802 &)

python3 regressao.py antiga      # grava antiga.json
python3 regressao.py nova        # grava nova.json
python3 comparar.py              # lista as diferenças por passo
python3 e2e_tarefas.py           # fluxo completo da lista de tarefas na versão nova
```

`PORTA_ANTIGA`, `PORTA_NOVA` e `SAIDA` mudam as portas e a pasta dos resultados.

## Como ler o resultado

- Sem diferenças além do esperado: a mudança não afetou o que já existia.
- Na 1.7.0 restaram 7 diferenças aceitas: a porta no link copiado e a mensagem escondida do diálogo de renomear (a criação de lista passou a usar o diálogo próprio de "Nova lista").
- O erro de página `reading 'scope'` aparece nas duas versões: é o service worker bloqueado no teste, não regressão.

## Como saber que o teste enxerga regressão

Em 21/12/2026 a 1.7.0 foi alterada de propósito para gravar `prazo: null` em todo item de compras. O comparador acusou 66 diferenças, todas nos dados salvos. Depois a alteração foi desfeita.
