"""Regressão diferencial: roda o MESMO roteiro de compras na 1.6.1 e na nova versão e compara,
passo a passo, o HTML da tela, o localStorage e o que seria publicado no Firebase."""
import json, re, sys, time
from playwright.sync_api import sync_playwright

import os
PORTAS = {'antiga': int(os.environ.get('PORTA_ANTIGA', '8801')), 'nova': int(os.environ.get('PORTA_NOVA', '8802'))}
SAIDA = os.environ.get('SAIDA', os.path.dirname(os.path.abspath(__file__)))
NOW = int(time.time() * 1000); DIA = 86400000
STUB = "window.Sortable=function(){this.destroy=function(){};this.option=function(){}};window.Sortable.create=function(){return new window.Sortable()};"
FB_APP = "export function initializeApp(c){return {c}}"
FB_DB = """export function getDatabase(){return {}}
export function ref(db,path){return {path}}
export function onValue(r,cb){(window.__subs=window.__subs||[]).push(r.path);
  if(r.path==='.info/connected'){setTimeout(()=>cb({val:()=>true}),0)}
  else{setTimeout(()=>cb({val:()=>((window.__remoto||{})[r.path]||null)}),0)}
  return ()=>{}}
export function set(r,d){(window.__pubs=window.__pubs||[]).push({path:r.path,dados:JSON.parse(JSON.stringify(d))});return Promise.resolve()}
export function goOffline(){} export function goOnline(){}"""

def it(id, nome, cat, criado, **kw):
    d = dict(id=id, nome=nome, quantidade=1, unidade='un', categoriaChave=cat, precoInput=None, feito=False, criadoEm=criado, tipoPreco='fechado')
    d.update(kw); return d
SEED = {
 'sacola:pastas': [{'id': 'p0', 'nome': 'Minhas pastas', 'criadoEm': 1}],
 'sacola:pasta-ativa': 'p0',
 'sacola:listas': [{'id': 'l0', 'nome': 'Compras da semana', 'pastaId': 'p0', 'criadoEm': 1}, {'id': 'l1', 'nome': 'Festa', 'pastaId': 'p0', 'criadoEm': 2}],
 'sacola:lista-ativa': 'l0',
 'sacola:categorias-personalizadas': [{'chave': 'padaria-da-esquina', 'nome': 'Padaria da Esquina', 'criadoEm': 5}],
 'sacola:itens:l0': [
   it('i1', 'Banana', 'hortifruti', 1, quantidade=1.2, unidade='kg', precoInput=6.9, tipoPreco='porKgL', valorTotalCalculado=8.28),
   it('i2', 'Tomate', 'hortifruti', 2, quantidade=2, precoInput=3.5, valorTotalCalculado=7),
   it('i3', 'Leite integral', 'laticinios', 3, quantidade=6, unidade='caixa', precoInput=4.8, valorTotalCalculado=28.8),
   it('i4', 'Pão francês', 'padaria', 4, quantidade=10, precoInput=0.9, valorTotalCalculado=9),
   it('i5', 'Pão da esquina', 'padaria-da-esquina', 5, precoInput=12, valorTotalCalculado=12),
   it('c1', 'Café', 'mercearia', 6, precoInput=15, valorTotalCalculado=15, feito=True, concluidoEm=NOW - DIA),
   it('c2', 'Detergente', 'limpeza', 7, precoInput=2.5, valorTotalCalculado=2.5, feito=True, concluidoEm=NOW - 3 * DIA),
   it('c3', 'Sabão antigo', 'limpeza', 8, feito=True),
   it('n1', 'Castanhas', 'mercearia', 9, precoInput=24.9, valorTotalCalculado=24.9, naoEncontradoEm=NOW - 3600000),
   it('s1', 'Item sem preço', 'outros', 10),
   {'id': 'old1', 'nome': 'Item legado', 'quantidade': 500, 'unidade': 'g', 'precoUnitario': 0.01, 'comprado': False, 'categoriaChave': 'mercearia', 'criadoEm': 11},
 ],
 'sacola:config:l0': {'orcamento': 300, 'layoutAtual': []},
 'sacola:itens:l1': [it('f1', 'Refrigerante', 'bebidas', 1, quantidade=3, precoInput=7, valorTotalCalculado=21), it('f2', 'Salgadinho', 'mercearia', 2)],
 'sacola:config:l1': {'orcamento': None, 'layoutAtual': []},
}

