"""long28/mats.py: the materials, all computed in the gun's own space (units), so grain and scratches run on over every seam.
Each maker gives (colour, roughness, metalness, height in units); bake.py turns them into the four pictures. Colours are linear."""
import bpy, math

class S:
    """A node output you can calculate with."""
    t = None
    def __init__(s, o): s.o = o
    def _m(op, clamp=False):
        def f(a, b=None, c=None):
            n = S.t.nodes.new('ShaderNodeMath'); n.operation = op; n.use_clamp = clamp
            for i, v in enumerate((a, b, c)):
                if v is None: continue
                if isinstance(v, S): S.t.links.new(v.o, n.inputs[i])
                else: n.inputs[i].default_value = v
            return S(n.outputs[0])
        return f
    __add__ = __radd__ = _m('ADD'); __mul__ = __rmul__ = _m('MULTIPLY'); __sub__ = _m('SUBTRACT'); __truediv__ = _m('DIVIDE'); __pow__ = _m('POWER')
    def __rsub__(a, b): return S._sub(b, a)
    _sub = _m('SUBTRACT'); sin = _m('SINE'); abs = _m('ABSOLUTE'); sqrt = _m('SQRT'); min = _m('MINIMUM'); max = _m('MAXIMUM'); clamp = _m('ADD', True); frac = _m('FRACT')
    _m = staticmethod(_m)

def node(kind, **k):
    n = S.t.nodes.new(kind)
    for a, v in k.items():
        if a.startswith('i_'):
            s = n.inputs[a[2:].replace('_', ' ')]
            if isinstance(v, S): S.t.links.new(v.o, s)
            else: s.default_value = v
        else: setattr(n, a, v)
    return n
def step(x, a, b):
    n = node('ShaderNodeMapRange', interpolation_type='SMOOTHSTEP', i_Value=x, i_From_Min=a, i_From_Max=b); return S(n.outputs[0])
def vec(x, y, z): return S(node('ShaderNodeCombineXYZ', i_X=x, i_Y=y, i_Z=z).outputs[0])
def noise(v, detail=3., rough=.55, dist=0.): return S(node('ShaderNodeTexNoise', i_Vector=v, i_Scale=1., i_Detail=detail, i_Roughness=rough, i_Distortion=dist).outputs[0])
def mix(a, b, f):
    n = S.t.nodes.new('ShaderNodeMixRGB')
    for i, v in ((0, f), (1, a), (2, b)):
        if isinstance(v, S): S.t.links.new(v.o, n.inputs[i])
        else: n.inputs[i].default_value = v if i == 0 else (*v, 1)
    return S(n.outputs[0])
def gain(c, k):      # colour times a number
    g = vec(k, k, k); n = S.t.nodes.new('ShaderNodeMixRGB'); n.blend_type = 'MULTIPLY'; n.inputs[0].default_value = 1
    if isinstance(c, S): S.t.links.new(c.o, n.inputs[1])
    else: n.inputs[1].default_value = (*c, 1)
    S.t.links.new(g.o, n.inputs[2]); return S(n.outputs[0])

class Space:
    """What every material needs to know about the spot: place, part, corners, edges."""
    def __init__(s):
        c = S(node('ShaderNodeTexCoord').outputs['Object']); q = node('ShaderNodeSeparateXYZ', i_Vector=c); s.x, y, zz = [S(o) for o in q.outputs]; s.z = y * -1; s.y = zz * -1      # units, as in geo.py
        s.part = S(node('ShaderNodeAttribute', attribute_name='part').outputs['Fac'])
        n = node('ShaderNodeSeparateXYZ', i_Vector=S(node('ShaderNodeNewGeometry').outputs['Normal'])); s.nx, s.ny, s.nz = [S(o) for o in n.outputs]
        a = lambda d, inside, k: S(node('ShaderNodeAmbientOcclusion', samples=k, inside=inside, only_local=False, i_Distance=d).outputs['AO'])
        s.ao = a(22., False, 24); s.tight = a(4.5, False, 16); e, w = 1 - a(1.7, True, 24), 1 - a(4.5, True, 16); s.edge = e * (1 - step(e, .60, .72)); s.wide = w * (1 - step(w, .64, .78))      # over .6 = another piece lies right behind, that is no edge
        s.o = s.part * 37.7      # every part gets its own piece of the noise
    def v(s, kz, ky, kx=None, o=0.): return vec(s.x * (kx or ky) + s.o + o, s.y * ky + o, s.z * kz + s.o)

def scratches(p, amount=.5):
    """Thin straight lines in three directions, broken up by a second noise."""
    out = None
    for i, (az, ay) in enumerate(((1, .12), (.93, -.36), (.45, .9))):
        u, w = p.z * az + p.y * ay, p.z * -ay + p.y * az; n = noise(vec(p.x * .02 + 3.1 * i, w * 1.5 + p.o, u * .018 + 7 * i), 1, .4); b = noise(vec(p.x * .05, w * .05 + i * 9, u * .035 + p.o), 2)
        l = step((n - .5).abs(), .010, .0) * step(b, .60 - .1 * amount, .74); out = l if out is None else out.max(l)
    return out
