"""shop_bays.py (28 Dec 2026): which bays of a shop front's ground floor have the roller shutter down, and how wide the opening is.
client data for the open-shop pictures (KD.SHUT in shared/YangonKitData.lua): one letter a bay, s = shutter, o = open, g = glass, - = wall."""
import sys
import kit_panels as P
seen = []
orig = P.shop_bay
def count(x, w, h, y, wall, holes, state=None, spill=0.4):
    s = orig(x, w, h, y, wall, holes, state=state, spill=spill); seen.append((x, w, h, s, y)); return s
P.shop_bay = count; P.K.shop_bay = count
kit = P.Kit(); dims = {}
rows = []
for arch in ('walkup', 'township', 'colonial'):
    bay = P.ARCH[arch]['bay']
    for floors in range(2, 9):
        t = []
        for k in (2, 3, 4):
            for var in (0, 1):
                seen.clear(); kit.panel(arch, 'front', floors, k, var, True, False)
                b = ['-'] * k
                for x, w, h, s, y in seen:
                    b[int(x / bay + .01)] = s[0]; dims.setdefault(arch, set()).add((round(x % bay, 2), round(w, 2), round(h, 2), y))
                t.append(''.join(b))
        rows.append('\t%s%d = "%s",' % (arch, floors, ' '.join(t)))
print('\n'.join(rows)); print(dims)
