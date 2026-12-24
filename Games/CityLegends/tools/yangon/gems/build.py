"""blender -b --factory-startup --python build.py -- [noview] [only=a,b]    builds the kit and the room, bakes the soft shadows, checks, writes the two .glb files
-> kit/GemsKit.glb (pieces used many times), room/GemsRoom.glb, both also in imports/gems/, layout.json for the Studio tool"""
import sys, os, json, pickle, time
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); opt = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
from room import *
IMP = os.path.normpath(os.path.join(D, '..', '..', '..', 'imports', 'gems')); t0 = time.time()
body, side, case, tubes, sa, sb = stall(); col, mos, sto, sta, tre, ge = column(), mosaic(), stool(), statue(), tree(), gem()
ground = M('g'); ground.box((-60, -.5, -60), (60, -.001, 60), G(200))
# the kit: corner shadows of a piece on itself and on the floor it stands on
top = M('t'); top.box((-60, 12.0, -60), (60, 12.4, 60), G(200))
wt = {}
bake([body], [body, ground], 1.8, k=.6, floor=.10, cap=.42); bake([sa], [body, sa], 1.0, k=.5, floor=.18, cap=.34); bake([sb], [body, sb], 1.0, k=.5, floor=.18, cap=.34)
for m, r in ((col, 3.), (mos, 3.), (sto, 1.2), (sta, 1.6), (tre, 1.6)): bake([m], [m, ground] + ([top] if m is col else []), r, k=.6, floor=.10, cap=.42)
kit = [body, side, case, tubes, sa, sb, col, mos, sto, sta, tre, ge]
fh, fl = floors(); wa = walls(); ce, bo = ceilings(); pa, pf = panels(); jo = joinery(); lo, dg = lobby(); dr = dressing(); sh = showpiece(); si = signs()
room = [fh, fl, wa, ce, bo, pa, pf, jo, lo, dg, dr, sh, si]
low = M('stallblock'); q = inset(0); low.prism([(p.x, p.z) for p in q], 1, 0, 3.05, G(200)); hi = M('frame'); q = inset(.95); hi.prism([(p.x, p.z) for p in q], 1, 6.62, 7.12, G(200))
block = [ground] + [moved(o, at(x, z, w)) for x, z, w in STALLS for o in (low, hi)] + [moved(col, at(x, z)) for x, z in COLS] + [moved(mos, at(x, z)) for x, z in MOS] + [moved(sta, at(*s)) for s in STATUES] + [moved(tre, at(*s)) for s in TREES] + [moved(sto, at(*s)) for s in STOOLS]
solid = [wa, ce, bo, jo, lo, dr, sh]
bake([fh, fl], solid + block[1:], 4.5, k=.62, floor=.07, cap=.46, rays=96); bake([wa, ce, bo], [wa, ce, bo, fh, fl] + block[1:], 3.0, k=.55, floor=.10, cap=.36, rays=96); bake([pf, jo, lo, dr, sh, si], solid + block, 2.4, k=.6, floor=.12, cap=.42)
info = {}
for n, parts in (('kit/GemsKit', kit), ('room/GemsRoom', room)):
    p = os.path.join(D, n + '.glb'); os.makedirs(os.path.dirname(p), exist_ok=True); info[n[-3:] if 'Kit' in n else 'Room'] = write(p, parts); write(os.path.join(IMP, os.path.basename(p)), parts); print(n, os.path.getsize(p))
use = dict(StallBody=12, SideGlass=12, CaseGlass=12, Tubes=12, StonesA=6, StonesB=6, Column=len(COLS), MosaicColumn=len(MOS), Stool=len(STOOLS), Statue=2, Tree=2, HeartGem=1); tot = 0
for k in info.values():
    for n, i in k.items():
        if n.startswith('KitRef'): continue
        u = use.get(n, 1); tot += u * i['tris']; print('PART %-12s %6d tris x%2d  verts %6d  size %s' % (n, i['tris'], u, i['verts'], i['size']))
print('TOTAL in the hall', tot, 'triangles;', sum(use.values()) + len(room), 'mesh parts')
json.dump(dict(stalls=STALLS, columns=COLS, mosaic=MOS, stools=STOOLS, statues=STATUES, trees=TREES, show=SHOW, info=info, total=tot), open(os.path.join(D, 'layout.json'), 'w'), indent=1)
scene = [(m, None) for m in room] + [(o, at(x, z, w)) for i, (x, z, w) in enumerate(STALLS) for o in (body, side, case, tubes, (sa, sb)[i % 2])] + [(col, at(*c)) for c in COLS] + [(mos, at(*c)) for c in MOS] + [(sto, at(*c)) for c in STOOLS] + [(sta, at(*c)) for c in STATUES] + [(tre, at(*c)) for c in TREES] + [(ge, Matrix.Translation((SHOW[0], 5.05, SHOW[1])) @ Matrix.Scale(.8, 4))]
if 'noflicker' not in opt:
    for nme, S_ in (('kit', [[body, sa, side, tubes], [body, sb], [col], [mos], [sto], [sta], [tre]]), ('room', [[m for m in room if m.tex != 'glass'] + [moved(o, w) for o, w in scene[len(room):] if o in (col, mos, body, sta, tre)]])):
        for ps in S_:
            bad = flicker(ps); print('FLICKER', nme, ps[0].name, len(bad))
            for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:14]: print('  ', [x if not isinstance(x, tuple) or x[0] != 'uv' else 'uv' for x in k], v)
print('built in %.0f s' % (time.time() - t0))
pickle.dump(([(m.name, m.tex, [([tuple(p) for p in t[0]], [tuple(p) for p in t[1]], [tuple(c) for c in t[2]], t[3][2] if isinstance(t[3], tuple) else None) for t in m.T]) for m in room + kit], [(m.name, [list(r) for r in (w or Matrix.Identity(4))]) for m, w in scene]), open(os.path.join(os.environ.get('GEMS_TMP', D), 'scene.pkl'), 'wb'))