def smudge(p): return step(noise(p.v(.035, .045), 4, .6, .6), .35, .68)
def dirt(p, col, ro, me, amount=1.):
    """Dust and old oil where parts meet; soft shade of the shape itself."""
    d = step(p.tight, .72, .30) * step(noise(p.v(.16, .16), 3), .30, .62) * (.62 * amount)
    c = mix(col, (.075, .060, .046), d); shade = .52 + .48 * step(p.ao, .12, .82); return gain(c, shade), ro * (1 - d) + d * .82, me * (1 - d * .8)

def black(tone=(.052, .052, .054), wear=1.1, ro=.38, bare=(.40, .39, .37), brown=.5):
    """Blued steel: never even, brown where hands and years were, bright only on edges that rub."""
    def f(p):
        big = noise(p.v(.018, .03), 3); fine = noise(p.v(.5, .7), 3, .65); s = scratches(p, wear)
        c = gain(tone, .82 + big * .38 + (fine - .5) * .35); c = mix(c, (.085, .056, .036), step(noise(p.v(.03, .05, o=5.), 4, .62), .52, .74) * .55 * brown)
        n = noise(p.v(.10, .13, o=2.), 4, .68); thin = step(p.wide, .10, .50) * step(n * .5 + fine * .5, .46, .62) * (.14 * wear)
        e = step(p.edge + (n - .5) * .62 * wear, .30, .52) * step(p.tight, .35, .75) * (.80 * min(1, wear)); w = e.max(thin).max(s * (.42 * wear))
        c = mix(c, bare, w); r = ro + (smudge(p) - .5) * .12 + (fine - .5) * .20; r = r * (1 - w) + w * .33; col, r, m = dirt(p, c, r, S(node('ShaderNodeValue').outputs[0]) * 0 + 1.)
        return col, r, m, (fine - .5) * .005 - s * .006 - e * .02
    return f

def steel(tone=(.40, .395, .385), ro=.30, axis='z'):
    """Bare steel that slides: fine lines along its way, a little brown."""
    def f(p):
        l = noise(p.v(.02, 2.2) if axis == 'z' else p.v(2.2, .02), 2, .6); b = noise(p.v(.05, .06), 4, .6); c = gain(tone, .66 + l * .5); c = mix(c, (.12, .085, .06), step(b, .50, .76) * .6)
        r = ro + (l - .5) * .3 + (smudge(p) - .5) * .16; col, r, m = dirt(p, c, r, S(node('ShaderNodeValue').outputs[0]) * 0 + 1., 1.2); return col, r, m, (l - .5) * .025
    return f

def wood(dark, mid, light, axis='z', ro=.36, ring=1., pore=1.):
    """Real wood: growth rings cut lengthways, dark streaks, short open pores along the grain, oil rubbed in, dents and rubbed edges."""
    def f(p):
        u, a, b = (p.z, p.y, p.x) if axis == 'z' else (p.y * .94 + p.z * .34, p.z * .94 - p.y * .34, p.x); V = lambda ku, ka, o=0.: vec(b * ka + p.o + o, a * ka + o, u * ku + p.o)
        wob = noise(V(.011, .020), 3, .5); r = ((a - 46.) * (a - 46.) + (b + 30.) * (b + 30.) * 1.7).sqrt() + (wob - .5) * 34 + (noise(V(.045, .10), 2) - .5) * 3.2
        ph = r * (1.25 * ring); line = (ph.sin() * .5 + .5) ** 2.4; line2 = ((ph * .31 + 1.3).sin() * .5 + .5) ** 1.6; hair = noise(V(.014, 1.5), 4, .70); flame = noise(V(.016, .055, 4.), 3, .55)
        t = (.70 - line * .24 - line2 * .20 + (hair - .5) * 1.05 + (flame - .5) * 1.0).clamp(0.); rip = (noise(vec(b * .05, a * .06 + p.o, u * .30), 2) - .5) * .22      # the silk that shows across padauk
        c = mix(mix(dark, mid, step(t, .05, .46)), light, step(t + rip, .48, .98)); c = mix(c, dark, step(noise(V(.009, .15, 8.), 4, .62), .58, .74) * .62)      # the near-black streaks
        po = step(noise(V(.085, 1.35, 3.), 2, .5), .64, .73) * pore; c = gain(c, 1 - po * .58)
        n = noise(p.v(.07, .09), 4, .65); rub = step(p.wide + (n - .5) * .5, .34, .70) * step(p.tight, .4, .8); c = mix(c, gain(light, .80 + n * .4), rub * .38)
        dent = step(noise(vec(p.x * .05, p.y * .15 + p.o, p.z * .07), 1), .69, .80); s = scratches(p, .3); c = gain(c, 1 - dent * .45 - s * .30); c = gain(c, .82 + noise(p.v(.02, .02, o=11.), 2) * .36)
        g = step(p.tight, .85, .45) * .55; c = mix(c, (.018, .010, .007), g); shade = .55 + .45 * step(p.ao, .12, .82)
        rr = ro + (smudge(p) - .5) * .20 + (hair - .5) * .18 + po * .28 + rub * .10 + s * .15 + g * .3; return gain(c, shade), rr, S(node('ShaderNodeValue').outputs[0]) * 0, (hair - .5) * .05 - po * .07 - dent * .16 - s * .03
    return f

