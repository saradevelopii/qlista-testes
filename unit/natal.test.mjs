// enfeite de fim de ano: só liga de 24 a 31 de dezembro e só mexe na classe do <html>
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

const APP_DIR = process.env.APP_DIR || '../lista-de-compras';
const { natalAtivo, aplicarTemaNatal } = await import(pathToFileURL(path.resolve(APP_DIR, 'js/natal.js')).href);

const em = (iso) => new Date(iso + 'T12:00:00');

test('natalAtivo: liga de 24 a 31 de dezembro, em qualquer ano', () => {
  assert.equal(natalAtivo(em('2026-12-24')), true);
  assert.equal(natalAtivo(em('2026-12-25')), true);
  assert.equal(natalAtivo(em('2026-12-31')), true);
  assert.equal(natalAtivo(em('2027-12-28')), true);
});

test('natalAtivo: desligada nas bordas e no resto do ano', () => {
  assert.equal(natalAtivo(em('2026-12-23')), false);
  assert.equal(natalAtivo(em('2027-01-01')), false);
  assert.equal(natalAtivo(em('2026-11-24')), false);
  assert.equal(natalAtivo(em('2026-06-15')), false);
});

test('aplicarTemaNatal: só adiciona a classe dentro do período', () => {
  const doc = () => { const cls = new Set(); return { documentElement: { classList: { add: (c) => cls.add(c) } }, cls }; };
  const dentro = doc(); aplicarTemaNatal(dentro, em('2026-12-26'));
  assert.deepEqual([...dentro.cls], ['tema-natal']);
  const fora = doc(); aplicarTemaNatal(fora, em('2026-12-10'));
  assert.deepEqual([...fora.cls], []);
});
