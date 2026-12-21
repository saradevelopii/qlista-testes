/*! Qlista | testes da 1.7: tarefas, tipo de lista e garantia de que as listas de compras não mudam */
import test, { after } from 'node:test';
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';
import { join } from 'node:path';

var memoria = {
  'sacola:pastas': JSON.stringify([{ id: 'p0', nome: 'Pasta', criadoEm: 1 }]),
  'sacola:pasta-ativa': 'p0',
  'sacola:listas': JSON.stringify([
    { id: 'lc', nome: 'Compras', pastaId: 'p0', criadoEm: 1 },
    { id: 'lt', nome: 'Tarefas', pastaId: 'p0', criadoEm: 2, tipo: 'tarefas' }
  ]),
  'sacola:lista-ativa': 'lc'
};
globalThis.localStorage = {
  getItem: function (k) { return k in memoria ? memoria[k] : null; },
  setItem: function (k, v) { memoria[k] = String(v); },
  removeItem: function (k) { delete memoria[k]; }
};

var APP_DIR = process.env.APP_DIR || join(process.cwd(), '..', 'lista-de-compras');
// pasta de uma cópia da versão anterior (1.6.1); sem ela, só os testes comparativos são pulados
var APP_ANTIGO = process.env.APP_ANTIGO || '';
var carregar = function (dir, arquivo) { return import(pathToFileURL(join(dir, arquivo)).href); };
var nova = {
  modelos: await carregar(APP_DIR, 'js/modelos.js'),
  calculo: await carregar(APP_DIR, 'js/calculo.js'),
  categorias: await carregar(APP_DIR, 'js/categorias.js'),
  historico: await carregar(APP_DIR, 'js/historico.js'),
  compartilhar: await carregar(APP_DIR, 'js/compartilhar.js')
};
var tarefas = await carregar(APP_DIR, 'js/tarefas.js');
var lojaMod = await carregar(APP_DIR, 'js/loja.js');
var loja = lojaMod.loja;
var temAntigo = Boolean(APP_ANTIGO);
var antiga = {};
try {
  if (!APP_ANTIGO) throw new Error('sem versão anterior');
  antiga = {
    modelos: await carregar(APP_ANTIGO, 'js/modelos.js'),
    calculo: await carregar(APP_ANTIGO, 'js/calculo.js'),
    categorias: await carregar(APP_ANTIGO, 'js/categorias.js'),
    historico: await carregar(APP_ANTIGO, 'js/historico.js'),
    compartilhar: await carregar(APP_ANTIGO, 'js/compartilhar.js')
  };
} catch (erro) { temAntigo = false; }

after(function () { setImmediate(function () { process.exit(0); }); });

// --- prazo e datas ---

test('normalizarPrazo aceita só data real no formato AAAA-MM-DD', function () {
  var n = nova.modelos.normalizarPrazo;
  assert.equal(n('2026-12-21'), '2026-12-21');
  assert.equal(n('2028-02-29'), '2028-02-29');
  ['2026-02-30', '2026-13-01', '2026-00-10', '21/12/2026', '2026-1-1', '', null, undefined, 20261221, {}].forEach(function (v) {
    assert.equal(n(v), null, String(v));
  });
});

test('somarDias, diasEntre e hojeISO atravessam mês, ano e bissexto', function () {
  assert.equal(tarefas.somarDias('2026-12-31', 1), '2027-01-01');
  assert.equal(tarefas.somarDias('2028-02-28', 1), '2028-02-29');
  assert.equal(tarefas.somarDias('2027-03-01', -1), '2027-02-28');
  assert.equal(tarefas.diasEntre('2026-12-19', '2026-12-21'), 2);
  assert.equal(tarefas.diasEntre('2026-12-21', '2026-12-19'), -2);
  assert.equal(tarefas.diasEntre('2026-10-17', '2026-11-08'), 22); // atravessa mudança de horário de verão
  assert.equal(tarefas.hojeISO(new Date(2026, 11, 21, 23, 59, 59).getTime()), '2026-12-21');
  assert.equal(tarefas.hojeISO(new Date(2026, 11, 22, 0, 0, 1).getTime()), '2026-12-22');
});