def checkered(base, inside):
    """Cut diamonds where the hand holds: inside(p) = 1 there."""
    def f(p):
        c, r, m, h = base(p); k = inside(p); w = lambda u: ((u * .30).frac() - .5).abs() * 2; g = w(p.z * .8 + p.y * .6 + 900.).max(w(p.z * -.8 + p.y * .6 + 900.)); line = step(g, .66, .92) * k
        return gain(c, 1 - line * .60), r + line * .18 + k * .05, m, h - line * .55
    return f

def plastic(col, ro=.42):
    def f(p):
        n = noise(p.v(.10, .12), 4, .6); rib = ((p.z * 1.6).sin() * .5 + .5) ** 3.; c = gain(col, .72 + n * .5 - rib * .12); s = scratches(p, .8); c = mix(c, (.45, .22, .18), s * .3); z = S(node('ShaderNodeValue').outputs[0]) * 0; c, r, m = dirt(p, c, ro + (smudge(p) - .5) * .2, z); return c, r, m, rib * -.05
    return f

def grip_spot(p):
    d = p.z - (p.y * .36 + 5.); return step(d.abs(), 13.5, 12.5) * step((p.y - 2.).abs(), 33., 32.)

def brass(p):
    n = noise(p.v(.12, .14), 4, .65); c = mix((.50, .31, .10), (.15, .085, .035), step(n, .40, .70) * .8); c = mix(c, (.72, .50, .22), step(p.edge + (n - .5) * .4, .28, .5) * .7); col, r, m = dirt(p, c, .32 + (n - .5) * .35, S(node('ShaderNodeValue').outputs[0]) * 0 + 1., 1.4); return col, r, m, (n - .5) * .08

def rubber(p):
    n = noise(p.v(.9, .9), 3, .7); big = noise(p.v(.03, .04), 3); c = gain((.020, .020, .021), .7 + big * .8); w = step(p.edge + (n - .5) * .5, .30, .6); c = mix(c, (.075, .072, .068), w * .6); col, r, m = dirt(p, c, .70 + (n - .5) * .25 - smudge(p) * .10, S(node('ShaderNodeValue').outputs[0]) * 0, 1.3); return col, r, m, (n - .5) * .22

def hole(p): z = S(node('ShaderNodeValue').outputs[0]) * 0; return gain((.010, .010, .011), z + 1.), z + .75, z + .3, z

PADAUK = ((.022, .0060, .0048), (.098, .0170, .0085), (.235, .0480, .0175)); WALNUT = ((.020, .0095, .0055), (.078, .032, .0145), (.170, .078, .034))
ALL = dict(rib=black(wear=.42, bare=(.24, .235, .225)), blued=black(), cover=black((.062, .061, .062), 1.25, .37, brown=.75), mag=black((.052, .053, .057), 1.3, .36, brown=.55), park=black((.054, .054, .054), .8, .52, brown=.4), steel=steel(), padauk=wood(*PADAUK), padauk_v=wood(*PADAUK, axis='y'),
           walnut=wood(*WALNUT, ring=.8), walnut_v=wood(*WALNUT, axis='y', ring=.8), brass=brass, rubber=rubber, hole=hole, hull=plastic((.30, .018, .014)), poly=plastic((.022, .022, .023), .55), walnut_c=checkered(wood(*WALNUT, ring=.8), grip_spot))

def material(name):
    """One Blender material: the node 'OUT' carries the wanted thing (see bake.py)."""
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); S.t = t; c, r, me, h = ALL[name](Space())
    b = node('ShaderNodeBump', i_Strength=1., i_Distance=1., i_Height=h); d = node('ShaderNodeBsdfDiffuse', i_Normal=S(b.outputs[0])); e = node('ShaderNodeEmission'); o = node('ShaderNodeOutputMaterial'); img = node('ShaderNodeTexImage'); t.nodes.active = img
    m['x'] = 1; return dict(m=m, img=img, out=o, emit=e, bsdf=d, color=c, rough=r, metal=me)
