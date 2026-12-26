"""blender -b --factory-startup --python tools/jail_kit/run.py -- shell|inside|bits|jobs|all [noview] [only=front,back]
Builds, bakes the soft corner shadows, checks, writes the .glb and its pictures here, and plan.json (solid boxes and marks)."""
import sys, os, json, time
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', 'crime_kit')]
from base import *
import base, build_shell, build_inside, build_bits, build_jobs, preview, types
a = sys.argv[sys.argv.index('--') + 1:]; what = [w for w in ('shell', 'inside', 'bits', 'jobs') if w in a or 'all' in a]; T0 = time.time()
def make(b): base.P.clear(); base.COL.clear(); base.MARK.clear(); b.build(); return dict(base.P), list(base.COL), dict(base.MARK)
S, cs, ms = make(build_shell); I, ci, mi = make(build_inside); B, cb, mb = make(build_bits); J, cj, mj = make(build_jobs)
json.dump(dict(solid=cj, mark=mj), open(os.path.join(D, 'plan_jobs.json'), 'w'), indent=0)
# a mesh name can be in both: the shell keeps its own piece, the inside gets "In" in front
I = {('In' + n if n in S else n): m for n, m in I.items()}
for n, m in I.items(): m.name = n
json.dump(dict(solid=cs + ci, mark={**ms, **mi}), open(os.path.join(D, 'plan.json'), 'w'), indent=0)
GLOW = ('Tubes', 'LampGlass', 'CamEye', 'GlassLit'); FLATS = ('Ground', 'Lawn', 'Lines', 'InLines')
OUT = ('Render', 'Concrete', 'Paving', 'YardGround', 'Ground', 'Lawn')
def grime(part, tag, p, n, q, d):
    """Rain and dust: darker at the foot of outside walls, streaks under the ledges, worn patches on the ground. By place, so it has no edges."""
    k = 1.
    if tag in ('ext', 'raw', 'rib'):
        k *= 1 - .16 * math.exp(-max(p.y, 0) / 1.1); s = p.x + p.z; k *= 1 - .10 * max(0, noise.noise(V((s * .35, p.y * .05, 3.1)))) - .06 * max(0, noise.noise(V((s * .09, p.y * .12, 8.4))))
    elif tag in ('floor', 'roof'): k *= 1 + .10 * noise.noise(V((p.x * .06, 1.7, p.z * .06))) + .05 * noise.noise(V((p.x * .21, 4.7, p.z * .21)))
    elif tag in ('in', 'end'): k *= 1 - .07 * math.exp(-max(p.y - .4, 0) / .9) + .04 * noise.noise(V((p.x * .11, p.y * .11, p.z * .11)))
    return tuple(x * k for x in q)
VIEW = dict(
  shell=[('front', (0, 34, -150), (0, 12, 60), 62, None, (), (1500, 640)), ('back', (0, 60, 300), (0, 8, 80), 50, None, (), (1500, 760)), ('side', (-250, 50, 60), (0, 8, 70), 50, None, (), (1500, 700)), ('threequarter', (-150, 82, -120), (0, 4, 62), 48, None, (), (1600, 950)),
         ('top', (0, 330, 58), (0, 0, 58.1), 40, None, (), (1300, 1300)), ('porch', (-34, 7, 14), (-10, 9, 60), 62, None, (), (1400, 850)), ('garage', (-52, 7, 26), (-78, 6, 66), 62, None, (), (1400, 850)), ('tower', (52, 9, 104), (92, 22, 146), 60, None, (), (1100, 1000)), ('gate', (52, 6, 26), (76, 9, 66), 62, None, (), (1400, 850)), ('roofs', (-70, 34, 172), (-40, 10, 104), 58, None, (), (1400, 850))],
  inside=[('front', (0, 150, -70), (0, 0, 88), 45, None, ('Ceiling', 'YardRoof'), (1500, 950)), ('back', (0, 150, 240), (0, 0, 92), 45, None, ('Ceiling', 'YardRoof'), (1500, 950)), ('side', (-200, 120, 90), (-10, 0, 98), 42, None, ('Ceiling', 'YardRoof'), (1500, 950)), ('threequarter', (-130, 110, -10), (-12, 0, 98), 45, None, ('Ceiling', 'YardRoof'), (1500, 950)),
          ('lobby', (18, 8.6, 60), (-16, 3.6, 78), 74, None, (), (1400, 850)), ('hall', (20, 8.6, 88), (-20, 3.5, 94), 74, None, (), (1400, 850)), ('cell', (-22, 7, 112), (-44, 4, 104), 74, None, (), (1400, 850)), ('corridor', (-24, 8, 149), (-27, 4, 104), 74, None, (), (1400, 850)), ('bay', (-54, 8, 63), (-84, 3, 92), 74, None, (), (1400, 850)), ('yard', (30, 14, 104), (-14, 4, 136), 66, None, (), (1400, 850)), ('locker', (-36, 8.4, 60), (-44, 3, 90), 74, None, (), (1100, 850))],
  bits=[('front', (6, 9, -62), (6, 6, 0), 46, None, (), (1500, 650)), ('back', (6, 9, 66), (6, 6, 0), 46, None, (), (1500, 650)), ('side', (72, 9, 6), (34, 5, 0), 44, None, (), (1300, 750)), ('threequarter', (-14, 22, -48), (10, 5, 0), 50, None, (), (1500, 800)), ('truck', (56, 14, 34), (34, 4, 2), 42, None, (), (1300, 850)), ('cam', (-29, 15.5, -7), (-25, 14.4, 0), 40, None, (), (1000, 700))],
  jobs=[('front', (-217, 26, -120), (-217, 8, 30), 52, None, (), (1600, 640)), ('back', (-217, 60, 190), (-217, 6, 30), 46, None, (), (1500, 760)), ('side', (-40, 40, 20), (-200, 6, 26), 44, None, (), (1500, 700)), ('threequarter', (-120, 46, -70), (-208, 5, 22), 48, None, (), (1600, 950)), ('taxi', (-160, 8, -22), (-184, 6, 16), 66, None, (), (1500, 850)), ('roof', (-150, 9, -6), (-172, 13, 14), 50, None, (), (1300, 850)), ('dock', (-222, 9, 0), (-254, 6, 30), 62, None, (), (1500, 850))])