test('grupos por prazo e rótulos de apoio', function () {
  var hoje = '2026-12-21';
  var g = tarefas.grupoDoPrazo;
  assert.equal(g(null, hoje), 'sem');
  assert.equal(g('2026-12-20', hoje), 'atrasadas');
  assert.equal(g('2026-12-21', hoje), 'hoje');
  assert.equal(g('2026-12-22', hoje), 'amanha');
  assert.equal(g('2026-12-23', hoje), 'proximos');
  assert.equal(tarefas.rotuloPrazo('2026-12-20', hoje), 'Venceu ontem');
  assert.equal(tarefas.rotuloPrazo('2026-12-19', hoje), 'Venceu há 2 dias');
  assert.equal(tarefas.rotuloPrazo('2026-12-26', hoje), 'Sáb., 26 dez');
  assert.equal(tarefas.rotuloPrazo('2027-01-03', hoje), 'Dom., 3 jan de 2027');
  assert.equal(tarefas.rotuloPrazo('2026-12-21', hoje), '');
  assert.equal(tarefas.rotuloPrazo(null, hoje), '');
});

test('agruparTarefas: ordem dos grupos, ordem dentro deles e só os que têm tarefa', function () {
  var hoje = '2026-12-21';
  var t = function (id, prazo, criadoEm) { return { id: id, nome: id, prazo: prazo, criadoEm: criadoEm }; };
  var grupos = tarefas.agruparTarefas([
    t('s2', null, 20), t('p2', '2026-12-30', 5), t('h1', '2026-12-21', 9), t('a1', '2026-12-10', 7),
    t('p1', '2026-12-25', 8), t('s1', null, 10), t('h0', '2026-12-21', 3), t('a0', '2026-12-01', 99)
  ], hoje);
  assert.deepEqual(grupos.map(function (x) { return x.chave; }), ['atrasadas', 'hoje', 'proximos', 'sem']);
  assert.deepEqual(grupos[0].itens.map(function (x) { return x.id; }), ['a0', 'a1'], 'atrasadas: a mais antiga primeiro');
  assert.deepEqual(grupos[1].itens.map(function (x) { return x.id; }), ['h0', 'h1'], 'mesmo prazo: pela ordem');
  assert.deepEqual(grupos[2].itens.map(function (x) { return x.id; }), ['p1', 'p2'], 'próximos: pela data');
  assert.deepEqual(grupos[3].itens.map(function (x) { return x.id; }), ['s1', 's2']);
  assert.deepEqual(grupos.map(function (x) { return x.arrastavel; }), [false, true, false, true]);
  assert.deepEqual(tarefas.agruparTarefas([], hoje), []);
});

test('escolha do campo Prazo vira data e volta', function () {
  var hoje = '2026-12-21';
  assert.equal(tarefas.prazoDaEscolha('sem', '', hoje), null);
  assert.equal(tarefas.prazoDaEscolha('hoje', '', hoje), '2026-12-21');
  assert.equal(tarefas.prazoDaEscolha('amanha', '', hoje), '2026-12-22');
  assert.equal(tarefas.prazoDaEscolha('data', '2027-02-01', hoje), '2027-02-01');
  assert.equal(tarefas.prazoDaEscolha('data', '', hoje), null);
  assert.equal(tarefas.escolhaDoPrazo(null, hoje), 'sem');
  assert.equal(tarefas.escolhaDoPrazo('2026-12-21', hoje), 'hoje');
  assert.equal(tarefas.escolhaDoPrazo('2026-12-22', hoje), 'amanha');
  assert.equal(tarefas.escolhaDoPrazo('2027-02-01', hoje), 'data');
});

// --- modelo ---

