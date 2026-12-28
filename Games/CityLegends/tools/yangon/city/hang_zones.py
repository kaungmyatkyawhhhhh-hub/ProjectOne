"""hang_zones.py (28 Dec 2026): what every bay and floor of the front panels already carries, read from the panels themselves,
so that the hung pieces (dress28 "fronts", HNG_*) fit. Writes build/dress28/fronts/hang_zones.lua (KD.HANG and KD.EAVE).
KD.HANG[arch..floors]: words for k,var = 2/0 2/1 3/0 3/1 4/0 4/1; a word = one letter a slot, floor 1 first, left to right:
  w plain window  a window with a blue awning  c d e cage up to 0.7 0.8 0.9 m deep  b balcony 1.1 m deep  (capital = it has an awning on top)
  slots a bay: walkup 1, township 2, colonial 1. KD.EAVE: one letter a shop bay: - free, s sign only, x awning (no tin eave there)"""
import os, sys, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_panels as P
K = P.K; log = []
def wrap(mod, name, tag):
    f = getattr(mod, name)
    def g(*a, **k): log.append((tag, a, k)); return f(*a, **k)
    setattr(mod, name, g)
wrap(P, 'window', 'win'); wrap(P, 'cage', 'cage'); wrap(P, 'col_arch', 'arch'); wrap(K, 'awning', 'awn'); wrap(K, 'sign', 'sign'); wrap(K, 'box', 'box')
def survey(arch, floors, k, var):
    log.clear(); P.Kit().panel(arch, 'front', floors, k, var, True, False)
    A = P.ARCH[arch]; bay = A['bay']; fh = P.fh(arch); gf = A['gf']; slots = 2 if arch == 'township' else 1
    up = [['?'] * (k * slots) for _ in range(floors - 1)]; ev = ['-'] * k
    def at(x, z): return int((x + .02) / bay * slots), int((z - gf + .02) // fh)
    for tag, a, kw in log:
        if tag == 'win' and a[1] > gf:
            s, f = at(a[0] + a[2] / 2, a[1]); up[f][s] = 'a' if kw.get('awning_kind') else 'w'
        elif tag == 'arch' and a[1] > gf: s, f = at(a[0], a[1]); up[f][s] = 'w'
        elif tag == 'cage': s, f = at(a[0], a[1]); up[f][s] = 'cde'[min(2, max(0, int((a[5] - .6) * 10)))]
        elif tag == 'box' and abs(a[5] - 1.1) < 1e-6 and a[3] >= gf - .01 and a[2] < -1: s, f = at(a[1] + a[4] / 2, a[3]); up[f][s] = 'b'
    for tag, a, kw in log:
        if tag != 'awn' or a[5] is None: continue
        if a[2] > gf and a[1] - a[0] > 2.7:                   # the wide awning over a cage or balcony
            s, f = at(a[0], a[2] - fh * .5); up[f][s] = up[f][s].upper()
        elif a[2] < gf: ev[int((a[0] + .05) / bay)] = 'x'
    for tag, a, kw in log:
        if tag == 'sign' and a[1] < gf and a[1] > 2:
            i = int((a[0] + .05) / bay); ev[i] = 's' if ev[i] == '-' else ev[i]
    return up, ev
if __name__ == '__main__':
    hang, eave, stat = [], [], {}
    for arch in ('walkup', 'township', 'colonial'):
        for fl in range(2, 9):
            h, e = [], []
            for k in (2, 3, 4):
                for v in (0, 1):
                    up, ev = survey(arch, fl, k, v); h.append(''.join(''.join(r) for r in up)); e.append(''.join(ev))
            c = stat.setdefault(arch, (collections.Counter(), collections.Counter())); c[0].update(''.join(h)); c[1].update(''.join(e))
            hang.append('\t%s%d = "%s",' % (arch, fl, ' '.join(h))); eave.append('\t%s%d = "%s",' % (arch, fl, ' '.join(e)))
    out = 'build/dress28/fronts/hang_zones.lua'
    open(out, 'w', newline='\n').write('-- made by tools/yangon/city/hang_zones.py, letters explained there\nKD.HANG = {\n' + '\n'.join(hang) + '\n}\nKD.EAVE = {\n' + '\n'.join(eave) + '\n}\n')
    print(open(out).read())
    for a, c in stat.items(): print(a, [{q: round(n / sum(x.values()), 2) for q, n in x.items()} for x in c])
