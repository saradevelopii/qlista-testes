import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const base = process.env.APP_DIR;
const calculo = await import(pathToFileURL(path.join(base, 'js/calculo.js')).href);
const modelos = await import(pathToFileURL(path.join(base, 'js/modelos.js')).href);

test('m: 2,5 m a R$ 8,00 o metro dá R$ 20,00', () => {
  assert.equal(calculo.calcularValorTotal({ quantidade: 2.5, unidade: 'm', precoInput: 8, tipoPreco: 'fechado' }), 20);
});

test('cm: 50 cm a R$ 8,00 o metro dá R$ 4,00', () => {
  assert.equal(calculo.calcularValorTotal({ quantidade: 50, unidade: 'cm', precoInput: 8, tipoPreco: 'fechado' }), 4);
});

test('cm e m sempre cobram por metro, mesmo vindo "fechado"', () => {
  assert.equal(calculo.tipoPrecoEfetivo('cm', 'fechado'), 'porKgL');
  assert.equal(calculo.tipoPrecoEfetivo('m', 'fechado'), 'porKgL');
  assert.equal(calculo.ehUnidadeDeMedida('m'), false);
});

test('rótulo do preço e nomes por extenso', () => {
  assert.equal(calculo.rotuloDoPreco('m', 'fechado'), 'Preço por metro');
  assert.equal(calculo.rotuloDaUnidade(1, 'm'), 'metro');
  assert.equal(calculo.rotuloDaUnidade(2.5, 'm'), 'metros');
  assert.equal(calculo.rotuloDaUnidade(1, 'cm'), 'centímetro');
  assert.equal(calculo.rotuloDaUnidade(30, 'cm'), 'centímetros');
});

test('unidades antigas continuam iguais', () => {
  assert.equal(calculo.calcularValorTotal({ quantidade: 500, unidade: 'g', precoInput: 10, tipoPreco: 'porKgL' }), 5);
  assert.equal(calculo.calcularValorTotal({ quantidade: 3, unidade: 'un', precoInput: 2, tipoPreco: 'fechado' }), 6);
  assert.equal(calculo.rotuloDoPreco('kg', 'porKgL'), 'Preço por kg');
});

test('cm e m são aceitas pelo modelo', () => {
  assert.ok(modelos.UNIDADES.includes('cm') && modelos.UNIDADES.includes('m'));
  const item = modelos.normalizarItemBruto({ nome: 'Fio', quantidade: 2.5, unidade: 'm', precoInput: 8 });
  assert.equal(item.unidade, 'm');
  assert.equal(item.valorTotalCalculado, 20);
});