test('criarTarefa: nome obrigatório, prazo opcional e inválido vira sem prazo', function () {
  assert.throws(function () { nova.modelos.criarTarefa({ nome: '   ' }); }, nova.modelos.ErroValidacao);
  var sem = nova.modelos.criarTarefa({ nome: ' Ligar ' });
  assert.equal(sem.nome, 'Ligar');
  assert.equal('prazo' in sem, false);
  assert.equal(sem.feito, false);
  assert.equal(sem.valorTotalCalculado, 0);
  assert.equal(nova.modelos.criarTarefa({ nome: 'x', prazo: '2026-12-21' }).prazo, '2026-12-21');
  assert.equal('prazo' in nova.modelos.criarTarefa({ nome: 'x', prazo: '2026-02-31' }), false);
});

test('item de compras nunca ganha o campo prazo, nem ao criar, editar ou normalizar', function () {
  var criado = nova.modelos.criarItem({ nome: 'Arroz', quantidade: 2, precoInput: 5 });
  assert.equal('prazo' in criado, false);
  assert.equal('prazo' in nova.modelos.aplicarEdicao(criado, { nome: 'Arroz integral' }), false);
  assert.equal('prazo' in nova.modelos.normalizarItemBruto({ id: 'a', nome: 'Café', criadoEm: 1 }), false);
  assert.equal('prazo' in nova.modelos.itemParaRemoto(criado, 'Mercearia'), false);
});

test('tarefa: editar prazo, limpar prazo e preservar na normalização', function () {
  var t = nova.modelos.criarTarefa({ nome: 'x', prazo: '2026-12-21' });
  assert.equal(nova.modelos.aplicarEdicao(t, { nome: 'y' }).prazo, '2026-12-21', 'editar só o nome mantém o prazo');
  assert.equal(nova.modelos.aplicarEdicao(t, { prazo: '2027-01-02' }).prazo, '2027-01-02');
  assert.equal('prazo' in nova.modelos.aplicarEdicao(t, { prazo: null }), false, 'limpar o prazo tira a chave');
  assert.equal(nova.modelos.normalizarItemBruto(JSON.parse(JSON.stringify(t))).prazo, '2026-12-21');
  assert.equal('prazo' in nova.modelos.normalizarItemBruto({ id: 'a', nome: 'x', criadoEm: 1, prazo: 'ontem' }), false);
});

// --- garantia: nada muda para compras (compara com a 1.6.1 do disco) ---

function rng(semente) { var x = semente; return function () { x = (x * 1664525 + 1013904223) % 4294967296; return x / 4294967296; }; }

test('1.6.1 x nova: as funções puras dão o mesmo resultado com 3000 itens aleatórios', { skip: !temAntigo }, function () {
  var r = rng(42);
  var pick = function (a) { return a[Math.floor(r() * a.length)]; };
  var unidades = ['un', 'kg', 'g', 'L', 'ml', 'caixa', 'pacote', 'xx', undefined];
  var cats = ['hortifruti', 'padaria', 'laticinios', 'carnes', 'mercearia', 'bebidas', 'limpeza', 'higiene', 'outros', 'custom-x', '', undefined];
  var estranhos = [undefined, null, '', '3,5', 'abc', -1, 0, 0.1, 2, 7.25, 1e9, true];
  var carimbos = [undefined, null, 'x', -5, 0, 1700000000000, 1790000000000];
  var diferencas = 0;
  for (var i = 0; i < 3000; i++) {
    var bruto = {
      id: r() < 0.9 ? 'id' + i : undefined, nome: r() < 0.97 ? 'Item ' + i : '', quantidade: pick(estranhos), unidade: pick(unidades),
      categoriaChave: pick(cats), tipoPreco: pick([undefined, 'fechado', 'porKgL', 'lixo']), precoInput: pick(estranhos),
      precoUnitario: r() < 0.3 ? pick(estranhos) : undefined, comprado: r() < 0.2 ? pick([true, false, 1, 0]) : undefined,
      feito: r() < 0.5 ? pick([true, false]) : undefined, criadoEm: pick([1, 2, 3, undefined, 1700000000001]),
      concluidoEm: pick(carimbos), naoEncontradoEm: pick(carimbos)
    };
    var a = antiga.modelos.normalizarItemBruto(bruto);
    var n = nova.modelos.normalizarItemBruto(bruto);
    if (a && a.criadoEm > 1.7e12 && !Number.isFinite(bruto.criadoEm)) { a.criadoEm = n && n.criadoEm; if (a.id && !bruto.id) a.id = n.id; }
    if (a && n && !bruto.id) { a.id = n.id; }
    assert.deepEqual(n, a, 'normalizarItemBruto #' + i);
    if (a) {
      var ed = { nome: pick(['Novo', '', '  ']), quantidade: pick(estranhos), unidade: pick(unidades), categoriaChave: pick(cats), precoInput: pick(estranhos) };
      assert.deepEqual(nova.modelos.aplicarEdicao(n, ed), antiga.modelos.aplicarEdicao(a, ed), 'aplicarEdicao #' + i);
      assert.deepEqual(nova.modelos.itemParaRemoto(n, 'Cat'), antiga.modelos.itemParaRemoto(a, 'Cat'), 'itemParaRemoto #' + i);
    }
  }
  assert.equal(diferencas, 0);
});