SNAP = r"""() => {
  const norm = s => s.replace(/\s+/g,' ').trim();
  const app = document.querySelector('.app').cloneNode(true);
  ['#formulario-tarefa'].forEach(s => { const e = app.querySelector(s); if (e) e.remove(); });
  const out = {};
  out.app = app.outerHTML.replace(/data-id="[^"]*"/g, 'data-id="ID"').replace(/\s+/g, ' ');
  out.dialogos = ['#dialogo-remover','#menu-opcoes-lista','#menu-compartilhar','#toast','#dialogo-migracao','#dialogo-prompt'].map(s => { const e = document.querySelector(s); return e ? e.outerHTML.replace(/\s+/g,' ') : null });
  out.valores = { orc: document.querySelector('#campo-orcamento').value, nome: document.querySelector('#campo-nome').value,
    qtd: document.querySelector('#campo-quantidade').value, un: document.querySelector('#campo-unidade').value,
    cat: document.querySelector('#campo-categoria').value, preco: document.querySelector('#campo-preco').value,
    opcoesCat: [...document.querySelector('#campo-categoria').options].map(o => o.value) };
  out.sync = norm(document.querySelector('#menu-sync-estado').textContent);
  out.titulo = document.title.replace(/—.*/, '');
  out.ls = {}; for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); out.ls[k] = localStorage.getItem(k) }
  out.pubs = window.__pubs || []; out.subs = window.__subs || []; out.clip = window.__clip || null;
  return out;
}"""

def normalizar(obj, mapa):
    def sub_id(m):
        v = m.group(0)
        if v not in mapa: mapa[v] = 'ID#%d' % (len(mapa) + 1)
        return mapa[v]
    def txt(s):
        s = re.sub(r'(?<![0-9a-zA-Z])m[0-9a-z]{12,13}(?![0-9a-zA-Z])', sub_id, s)
        s = re.sub(r'(?<![0-9])1[6-9][0-9]{11}(?![0-9])', 'T', s)
        s = re.sub(r'às \d\d:\d\d:\d\d', 'às HH', s)
        return s.replace('1.6.1', 'V').replace('1.7.0', 'V')
    def rec(o):
        if isinstance(o, dict): return {txt(k): rec(v) for k, v in o.items()}
        if isinstance(o, list): return [rec(x) for x in o]
        if isinstance(o, str): return txt(o)
        if isinstance(o, int) and not isinstance(o, bool) and 1.6e12 < o < 2e12: return 'T'
        return o
    return rec(obj)

