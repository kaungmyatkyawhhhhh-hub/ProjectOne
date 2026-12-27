"""blender -b --factory-startup --python tools/prison_kit/run.py -- cells|walls|rooms|yard|bits [noview] [noflick] [only=front,back]
One module at a time: build_<name>.py makes the meshes (tools/jail_kit/base.py: face, flat, wallbox, solid, mark ...). This bakes the soft
corner shadows, checks for flicker, writes Prison<Name>.glb, its pictures and plan_<name>.json (solid boxes and marks) here.
A module has: GROUP, build(), VIEWS (name, from, to, lens, None, hidden mesh names, (w, h)), LIGHTS (points lit for the pictures), and may have
GLOW (names that shine), LOOKS (name: (roughness, metal)), OFF (bits laid out side by side), REACH (bake distance)."""
import sys, os, json, time, math, types, importlib
D = os.path.dirname(os.path.abspath(__file__)); J = os.path.join(D, '..', 'jail_kit'); sys.path[:0] = [D, J, os.path.join(D, '..', 'crime_kit')]
from base import *
import base, preview
D = os.path.dirname(os.path.abspath(__file__)) # (base has a D of its own: the jail_kit folder)
a = sys.argv[sys.argv.index('--') + 1:]; T0 = time.time()
def grime(part, tag, p, n, q, d):
    """Rain and dust: darker at the foot of outside walls, streaks under ledges, worn patches on floors. By place: no edges."""
    k = 1.
    if tag in ('ext', 'raw', 'rib'):
        k *= 1 - .16 * math.exp(-max(p.y, 0) / 1.1); s = p.x + p.z; k *= 1 - .10 * max(0, noise.noise(V((s * .35, p.y * .05, 3.1)))) - .06 * max(0, noise.noise(V((s * .09, p.y * .12, 8.4))))
    elif tag in ('floor', 'roof'): k *= 1 + .10 * noise.noise(V((p.x * .06, 1.7, p.z * .06))) + .05 * noise.noise(V((p.x * .21, 4.7, p.z * .21)))
    elif tag in ('in', 'end'): k *= 1 - .07 * math.exp(-max(p.y - .4, 0) / .9) + .04 * noise.noise(V((p.x * .11, p.y * .11, p.z * .11)))
    return tuple(x * k for x in q)
for w in [x for x in a if x in ('cells', 'walls', 'rooms', 'yard', 'bits', 'sign')]:
    b = importlib.import_module('build_' + ('prison_' if w == 'bits' else '') + w); base.P.clear(); base.COL.clear(); base.MARK.clear(); b.build()
    glow = getattr(b, 'GLOW', ()); off = getattr(b, 'OFF', None); parts = [m for m in base.P.values() if m.T]
    json.dump(dict(solid=base.COL, mark=base.MARK), open(os.path.join(D, 'plan_%s.json' % w), 'w'), indent=0)
    if off:
        json.dump({k: list(v) for k, v in off.items()}, open(os.path.join(D, 'off.json'), 'w'), indent=0)
        for m in parts: o = V(off[m.name]); m.T = [([p + o for p in t[0]],) + t[1:] for t in m.T]
    thin = getattr(b, 'THIN', ('Wire', 'Lines')); dull = [m for m in parts if m.name not in glow and m.name not in thin]
    bake(dull, [m for m in parts if m.name not in thin], getattr(b, 'REACH', 2.5 if off else 5.), rays=40, post=grime, weak=dict(ext=.4, raw=.7, body=.7)); print('BAKED', w, round(time.time() - T0, 1))
    info = write_glb(os.path.join(D, b.GROUP + '.glb'), parts, glow=glow); tot = 0
    for m in parts: i = info[m.name]; tot += i['tris']; print('PART %-14s %5d tris %5d verts  size %s' % (m.name, i['tris'], i['verts'], i['size']))
    print('TOTAL', b.GROUP, tot); json.dump(info, open(os.path.join(D, b.GROUP + '.info.json'), 'w'), indent=0)
    if 'noflick' not in a:
        bad = flicker(parts); print('FLICKER', w, len(bad))
        for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:30]: print('  ', k, v)
    if 'noview' not in a:
        mod = types.SimpleNamespace(GLOW={k: 1.4 for k in glow}, COLOR={}, LOOK=getattr(b, 'LOOKS', {}), WORLD=((.62, .72, .86), .75), VIEWS=b.VIEWS, NEAR=.3, FAR=2000)
        def lights(area, point):
            import bpy
            l = bpy.data.lights.new('sun', 'SUN'); l.energy = 2.6; l.angle = .05; o = bpy.data.objects.new('sun', l); bpy.context.scene.collection.objects.link(o); o.rotation_euler = (math.radians(48), math.radians(14), math.radians(-28))
            for p, power in getattr(b, 'LIGHTS', ()): point(p, power, (1, .97, .9), 1.5)
        mod.lights = lights; preview.shots(b.GROUP, parts, mod, D, a)
print('DONE', round(time.time() - T0, 1))