LOOKS = dict(Glass=(.12, 0), InGlassDark=(.12, 0), InGlass=(.1, 0), Steel=(.5, .1), Bars=(.45, .2), Lobby=(.3, 0), Tanks=(.4, 0))
for w in what:
    ps = {'shell': S, 'inside': I, 'bits': B, 'jobs': J}[w]; parts = [m for m in ps.values() if m.T]; block = parts if w == 'jobs' else [m for d in (S, I) for m in d.values() if m.name not in ('InGlass', 'Wire', 'Lines', 'InLines')] if w != 'bits' else parts
    if w == 'bits':
        for m in parts:                                                   # laid out side by side
            o = V(build_bits.OFF[m.name]); m.T = [([p + o for p in t[0]],) + t[1:] for t in m.T]
    dull = [m for m in parts if m.name not in GLOW and m.name not in ('Wire', 'Lines', 'InLines', 'InGlass')]
    bake(dull, block, 5. if w != 'bits' else 2.5, rays=40 if w != 'bits' else 48, post=grime, weak=dict(ext=.4, raw=.7, body=.7)); print('BAKED', w, round(time.time() - T0, 1))
    G = {'shell': 'Station', 'inside': 'StationInside', 'bits': 'StationBits', 'jobs': 'JobYard'}[w]; info = write_glb(os.path.join(D, G + '.glb'), parts, glow=GLOW); tot = 0
    for m in parts: i = info[m.name]; tot += i['tris']; print('PART %-12s %5d tris %5d verts  size %s' % (m.name, i['tris'], i['verts'], i['size']))
    print('TOTAL', G, tot); json.dump(info, open(os.path.join(D, G + '.info.json'), 'w'), indent=0)
    if 'noflick' not in a:
        bad = flicker(parts); print('FLICKER', w, len(bad))
        for k, v in sorted(bad.items(), key=lambda q: -q[1][0])[:30]: print('  ', k, v)
    if 'noview' not in a:
        mod = types.SimpleNamespace(GLOW={k: 1.4 for k in GLOW}, COLOR={}, LOOK=LOOKS, WORLD=((.62, .72, .86), .75), VIEWS=VIEW[w])
        def lights(area, point):
            import bpy
            l = bpy.data.lights.new('sun', 'SUN'); l.energy = 2.6; l.angle = .05; o = bpy.data.objects.new('sun', l); bpy.context.scene.collection.objects.link(o); o.rotation_euler = (math.radians(48), math.radians(14), math.radians(-28))
            if w == 'inside':
                for n, m in mi.items():
                    if n.startswith('Tube'): point(m['p'], 420, (1, .97, .9), 1.5)
        mod.lights = lights; preview.shots(G, parts, mod, D, a)
print('DONE', round(time.time() - T0, 1))
