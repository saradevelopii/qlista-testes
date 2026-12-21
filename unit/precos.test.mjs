/*! Qlista | Copyright (c) 2026 Sara Brito. Todos os direitos reservados. */
// Regressão das regras de preço, persistência e reatividade (Node >= 18, sem dependências).
// Uso: APP_DIR=../lista-de-compras node --test unit/
import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const APP = path.resolve(process.env.APP_DIR || '../lista-de-compras');
const imp = (f) => import(pathToFileURL(path.join(APP, f)).href);

// localStorage falso, antes de importar a loja
const memoria = new Map();
globalThis.localStorage = {
  getItem: (k) => (memoria.has(k) ? memoria.get(k) : null),
  setItem: (k, v) => memoria.set(k, String(v)),
  removeItem: (k) => memoria.delete(k),
};

const calc = await imp('js/calculo.js');
const mod = await imp('js/modelos.js');

test('embalagem fechada (un): quantidade × preço da embalagem', () => {
  const i = mod.criarItem({ nome: 'Coca-Cola 2L', quantidade: 3, unidade: 'un', precoInput: 10 });
  assert.equal(i.valorTotalCalculado, 30);
  assert.equal(i.tipoPreco, 'fechado');
});

test('g com preço fechado: o valor digitado é o total (presunto 170g = 8,50)', () => {
  const i = mod.criarItem({ nome: 'Presunto Fatiado', quantidade: 170, unidade: 'g', tipoPreco: 'fechado', precoInput: 8.5 });
  assert.equal(i.valorTotalCalculado, 8.5);
});

test('L com preço fechado: Coca 2L a 10,00 = 10,00', () => {
  const i = mod.criarItem({ nome: 'Coca', quantidade: 2, unidade: 'L', tipoPreco: 'fechado', precoInput: 10 });
  assert.equal(i.valorTotalCalculado, 10);
});

test('g por kg: 400g a 50,00/kg = 20,00', () => {
  const i = mod.criarItem({ nome: 'Queijo', quantidade: 400, unidade: 'g', tipoPreco: 'porKgL', precoInput: 50 });
  assert.equal(i.valorTotalCalculado, 20);
});

test('ml por L e kg por kg convertem corretamente', () => {
  assert.equal(calc.calcularValorTotal({ quantidade: 500, unidade: 'ml', tipoPreco: 'porKgL', precoInput: 8 }), 4);
  assert.equal(calc.calcularValorTotal({ quantidade: 1.5, unidade: 'kg', tipoPreco: 'porKgL', precoInput: 10 }), 15);
  assert.equal(calc.calcularValorTotal({ quantidade: 2, unidade: 'L', tipoPreco: 'porKgL', precoInput: 6 }), 12);
});

test('porKgL em unidade sem medida é ignorado (vira fechado)', () => {
  const i = mod.criarItem({ nome: 'Ovos', quantidade: 2, unidade: 'caixa', tipoPreco: 'porKgL', precoInput: 12 });
  assert.equal(i.tipoPreco, 'fechado');
  assert.equal(i.valorTotalCalculado, 24);
});

test('sem preço: total 0 e precoInput nulo', () => {
  const i = mod.criarItem({ nome: 'Sal' });
  assert.equal(i.precoInput, null);
  assert.equal(i.valorTotalCalculado, 0);
});

test('edição recalcula o total; trocar para un descarta porKgL', () => {
  const i = mod.criarItem({ nome: 'Queijo', quantidade: 400, unidade: 'g', tipoPreco: 'porKgL', precoInput: 50 });
  assert.equal(mod.aplicarEdicao(i, { quantidade: 600 }).valorTotalCalculado, 30);
  assert.equal(mod.aplicarEdicao(i, { precoInput: 60 }).valorTotalCalculado, 24);
  const e = mod.aplicarEdicao(i, { unidade: 'un' });
  assert.equal(e.tipoPreco, 'fechado');
  assert.equal(e.valorTotalCalculado, 400 * 50);
  assert.equal(mod.aplicarEdicao(i, { precoInput: 60 }).precoInput, 60); // refill exato
});

test('soma de centavos não acumula erro de ponto flutuante', () => {
  const itens = [0.1, 0.2, 0.3].map((p) => mod.criarItem({ nome: 'x', precoInput: p }));
  assert.equal(calc.totalCarrinho(itens), 0.6);
});

test('migração de item legado preserva os totais antigos', () => {
  const un = mod.normalizarItemBruto({ nome: 'A', quantidade: 2, unidade: 'un', precoUnitario: 5 });
  assert.equal(un.valorTotalCalculado, 10);
  const kg = mod.normalizarItemBruto({ nome: 'B', quantidade: 0.4, unidade: 'kg', precoUnitario: 50 });
  assert.equal(kg.valorTotalCalculado, 20);
  assert.equal(kg.tipoPreco, 'porKgL');
  const g = mod.normalizarItemBruto({ nome: 'C', quantidade: 400, unidade: 'g', precoUnitario: 0.05 });
  assert.equal(g.valorTotalCalculado, 20);
  assert.equal(g.tipoPreco, 'fechado');
});