test('1.6.1 x nova: criarItem, totais, ordem dos corredores e texto de compartilhar', { skip: !temAntigo }, function () {
  var r = rng(7);
  var lista = [];
  for (var i = 0; i < 400; i++) {
    lista.push(antiga.modelos.normalizarItemBruto({ id: 'k' + i, nome: 'P' + i, quantidade: 1 + Math.floor(r() * 5), unidade: ['un', 'kg', 'g', 'L'][Math.floor(r() * 4)],
      categoriaChave: ['hortifruti', 'padaria', 'mercearia', 'outros', 'x'][Math.floor(r() * 5)], precoInput: r() < 0.7 ? Math.round(r() * 5000) / 100 : null,
      tipoPreco: r() < 0.5 ? 'fechado' : 'porKgL', feito: r() < 0.3, criadoEm: 1000 + Math.floor(r() * 50), concluidoEm: r() < 0.3 ? 1700000000000 + i : null,
      naoEncontradoEm: r() < 0.1 ? 1700000000000 + i : null }));
  }
  assert.equal(nova.calculo.totalCarrinho(lista), antiga.calculo.totalCarrinho(lista));
  assert.equal(nova.calculo.saldoRestante(500, 123.45), antiga.calculo.saldoRestante(500, 123.45));
  var layout = ['mercearia', 'padaria', 'hortifruti'];
  assert.deepEqual(nova.categorias.ordenarPorCorredor(lista, layout).map(function (x) { return x.id; }), antiga.categorias.ordenarPorCorredor(lista, layout).map(function (x) { return x.id; }));
  var todas = nova.categorias.combinarCategorias([{ chave: 'x', nome: 'X', criadoEm: 1 }]);
  var texto = function (m) { return m.formatarTextoLista('Lista', lista.filter(function (i) { return !i.feito; }), lista.filter(function (i) { return i.feito; }), todas); };
  assert.equal(texto(nova.compartilhar), texto(antiga.compartilhar));
  var criadoA = antiga.modelos.criarItem({ nome: ' Arroz ', quantidade: '2,5', unidade: 'kg', precoInput: '3,5', tipoPreco: 'porKgL', categoriaChave: 'mercearia' });
  var criadoN = nova.modelos.criarItem({ nome: ' Arroz ', quantidade: '2,5', unidade: 'kg', precoInput: '3,5', tipoPreco: 'porKgL', categoriaChave: 'mercearia' });
  criadoA.id = criadoN.id = 'x'; criadoA.criadoEm = criadoN.criadoEm = 1;
  assert.deepEqual(criadoN, criadoA);
});

// --- loja ---

