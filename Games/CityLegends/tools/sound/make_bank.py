"""Fills src/shared/SoundBank.lua from the chosen recordings and their measurements (26 Dec 2026).
  python tools/sound/make_bank.py          shows the table        ... write   puts it between the two marks in SoundBank.lua
Each take: starts at its real first bang, ends when it has rung out (or at the layer's limit), and is as loud as the sound it replaces,
so the blind test is fair (louder always seems better). A take that needs more than 20 dB of help is thrown out: that is mostly hiss.
Measured without Studio: tools/sound/README.md. Names, ids and notes: tools/sound/bank_events.json"""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, '..', '..')
M = json.load(open(os.path.join(HERE, 'measured.json'))); E = json.load(open(os.path.join(HERE, 'bank_events.json'), encoding='utf-8'))
NAMES = json.load(open(os.path.join(HERE, 'names.json'), encoding='utf-8')) # id -> the library's own name
BANK = os.path.join(ROOT, 'src', 'shared', 'SoundBank.lua'); A, B = '\t-- <<bank', '\t-- bank>>'

def take(i, target, limit, speed, sharp, loop, force):
    m = M.get(str(i))
    if not m: return None, 'not measured'
    gain = target - (force[2] if force and len(force) > 2 else m['rms_db']) # (a cut's own loudest moment, when it is given)
    if gain > 20: return None, f'too quiet, needs +{gain:.0f} dB'
    first = m['starts']
    if sharp and m['loudest'] - first > 0.09: first = m['loudest'] - 0.03 # the bang itself, not what comes before it
    a = max(0, first - 0.006); b = min(m['sec'], m['ends'] + 0.03)
    if force: a, b = force[:2]
    if limit: b = min(b, a + limit * speed * 0.92) # (0.92: also at the lowest random pitch it ends in time)
    if b - a < 0.02: return None, 'nothing left after the cut'
    return dict(id=i, volume=round(min(10, 10 ** (gain / 20)), 3), speed=speed, **{'from': round(a, 3), 'to': round(b, 3)}), ''

def build():
    out, bad = [], []
    for name, e in E.items():
        if name.startswith('_'): continue
        layers = []
        for l in e['layers']:
            takes = []
            for i in l['ids']:
                i, sp = (i, l.get('speed', 1)) if isinstance(i, int) else (i[0], i[1])
                t, why = take(i, e['loud'] + l.get('db', 0), l.get('limit'), sp, l.get('sharp'), e.get('loop'), l.get('cut', {}).get(str(i)))
                if t: takes.append(t)
                else: bad.append(f'{name}/{l["name"]}: {i} {why}')
            if takes: layers.append((l['name'], takes))
            else: bad.append(f'{name}/{l["name"]}: NO TAKE LEFT')
        out.append((name, e, layers))
    return out, bad

def lua(out):
    n = lambda v: ('%.3f' % v).rstrip('0').rstrip('.')
    r = [A + ': written by tools/sound/make_bank.py from bank_events.json, change it there']
    for name, e, layers in out:
        f = [f'level = "{e["level"]}"'] + [f'{k} = {n(e[k])}' for k in ('max', 'gap', 'ear', 'near') if k in e] + [f'{k} = {str(e[k]).lower()}' for k in ('tune', 'loop') if k in e]
        f.insert(0, f'on = {str(bool(e.get("on"))).lower()}')
        r.append(f'\t{name} = {{ {", ".join(f)}, layers = {{')
        for ln, takes in layers:
            r.append(f'\t\t{{ -- {ln}')
            r += ['\t\t\t{ id = %d, volume = %s, speed = %s, from = %s, to = %s }, -- %s' % (t['id'], n(t['volume']), n(t['speed']), n(t['from']), n(t['to']), NAMES.get(str(t['id']), '')) for t in takes]
            r.append('\t\t},')
        r.append('\t} },')
    return '\n'.join(r + [B])

if __name__ == '__main__':
    out, bad = build()
    for name, e, layers in out:
        print(f'{name:16} {e["level"]:8} ' + '; '.join(f'{ln}: {len(t)} takes, {max((x["to"] - x["from"]) / x["speed"] for x in t):.2f} s, volume {min(x["volume"] for x in t):.2f}-{max(x["volume"] for x in t):.2f}' for ln, t in layers))
    print('\nthrown out:', *bad, sep='\n  ')
    if 'write' in sys.argv:
        s = open(BANK, encoding='utf-8', newline='').read(); block = lua(out)
        # (28 Dec: only between the two marks, the guns under them are written by hand)
        i, j = s.index(A), s.index(B); s = s[:i] + block + s[j + len(B):]
        open(BANK, 'w', encoding='utf-8', newline='').write(s); print('written,', len(out), 'events')