test('valorTotalCalculado vindo de fora nunca é confiado', () => {
  const i = mod.normalizarItemBruto({ nome: 'A', quantidade: 2, unidade: 'un', tipoPreco: 'fechado', precoInput: 5, valorTotalCalculado: 999 });
  assert.equal(i.valorTotalCalculado, 10);
});

test('contrato Firebase: campos obrigatórios e ida-e-volta', () => {
  const i = mod.criarItem({ nome: 'Presunto Fatiado', quantidade: 170, unidade: 'g', categoriaChave: 'laticinios', tipoPreco: 'fechado', precoInput: 8.5 });
  const r = mod.itemParaRemoto(i, 'Frios');
  for (const [k, v] of Object.entries({ nome: 'Presunto Fatiado', quantidade: 170, unidade: 'g', categoria: 'Frios', tipoPreco: 'fechado', precoInput: 8.5, valorTotalCalculado: 8.5, comprado: false })) {
    assert.deepEqual(r[k], v, k);
  }
  const volta = mod.normalizarItemBruto(r);
  assert.equal(volta.id, i.id);
  assert.equal(volta.feito, false);
  assert.equal(volta.categoriaChave, 'laticinios');
  assert.equal(mod.normalizarItemBruto({ ...r, comprado: true }).feito, true);
});

test('loja: total e saldo reagem a adicionar, editar e excluir; tudo persiste', async () => {
  memoria.clear();
  const { loja } = await imp('js/loja.js');
  const arm = await imp('js/armazenamento.js');
  loja.definirOrcamento(100);
  loja.adicionarItem({ nome: 'Queijo', quantidade: 400, unidade: 'g', tipoPreco: 'porKgL', precoInput: 50 });
  loja.adicionarItem({ nome: 'Presunto', quantidade: 170, unidade: 'g', tipoPreco: 'fechado', precoInput: 8.5 });

  const saldo = () => {
    const e = loja.obterEstado();
    return { total: calc.totalCarrinho(e.itens), saldo: calc.saldoRestante(e.config.orcamento, calc.totalCarrinho(e.itens)) };
  };
  assert.deepEqual(saldo(), { total: 28.5, saldo: 71.5 });

  const queijo = loja.obterEstado().itens.find((i) => i.nome === 'Queijo');
  loja.editarItem(queijo.id, { quantidade: 600 });
  assert.deepEqual(saldo(), { total: 38.5, saldo: 61.5 });

  const presunto = loja.obterEstado().itens.find((i) => i.nome === 'Presunto');
  loja.excluirItem(presunto.id);
  assert.deepEqual(saldo(), { total: 30, saldo: 70 });

  // persistido: relê do armazenamento
  const e = loja.obterEstado();
  const salvos = arm.carregarItens(e.listaAtivaId);
  assert.equal(salvos.length, 1);
  assert.equal(salvos[0].valorTotalCalculado, 30);
  assert.equal(salvos[0].precoInput, 50);
});

test('pluralização: unidade, litro, caixa e pacote flexionam; kg/g/ml não', () => {
  const f = calc.formatarQuantidadeComUnidade;
  assert.equal(f(1, 'un'), '1 unidade');
  assert.equal(f(5, 'un'), '5 unidades');
  assert.equal(f(1, 'L'), '1 litro');
  assert.equal(f(2, 'L'), '2 litros');
  assert.equal(f(0.5, 'L'), '0,5 litro');
  assert.equal(f(1.5, 'L'), '1,5 litros');
  assert.equal(f(1, 'caixa'), '1 caixa');
  assert.equal(f(3, 'caixa'), '3 caixas');
  assert.equal(f(2, 'pacote'), '2 pacotes');
  assert.equal(f(1, 'kg'), '1 kg');
  assert.equal(f(5, 'kg'), '5 kg');
  assert.equal(f(400, 'g'), '400 g');
  assert.equal(f(500, 'ml'), '500 ml');
});

test('mesclarItensPorId: une local e remoto sem duplicar; local vence conflito', () => {
  const l = [{ id: 'a', nome: 'Local A' }, { id: 'b', nome: 'B' }];
  const r = [{ id: 'a', nome: 'Remoto A' }, { id: 'c', nome: 'C' }];
  const m = mod.mesclarItensPorId(l, r);
  assert.deepEqual(m.map((i) => i.id), ['a', 'b', 'c']);
  assert.equal(m[0].nome, 'Local A');
});
