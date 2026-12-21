/*! Qlista | Copyright (c) 2026 Sara Brito. Todos os direitos reservados. */
// item "não encontrado" e data de conclusão: dados antigos continuam valendo, a ordem no
// corredor, o desfazer e a ordem dos concluídos

import test, { after } from 'node:test';
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';
import { join } from 'node:path';

var memoria = {
  'sacola:pastas': JSON.stringify([{ id: 'p0', nome: 'Pasta', criadoEm: 1 }]),
  'sacola:listas': JSON.stringify([{ id: 'l0', nome: 'Compras', pastaId: 'p0', criadoEm: 1 }])
};
globalThis.localStorage = {
  getItem: function (k) { return k in memoria ? memoria[k] : null; },
  setItem: function (k, v) { memoria[k] = String(v); },
  removeItem: function (k) { delete memoria[k]; }
};

var APP_DIR = process.env.APP_DIR || join(process.cwd(), '..', 'lista-de-compras');
var carregar = function (arquivo) { return import(pathToFileURL(join(APP_DIR, arquivo)).href); };
var modelos = await carregar('js/modelos.js');
var categorias = await carregar('js/categorias.js');
var datas = await carregar('js/datas.js');
var lojaMod = await carregar('js/loja.js');
var loja = lojaMod.loja;

after(function () { setImmediate(function () { process.exit(0); }); });

var base = function (extra) {
  return Object.assign({ id: 'a', nome: 'Iogurte', quantidade: 1, unidade: 'un', categoriaChave: 'outros', precoInput: null, feito: false, criadoEm: 10 }, extra);
};

test('item salvo antes da 1.6 continua válido, sem as duas marcas', function () {
  var item = modelos.normalizarItemBruto(base());
  assert.equal(item.concluidoEm, null);
  assert.equal(item.naoEncontradoEm, null);
});

test('as marcas só valem no estado certo e lixo vira null', function () {
  var pendente = modelos.normalizarItemBruto(base({ naoEncontradoEm: 500, concluidoEm: 600 }));
  assert.equal(pendente.naoEncontradoEm, 500);
  assert.equal(pendente.concluidoEm, null);

  var concluido = modelos.normalizarItemBruto(base({ feito: true, naoEncontradoEm: 500, concluidoEm: 600 }));
  assert.equal(concluido.naoEncontradoEm, null);
  assert.equal(concluido.concluidoEm, 600);

  var lixo = modelos.normalizarItemBruto(base({ naoEncontradoEm: 'ontem', concluidoEm: -3 }));
  assert.equal(lixo.naoEncontradoEm, null);
  assert.equal(lixo.concluidoEm, null);
});

test('as marcas vão e voltam pelo formato remoto', function () {
  var item = modelos.normalizarItemBruto(base({ naoEncontradoEm: 777 }));
  var remoto = modelos.itemParaRemoto(item, 'Outros');
  assert.equal(remoto.naoEncontradoEm, 777);
  assert.equal(modelos.normalizarItemBruto(remoto).naoEncontradoEm, 777);
});

test('ordenar por corredor ignora a marca: a posição vem só da criação', function () {
  var itens = [
    modelos.normalizarItemBruto(base({ id: 'x', nome: 'Iogurte', criadoEm: 10, naoEncontradoEm: 900 })),
    modelos.normalizarItemBruto(base({ id: 'y', nome: 'Leite', criadoEm: 20 })),
    modelos.normalizarItemBruto(base({ id: 'w', nome: 'Pão', categoriaChave: 'padaria', criadoEm: 5 }))
  ];
  var ordem = categorias.ordenarPorCorredor(itens, ['outros', 'padaria']).map(function (i) { return i.nome; });
  assert.deepEqual(ordem, ['Iogurte', 'Leite', 'Pão']);
});

test('rótulo do dia: hoje, ontem, data curta e data com ano', function () {
  var agora = new Date(2026, 11, 21, 15, 0).getTime();
  assert.equal(datas.rotuloDoDia(new Date(2026, 11, 21, 1, 0).getTime(), agora), 'hoje');
  assert.equal(datas.rotuloDoDia(new Date(2026, 11, 20, 23, 59).getTime(), agora), 'ontem');
  assert.equal(datas.rotuloDoDia(new Date(2026, 11, 18, 10, 0).getTime(), agora), '18 de dez');
  assert.equal(datas.rotuloDoDia(new Date(2025, 11, 18, 10, 0).getTime(), agora), '18 de dez de 2025');
  assert.equal(datas.rotuloDoDia(agora + 3 * 86400000, agora), 'hoje');
  assert.equal(datas.primeiraMaiuscula('ontem'), 'Ontem');
});

function nomesPendentes() { return loja.itensPendentesOrdenados().map(function (i) { return i.nome; }); }
function idDe(nome) { return loja.obterEstado().itens.filter(function (i) { return i.nome === nome; })[0].id; }

