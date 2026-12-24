# python one_table.py [modules folder]: every plate, card, tile, slot, tab and bar asks Paint for its colour by what it means; none names a colour itself. Words and small marks may.
# FAILS on v4902 (26 places and the scripts below), passes since the colour style.
import sys, os, re
P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '../modules')
NAMES = r'\b(?:C|M\.Color|bright\.Color|skin\.Color)(?:\.|\[)(?:Red|Blue|Purple|Gold|Orange|Green|Slate|M|look|spec)'
DRAWS = r'(?:M\.Card|M\.Tile|M\.Bar|M\.Slot|\bpaint|Paint\.Card|Paint\.Band|Motion"?\)?\.Band|\.Behind|boxed|\.Tile)\('
bad = 0
for d, _, fs in os.walk(P):
    for f in fs:
        if not f.endswith('.luau') or f == 'Paint.luau' or not ('IconMenus' in d or f == 'IconMenus.luau'): continue
        for i, l in enumerate(open(os.path.join(d, f), encoding='utf8').read().split('\n'), 1):
            l = l.split(' -- ')[0]
            m = re.search(DRAWS + r'(.*)', l); hit = m and 'function' not in l[:m.start()] and re.search(NAMES + r'|Color3\.fromHex', m.group(1).split('M.Text')[0])
            if 'Glow.' in l and not hit: continue
            hit = hit or re.search(r'\{ C\.(Red|Blue|Purple|Gold|Orange|Green)\b|, C\.(Red|Blue|Purple|Gold|Orange|Green) \}|color = (C\.|"(Red|Blue|Purple|Gold|Orange|Green)")|= C\.(Red|Blue|Purple|Gold|Orange|Green)\b(?!.*Text)|= \{ "(Red|Blue|Purple|Gold|Orange|Green)",', l) or 'Shape.tread' in l
            if hit: bad += 1; print('FAIL', f, i, l.strip()[:110])
print('one table:', 'PASS' if not bad else f'{bad} FAIL')