test('lista sem tipo é de compras; só tarefas gravam o tipo', function () {
  var e = loja.obterEstado();
  assert.equal(e.tipoListaAtiva, 'compras');
  var antes = JSON.parse(memoria['sacola:listas']);
  var idCompras = loja.criarLista('Natal');
  var idCompras2 = loja.criarLista('Ano novo', 'compras');
  var idTarefas = loja.criarLista('Mercado de ideias', 'tarefas');
  var listas = JSON.parse(memoria['sacola:listas']);
  assert.equal('tipo' in listas.filter(function (l) { return l.id === idCompras; })[0], false);
  assert.equal('tipo' in listas.filter(function (l) { return l.id === idCompras2; })[0], false);
  assert.equal(listas.filter(function (l) { return l.id === idTarefas; })[0].tipo, 'tarefas');
  antes.forEach(function (l) { assert.deepEqual(listas.filter(function (x) { return x.id === l.id; })[0], l, 'lista existente intacta: ' + l.nome); });
  assert.equal(loja.obterEstado().tipoListaAtiva, 'tarefas');
  loja.excluirLista(idTarefas); loja.excluirLista(idCompras2); loja.excluirLista(idCompras);
});

test('tarefas: adicionar, agrupar, concluir com desfazer, excluir e reordenar', function () {
  loja.alternarLista('lt');
  assert.equal(loja.obterEstado().tipoListaAtiva, 'tarefas');
  var eventos = [];
  var cancelar = loja.inscrever(function (ev) { eventos.push(ev.tipo + (ev.mensagem ? ':' + ev.mensagem : '')); });
  loja.adicionarTarefa({ nome: 'Ligar', prazo: tarefas.hojeISO(Date.now()) });
  loja.adicionarTarefa({ nome: 'Pagar' });
  loja.adicionarTarefa({ nome: '   ' });
  assert.ok(eventos.indexOf('erro:Informe o que precisa fazer.') !== -1, 'nome vazio avisa');
  var grupos = loja.tarefasPendentesAgrupadas();
  assert.deepEqual(grupos.map(function (g) { return g.chave; }), ['hoje', 'sem']);
  var id = grupos[0].itens[0].id;
  loja.alternarItem(id);
  assert.ok(eventos.indexOf('undo-mostrar:Tarefa concluída') !== -1, 'concluir tarefa oferece desfazer');
  assert.equal(loja.itensConcluidos().length, 1);
  assert.ok(loja.itensConcluidos()[0].concluidoEm > 0);
  loja.desfazerAcao();
  assert.equal(loja.itensConcluidos().length, 0, 'desfazer devolve a tarefa');
  assert.equal(loja.tarefasPendentesAgrupadas().length, 2);
  var sem = loja.tarefasPendentesAgrupadas()[1].itens;
  loja.adicionarTarefa({ nome: 'Terceira' });
  var ids = loja.tarefasPendentesAgrupadas()[1].itens.map(function (t) { return t.id; });
  loja.reordenarTarefas(ids.slice().reverse());
  assert.deepEqual(loja.tarefasPendentesAgrupadas()[1].itens.map(function (t) { return t.id; }), ids.slice().reverse());
  loja.excluirItem(ids[0]);
  assert.equal(loja.tarefasPendentesAgrupadas()[1].itens.length, 1);
  cancelar();
  var salvas = JSON.parse(memoria['sacola:itens:lt']);
  salvas.forEach(function (t) { assert.equal(t.categoriaChave, 'outros'); assert.equal(t.valorTotalCalculado, 0); });
  assert.equal(memoria['sacola:publicacoes-pendentes'], undefined, 'tarefa não cria publicação pendente');
});

test('compras: concluir não ganha aviso de desfazer (comportamento da 1.6.1)', function () {
  loja.alternarLista('lc');
  loja.adicionarItem({ nome: 'Arroz', quantidade: 1, unidade: 'un', categoriaChave: 'mercearia' });
  var eventos = [];
  var cancelar = loja.inscrever(function (ev) { eventos.push(ev.tipo); });
  loja.alternarItem(loja.obterEstado().itens[0].id);
  cancelar();
  assert.equal(eventos.indexOf('undo-mostrar'), -1);
  assert.equal(loja.obterEstado().tipoListaAtiva, 'compras');
  assert.equal(JSON.parse(memoria['sacola:itens:lc']).every(function (i) { return !('prazo' in i); }), true);
});