function nomesNaoEncontrados() { return loja.itensNaoEncontrados().map(function (i) { return i.nome; }); }

test('loja: marcar mantém pendente, junta na lista de não encontrados e o desfazer restaura', function () {
  ['Iogurte', 'Leite', 'Queijo'].forEach(function (nome) { loja.adicionarItem({ nome: nome, categoriaChave: 'outros' }); });
  assert.deepEqual(nomesPendentes(), ['Iogurte', 'Leite', 'Queijo']);
  assert.deepEqual(nomesNaoEncontrados(), []);

  loja.marcarNaoEncontrado(idDe('Iogurte'));
  assert.deepEqual(nomesNaoEncontrados(), ['Iogurte']);
  assert.equal(loja.quantidadeNaoEncontrados(), 1);
  assert.equal(loja.obterEstado().itens.filter(function (i) { return i.nome === 'Iogurte'; })[0].feito, false);

  loja.desfazerAcao();
  assert.deepEqual(nomesNaoEncontrados(), []);
  assert.equal(loja.quantidadeNaoEncontrados(), 0);
  assert.deepEqual(nomesPendentes(), ['Iogurte', 'Leite', 'Queijo']);
});

test('loja: os não encontrados ficam na ordem em que foram marcados', function () {
  var relogio = Date.now;
  Date.now = function () { return 5000; };
  loja.marcarNaoEncontrado(idDe('Queijo'));
  Date.now = function () { return 6000; };
  loja.marcarNaoEncontrado(idDe('Iogurte'));
  Date.now = relogio;
  assert.deepEqual(nomesNaoEncontrados(), ['Queijo', 'Iogurte']);
  loja.limparNaoEncontrado(idDe('Queijo'));
  loja.limparNaoEncontrado(idDe('Iogurte'));
});

test('loja: tirar a marca sem concluir devolve o item à posição de antes no corredor', function () {
  loja.marcarNaoEncontrado(idDe('Iogurte'));
  loja.adicionarItem({ nome: 'Requeijão', categoriaChave: 'outros' });
  loja.limparNaoEncontrado(idDe('Iogurte'));
  var iogurte = loja.obterEstado().itens.filter(function (i) { return i.nome === 'Iogurte'; })[0];
  assert.equal(iogurte.naoEncontradoEm, null);
  assert.equal(iogurte.feito, false);
  assert.deepEqual(nomesPendentes(), ['Iogurte', 'Leite', 'Queijo', 'Requeijão']);
});

test('loja: marcar duas vezes ou marcar concluído não faz nada', function () {
  loja.marcarNaoEncontrado(idDe('Leite'));
  var antes = loja.obterEstado().itens.filter(function (i) { return i.nome === 'Leite'; })[0].naoEncontradoEm;
  loja.marcarNaoEncontrado(idDe('Leite'));
  assert.equal(loja.obterEstado().itens.filter(function (i) { return i.nome === 'Leite'; })[0].naoEncontradoEm, antes);

  loja.alternarItem(idDe('Queijo'));
  loja.marcarNaoEncontrado(idDe('Queijo'));
  assert.equal(loja.obterEstado().itens.filter(function (i) { return i.nome === 'Queijo'; })[0].naoEncontradoEm, null);
});

test('loja: concluir um não encontrado tira a marca e guarda a data; desmarcar apaga a data', function () {
  loja.alternarItem(idDe('Leite'));
  var leite = loja.obterEstado().itens.filter(function (i) { return i.nome === 'Leite'; })[0];
  assert.equal(leite.feito, true);
  assert.equal(leite.naoEncontradoEm, null);
  assert.ok(leite.concluidoEm > 0);

  loja.alternarItem(idDe('Leite'));
  leite = loja.obterEstado().itens.filter(function (i) { return i.nome === 'Leite'; })[0];
  assert.equal(leite.feito, false);
  assert.equal(leite.concluidoEm, null);
});

test('loja: concluídos mais recentes primeiro e os sem data por último', async function () {
  // cenário montado no armazenamento e lido por uma instância nova da loja
  memoria['sacola:itens:l0'] = JSON.stringify([
    base({ id: 'a', nome: 'Antigo sem data', feito: true, criadoEm: 5 }),
    base({ id: 'b', nome: 'Ontem', feito: true, criadoEm: 6, concluidoEm: 2000 }),
    base({ id: 'c', nome: 'Hoje', feito: true, criadoEm: 7, concluidoEm: 3000 })
  ]);
  var nova = (await import(pathToFileURL(join(APP_DIR, 'js/loja.js')).href + '?nova')).loja;
  assert.deepEqual(nova.itensConcluidos().map(function (i) { return i.nome; }), ['Hoje', 'Ontem', 'Antigo sem data']);
});
