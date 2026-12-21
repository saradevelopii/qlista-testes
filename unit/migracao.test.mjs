/*! Qlista | Copyright (c) 2026 Sara Brito. Todos os direitos reservados. */
// importação das listas do endereço antigo: soma sem sobrescrever e descarta dado inválido

import test from 'node:test';
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';
import { join } from 'node:path';

var memoria = {};
globalThis.localStorage = {
  getItem: function (k) { return k in memoria ? memoria[k] : null; },
  setItem: function (k, v) { memoria[k] = String(v); },
  removeItem: function (k) { delete memoria[k]; }
};

var APP_DIR = process.env.APP_DIR || join(process.cwd(), '..', 'lista-de-compras');
var mig = await import(pathToFileURL(join(APP_DIR, 'js', 'migracao.js')).href);
var arm = await import(pathToFileURL(join(APP_DIR, 'js', 'armazenamento.js')).href);

function pacoteBruto(dados) { return { v: 1, dados: dados }; }
var item = function (id, nome) { return { id: id, nome: nome, quantidade: 1, unidade: 'un', categoriaChave: 'outros', precoInput: null, feito: false, criadoEm: 1 }; };

function dadosBase() {
  return {
    'sacola:pastas': JSON.stringify([{ id: 'pA', nome: 'Casa', criadoEm: 1 }]),
    'sacola:listas': JSON.stringify([{ id: 'lA', nome: 'Mercado', pastaId: 'pA', criadoEm: 1 }]),
    'sacola:itens:lA': JSON.stringify([item('i1', 'Arroz'), item('i2', 'Leite')]),
    'sacola:config:lA': JSON.stringify({ orcamento: 200, layoutAtual: [] })
  };
}

test('instalação vazia: troca a lista padrão pelas importadas e abre nela', async function () {
  // estado de quem abre o app pela primeira vez: a pasta e a Minha Lista que o app cria sozinho
  memoria = {
    'sacola:pastas': JSON.stringify([{ id: 'p0', nome: 'Minhas pastas', criadoEm: 1 }]),
    'sacola:listas': JSON.stringify([{ id: 'l0', nome: 'Minha Lista', pastaId: 'p0', criadoEm: 1 }])
  };
  assert.equal(arm.carregarListas().length, 1);
  mig.aplicarPacote(await sanear(dadosBase()));
  var listas = arm.carregarListas();
  assert.deepEqual(listas.map(function (l) { return l.nome; }), ['Mercado']);
  assert.equal(arm.carregarListaAtivaId(), 'lA');
  assert.equal(arm.carregarItens('lA').length, 2);
  assert.equal(arm.carregarConfig('lA', []).orcamento, 200);
});

test('lista com o mesmo id mescla os itens por id e não duplica', async function () {
  arm.salvarItens('lA', [item('i1', 'Arroz'), item('i9', 'Café')]);
  mig.aplicarPacote(await sanear(dadosBase()));
  var nomes = arm.carregarItens('lA').map(function (i) { return i.nome; }).sort();
  assert.deepEqual(nomes, ['Arroz', 'Café', 'Leite']);
  assert.equal(arm.carregarListas().length, 1);
});

test('dado inválido é descartado: id estranho, nome vazio e item sem nome', async function () {
  var d = dadosBase();
  d['sacola:listas'] = JSON.stringify([
    { id: '<img src=x>', nome: 'Ruim', criadoEm: 1 },
    { id: 'lX', nome: '   ', criadoEm: 1 },
    { id: 'lOK', nome: 'Boa', criadoEm: 1 }
  ]);
  d['sacola:itens:lOK'] = JSON.stringify([item('a', 'Pão'), { id: 'b' }, null]);
  var p = await sanear(d);
  assert.equal(p.listas.length, 1);
  assert.equal(p.listas[0].itens.length, 1);
});

test('pacote sem nenhuma lista aproveitável vira null', async function () {
  assert.equal(await sanear({ 'sacola:listas': '[]' }), null);
  assert.equal(await sanear({ 'sacola:listas': 'não é json' }), null);
});

// monta o pacote pelo mesmo caminho do hash (json em base64url, formato "j.")
async function sanear(dados) {
  var json = JSON.stringify(pacoteBruto(dados));
  var b64 = Buffer.from(json).toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  globalThis.location = { hash: '#migrar=j.' + b64 };
  return mig.lerPacoteDaURL();
}
