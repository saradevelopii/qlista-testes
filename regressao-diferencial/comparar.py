import json, sys, difflib
import os
SAIDA = os.environ.get('SAIDA', os.path.dirname(os.path.abspath(__file__)))
a = json.load(open(os.path.join(SAIDA, 'antiga.json'))); n = json.load(open(os.path.join(SAIDA, 'nova.json')))
print('passos:', len(a['passos']), len(n['passos']))
total = 0
def diffs(x, y, caminho=''):
    if isinstance(x, dict) and isinstance(y, dict):
        for k in sorted(set(x) | set(y)):
            if k not in x: yield caminho + '/' + k, '<ausente>', y[k]
            elif k not in y: yield caminho + '/' + k, x[k], '<ausente>'
            else: yield from diffs(x[k], y[k], caminho + '/' + k)
    elif isinstance(x, list) and isinstance(y, list) and len(x) == len(y):
        for i, (p, q) in enumerate(zip(x, y)): yield from diffs(p, q, caminho + '[%d]' % i)
    elif x != y: yield caminho, x, y
for pa, pn in zip(a['passos'], n['passos']):
    d = list(diffs(pa['estado'], pn['estado']))
    if d:
        total += len(d)
        print('\n== %s: %d diferença(s)' % (pa['passo'], len(d)))
        for c, x, y in d[:6]:
            sx, sy = str(x), str(y)
            if len(sx) > 200 or len(sy) > 200:
                sm = difflib.SequenceMatcher(None, sx, sy)
                trechos = [(sx[i1-30:i2+30], sy[j1-30:j2+30]) for t, i1, i2, j1, j2 in sm.get_opcodes() if t != 'equal'][:3]
                print(' ', c, 'trechos:', trechos)
            else: print(' ', c, '\n    antiga:', sx, '\n    nova:  ', sy)
print('\nTOTAL de diferenças:', total)