def roteiro(versao, saida):
    porta = PORTAS[versao]; nova = versao == 'nova'
    passos = []; mapa = {}
    erros = []
    with sync_playwright() as p:
        b = p.chromium.launch()
        c = b.new_context(service_workers='block', viewport={'width': 390, 'height': 900})
        c.add_init_script("try{sessionStorage.setItem('qlista:ultimo-recarregamento-sync',String(Date.now()))}catch(e){}")
        c.add_init_script("if(!localStorage.getItem('sacola:listas')){var s=%s;for(var k in s)localStorage.setItem(k,typeof s[k]==='string'?s[k]:JSON.stringify(s[k]));}" % json.dumps(SEED))
        c.add_init_script("Object.defineProperty(navigator,'share',{value:undefined,configurable:true});Object.defineProperty(navigator,'clipboard',{value:{writeText:function(t){window.__clip=t;return Promise.resolve()}},configurable:true});")
        pg = c.new_page()
        pg.on('pageerror', lambda e: erros.append(str(e)))
        pg.route('**/cdn.jsdelivr.net/**', lambda r: r.fulfill(body=STUB, content_type='application/javascript'))
        pg.route('**/firebase-app.js', lambda r: r.fulfill(body=FB_APP, content_type='application/javascript'))
        pg.route('**/firebase-database.js', lambda r: r.fulfill(body=FB_DB, content_type='application/javascript'))
        def snap(nome):
            pg.wait_for_timeout(650)
            passos.append({'passo': nome, 'estado': normalizar(pg.evaluate(SNAP), mapa)})
        def clicar(sel, **k): pg.click(sel, **k); pg.wait_for_timeout(120)
        def confirmar(): clicar('#dialogo-remover-botao')
        def prompt(txt): pg.fill('#dialogo-prompt-campo', txt); clicar('#dialogo-prompt-salvar')
        def nova_lista(nome):
            clicar('#abas-listas .aba-lista--nova .aba-lista__nome')
            if nova:
                pg.fill('#campo-nova-lista-nome', nome); clicar('#form-nova-lista button[type=submit]')
            else:
                prompt(nome)
        def add(nome, qtd='', un='un', cat=None, preco='', porkg=False):
            pg.fill('#campo-nome', nome)
            if qtd: pg.fill('#campo-quantidade', qtd)
            pg.select_option('#campo-unidade', un)
            if cat: pg.select_option('#campo-categoria', cat)
            if porkg: pg.click('#seletor-tipo-preco .seletor-preco__opcao:nth-child(2)')
            if preco: pg.type('#campo-preco', preco)
            pg.keyboard.press('Enter'); pg.wait_for_timeout(150)
        async_loja = "async (fn) => { const m = await import('/js/loja.js'); return fn(m.loja) }"
        pg.goto('http://localhost:%d/index.html' % porta); pg.wait_for_timeout(500)
        snap('01 abre com dados da 1.6.1')
        add('Arroz', '2', 'un', 'mercearia', '550'); snap('02 add item com preço')
        add('Carne moída', '1.5', 'kg', 'carnes', '3990', porkg=True); snap('03 add item por kg')
        add('Sabonete', '200', 'g', 'limpeza', '1000'); snap('04 add item em g com preço fechado')
        add('Sem preço novo'); snap('05 add item sem preço')
        pg.fill('#campo-nome', 'Ban'); pg.wait_for_timeout(250); snap('06 autocompletar mostra sugestões')
        if pg.locator('.sugestoes__item').count(): clicar('.sugestoes__item >> nth=0')
        snap('07 sugestão escolhida preenche o formulário')
        pg.fill('#campo-nome', ''); 
        clicar('.item:has-text("Arroz") .item__corpo'); snap('08 abre edição')
        pg.fill('.item__edicao-campo--nome', 'Arroz integral'); pg.fill('.item__edicao-campo--numero >> nth=0', '3'); clicar('.item__edicao-salvar'); snap('09 salva edição')
        clicar('.item:has-text("Tomate") .item__corpo'); clicar('.item__edicao-cancelar'); snap('10 cancela edição')
        clicar('.item:has-text("Tomate") .item__marcar'); snap('11 conclui item')
        clicar('#alternar-concluidos'); snap('12 expande concluídos')
        clicar('#lista-concluidos .item:has-text("Tomate") .item__marcar'); snap('13 desmarca concluído')
        clicar('.item:has-text("Leite integral") .item__nao-encontrado'); snap('14 marca não encontrado')
        clicar('#toast-desfazer'); snap('15 desfaz não encontrado')
        clicar('.item:has-text("Leite integral") .item__nao-encontrado'); clicar('.topo__chip'); snap('16 chip do topo leva à seção')
        clicar('.item--nao-encontrado:has-text("Leite integral") .item__nao-encontrado'); snap('17 tira a marca (volta ao corredor)')
        clicar('.item:has-text("Pão francês") .item__nao-encontrado'); clicar('.item--nao-encontrado:has-text("Pão francês") .item__marcar'); snap('18 conclui item marcado como não encontrado')
        clicar('.item:has-text("Item sem preço") .item__excluir'); snap('19 pede confirmação de exclusão')
        confirmar(); snap('20 exclui item')
        clicar('#limpar-concluidos'); snap('21 limpa concluídos')
        clicar('#toast-desfazer'); snap('22 desfaz limpeza')
        pg.click('#campo-orcamento'); pg.fill('#campo-orcamento', ''); pg.type('#campo-orcamento', '5000'); snap('23 orçamento baixo mostra aviso')
        pg.fill('#campo-orcamento', ''); pg.type('#campo-orcamento', '100000'); snap('24 orçamento alto mostra saldo')
        clicar('#botao-corredores'); snap('25 tela de corredores')
        pg.fill('#campo-novo-corredor', 'Açougue do Bairro'); clicar('#form-novo-corredor button'); snap('26 novo corredor')
        clicar('.corredores__item:has-text("Açougue do Bairro") .corredores__acao >> nth=0'); prompt('Açougue Central'); snap('27 renomeia corredor')
        pg.evaluate(async_loja, None) if False else None
        pg.evaluate("async()=>{const m=await import('/js/loja.js');const l=m.loja.obterEstado().config.layoutAtual.slice();l.push(l.shift());m.loja.reordenarLayout(l)}"); snap('28 reordena corredores')
        clicar('.corredores__item:has-text("Açougue Central") .corredores__acao--excluir'); confirmar(); snap('29 exclui corredor')
        clicar('#botao-corredores'); snap('30 volta para a lista')
        pg.evaluate("async()=>{const m=await import('/js/loja.js');const ids=m.loja.itensPendentesOrdenados().filter(i=>i.categoriaChave==='hortifruti').map(i=>i.id).reverse();m.loja.reordenarItensDaCategoria('hortifruti',ids)}"); snap('31 reordena itens do corredor')
        nova_lista('Natal'); snap('32 cria lista de compras')
        add('Peru', '1', 'un', 'carnes', '8990'); snap('33 add item na lista nova')
        clicar('#abas-listas .aba-lista:has-text("Festa") .aba-lista__nome'); snap('34 troca de lista')
        clicar('.aba-lista--ativa .aba-lista__opcoes'); snap('35 menu da lista')
        clicar('#opcao-renomear-lista'); prompt('Festa de ano'); snap('36 renomeia lista')
        clicar('#abas-listas .aba-lista:has-text("Natal") .aba-lista__nome'); clicar('.aba-lista--ativa .aba-lista__opcoes'); clicar('#opcao-excluir-lista'); snap('37 confirmação de excluir lista')
        confirmar(); snap('38 exclui lista')
        clicar('#botao-pastas'); snap('39 tela de pastas')
        pg.fill('#campo-nova-pasta', 'Casa de Praia'); clicar('#form-nova-pasta button'); snap('40 cria pasta (nasce com uma lista)')
        add('Protetor solar', '1', 'un', 'limpeza', '3500'); snap('41 add item na pasta nova')
        clicar('#botao-pastas'); clicar('.pastas__item:has-text("Minhas pastas") .pastas__nome'); snap('42 volta para a primeira pasta')
        clicar('#botao-pastas'); clicar('.pastas__item:has-text("Casa de Praia") .pastas__acao >> nth=0'); prompt('Praia 2027'); snap('43 renomeia pasta')
        clicar('.pastas__item:has-text("Praia 2027") .pastas__acao--excluir'); confirmar(); snap('44 exclui pasta')
        clicar('#botao-pastas'); snap('45 volta da tela de pastas')
        clicar('#botao-compartilhar'); clicar('#opcao-compartilhar-texto'); snap('46 compartilhar como texto')
        clicar('#botao-compartilhar'); clicar('#opcao-link-copiar'); snap('47 copiar link')
        clicar('#botao-menu'); snap('48 menu sobre (sincronização)'); clicar('#fechar-menu')
        pg.evaluate("window.__remoto={'listas/abc123def456gh':{nome:'Lista da Maria',itens:[{id:'r1',nome:'Ovos',quantidade:12,unidade:'un',categoria:'Laticínios',categoriaChave:'laticinios',tipoPreco:'fechado',precoInput:12,valorTotalCalculado:144,comprado:false,criadoEm:1},{id:'r2',nome:'Pão',quantidade:1,unidade:'un',categoriaChave:'padaria',precoInput:null,comprado:true,criadoEm:2,concluidoEm:5}],config:{orcamento:80,layoutAtual:[]}}}")
        pg.evaluate("location.hash='#lista=abc123def456gh'"); snap('49 entra em lista compartilhada por link')
        pg.reload(); pg.wait_for_timeout(500); snap('50 recarrega: tudo continua salvo')
        b.close()
    json.dump({'passos': passos, 'erros': erros}, open(saida, 'w'), ensure_ascii=False, indent=1)
    return erros

if __name__ == '__main__':
    v = sys.argv[1]
    e = roteiro(v, os.path.join(SAIDA, '%s.json' % v))
    print(v, 'erros de página:', e)
