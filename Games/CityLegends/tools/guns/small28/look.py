"""The materials, made from the shape itself: worn edges where the metal sticks out, dust where it goes in, fine scratches along the use,
oil and fingerprints in the shine. Baked by bake.py. A material = one graph with three outputs: colour, (rough, metal, -), normal."""
import bpy
from shape import MATS


class G:
    """Small helper: g.math('ADD', a, b) and so on; a value or a socket goes in, a socket comes out."""
    def __init__(s, mat):
        mat.use_nodes = True; s.t = mat.node_tree; s.t.nodes.clear(); s.pos = s.n('ShaderNodeTexCoord').outputs['Object']
    def n(s, kind, **k):
        x = s.t.nodes.new(kind)
        for a, v in k.items(): setattr(x, a, v)
        return x
    def put(s, sock, v):
        if hasattr(v, 'is_output') or isinstance(v, bpy.types.NodeSocket): s.t.links.new(v, sock)
        elif v is not None: sock.default_value = (*v, 1) if sock.type == 'RGBA' and len(v) == 3 else v
    def math(s, op, a, b=None, c=None, clamp=False):
        x = s.n('ShaderNodeMath', operation=op, use_clamp=clamp)
        for i, v in enumerate((a, b, c)):
            if v is not None: s.put(x.inputs[i], v)
        return x.outputs[0]
    def add(s, a, b): return s.math('ADD', a, b)
    def mul(s, a, b): return s.math('MULTIPLY', a, b)
    def ramp(s, v, a, b, lo=0., hi=1.):
        """v from a to b (either way round) becomes lo to hi, softly."""
        x = s.n('ShaderNodeMapRange', interpolation_type='SMOOTHSTEP')
        for k, w in zip(('Value', 'From Min', 'From Max', 'To Min', 'To Max'), (v, min(a, b), max(a, b), lo if a < b else hi, hi if a < b else lo)): s.put(x.inputs[k], w)
        return x.outputs[0]
    def noise(s, size, detail=4, stretch=None, rough=.55, turn=None, seed=0.):
        """size = how many per cm; stretch = (x, y along the tool, z) factors."""
        m = s.n('ShaderNodeMapping'); s.put(m.inputs['Vector'], s.pos); m.inputs['Scale'].default_value = stretch or (1, 1, 1); m.inputs['Location'].default_value = (seed, seed * .7, seed * 1.3)
        if turn: m.inputs['Rotation'].default_value = turn
        x = s.n('ShaderNodeTexNoise'); s.put(x.inputs['Vector'], m.outputs[0]); x.inputs['Scale'].default_value = size; x.inputs['Detail'].default_value = detail; x.inputs['Roughness'].default_value = rough; return x.outputs['Fac']
    def ao(s, dist, inside=False, only=False):
        x = s.n('ShaderNodeAmbientOcclusion', samples=24, inside=inside, only_local=only); x.inputs['Distance'].default_value = dist; return x.outputs['AO']
    def mix(s, f, a, b, kind='MIX'):
        x = s.n('ShaderNodeMixRGB', blend_type=kind)
        for i, v in enumerate((f, a, b)): s.put(x.inputs[i], v)
        return x.outputs[0]
    def lerp(s, f, a, b): return s.add(s.mul(a, s.math('SUBTRACT', 1., f)), s.mul(b, f))
    def xyz(s): x = s.n('ShaderNodeSeparateXYZ'); s.put(x.inputs[0], s.pos); return x.outputs
    def done(s, col, rough, metal, height, bev=.035, amount=1., soft=None):
        """height in cm (what the bumps really measure)."""
        x = s.n('ShaderNodeCombineXYZ'); s.put(x.inputs[0], rough); s.put(x.inputs[1], metal)
        nrm = s.n('ShaderNodeBevel', samples=12); nrm.inputs['Radius'].default_value = bev; nrm = nrm.outputs[0]
        if height is not None:
            u = s.n('ShaderNodeBump'); u.inputs['Strength'].default_value = amount; u.inputs['Distance'].default_value = 1.; s.put(u.inputs['Height'], height); s.put(u.inputs['Normal'], nrm); nrm = u.outputs[0]
        p = s.n('ShaderNodeBsdfPrincipled', name='P'); s.put(p.inputs['Base Color'], col); s.put(p.inputs['Roughness'], rough); s.put(p.inputs['Metallic'], metal); s.put(p.inputs['Normal'], nrm)
        for nm, v in (('C', col), ('R', x.outputs[0])): e = s.n('ShaderNodeEmission', name=nm); s.put(e.inputs[0], v)
        s.t.links.new(p.outputs[0], s.n('ShaderNodeOutputMaterial', name='OUT').inputs[0])

    # ---- things every worn tool has
    def edge(s, dist=.13, much=.5, more=0.):
        """1 where metal sticks out and hands and holsters rub it, broken up so it never runs as an even line."""
        e = s.add(s.math('SUBTRACT', 1., s.ao(dist, inside=True, only=True)), more); k = s.add(s.mul(s.noise(1.1, 3, seed=3), .55), s.mul(s.noise(9, 4, seed=8), .45)); return s.ramp(s.add(e, s.mul(s.math('SUBTRACT', k, .5), 1.1)), 1.02 - much, 1.24 - much)
    def scratch(s, many=.5, seed=0.):
        """Hair-fine lines: most along the tool, some across, in patches."""
        a = s.ramp(s.noise(5.5, 1, (9, .09, 9), seed=seed), .70, .735); b_ = s.ramp(s.noise(5.5, 1, (8, .10, 8), turn=(.32, .1, .2), seed=seed + 5), .715, .74); c = s.ramp(s.noise(5., 1, (8, .12, 8), turn=(-.8, .2, -.4), seed=seed + 9), .72, .745)
        return s.mul(s.math('MAXIMUM', a, s.math('MAXIMUM', b_, c)), s.ramp(s.noise(.6, 3, seed=seed + 2), .66 - many * .3, .9 - many * .3))
    def smudge(s): return s.ramp(s.noise(.55, 3, seed=21), .4, .68)
    def dust(s, dist=.35): return s.mul(s.ramp(s.ao(dist), .62, .3), s.ramp(s.noise(1.7, 3, seed=13), .2, .85))


def make(name, fn): m = bpy.data.materials.new(name); MATS.append(m); fn(G(m)); return m


def metal(base, worn, rough=(.3, .44), wear=.5, wr=.26, scr=.5, dusty=.6, grain=.0009, brush=None, edge_d=.13, met=1., tint=None, seed=0., rub=None, flake=0.):
    """A finish on steel: base = the finish, worn = the bare metal under it."""
    def f(g):
        e = g.edge(edge_d, wear, g.ramp(g.mul(g.xyz()[1], -1.), *rub[:2], 0., rub[2]) if rub else 0.); s = g.scratch(scr, seed); d = g.mul(g.dust(), dusty); m = g.smudge(); mott = g.noise(2.4, 5, seed=30 + seed)
        c = g.mix(g.ramp(mott, .3, .72), [v * .90 for v in base], [v * 1.1 for v in base])
        if tint: c = g.mix(g.mul(g.ramp(g.noise(.8, 4, seed=44), .52, .75), .6), c, tint)
        half = g.ramp(e, .0, .5); c = g.mix(g.mul(half, .55), c, [v * .42 + .02 for v in worn]); c = g.mix(g.ramp(e, .45, 1.), c, worn); c = g.mix(g.mul(s, .30), c, [v * .6 for v in worn]); c = g.mix(d, c, (.13, .105, .08))
        fl = g.ramp(g.add(g.noise(.75, 9, seed=51 + seed, rough=.68), g.mul(g.noise(.28, 2, seed=60 + seed), .35)), .80 - flake, .815 - flake) if flake else 0.      # plating worn through, crisp edges
        if flake: c = g.mix(fl, c, g.mix(g.noise(5, 5, seed=70), (.19, .16, .13), (.34, .30, .25)))
        r = g.lerp(m, rough[0], rough[1]); r = g.lerp(fl, r, .46) if flake else r; r = g.add(r, g.mul(g.math('SUBTRACT', g.noise(26, 3, seed=2), .5), .1)); r = g.lerp(e, r, wr); r = g.lerp(g.mul(s, .6), r, .3); r = g.lerp(d, r, .85)
        h = g.mul(g.noise(34, 3, seed=1), grain * 2); h = g.math('SUBTRACT', h, g.mul(s, .0014))
        if flake: h = g.add(h, g.mul(fl, -.0035))
        if brush: h = g.add(h, g.mul(g.noise(3., 2, brush, seed=6), .0022))
        g.done(c, g.math('MINIMUM', r, 1.), g.lerp(d, met, .15), h)
    return f


def wood(dark, light, check=0, diamond=(1.6, 1.0), rough=(.36, .55), line=None):
    """Oiled teak: long pores and rings along the grip (line = its slope dz/dy). check = the pitch of the cut diamonds in cm."""
    def f(g):
        k = line or 0.; x = g.xyz(); z = g.math('ADD', g.mul(x[1], -1.), g.mul(x[2], -k)); v = g.n('ShaderNodeCombineXYZ'); g.put(v.inputs[0], x[0]); g.put(v.inputs[1], z); g.put(v.inputs[2], x[2]); keep, g.pos = g.pos, v.outputs[0]
        ring = g.noise(1.15, 3, (1.4, 1.6, .16), .5, seed=5); r1 = g.math('PINGPONG', g.mul(ring, 9.), .5); r1 = g.mul(r1, 2.); pore = g.ramp(g.noise(9, 2, (2.2, 2.2, .13), seed=7), .60, .70); fine = g.noise(16, 3, (1.5, 1.5, .07), seed=9); g.pos = keep
        c = g.mix(g.ramp(r1, .15, .95), light, dark); c = g.mix(g.mul(g.ramp(fine, .35, .7), .45), c, [q * .55 for q in dark]); c = g.mix(g.mul(pore, .75), c, [q * .28 for q in dark])
        a = g.ao(.35); e = g.edge(.12, .33); h = g.add(g.mul(pore, -.004), g.mul(fine, .0015)); r = g.add(g.lerp(g.smudge(), rough[0], rough[1]), g.mul(pore, .2))
        if check:
            p1 = g.add(g.mul(x[1], diamond[0]), g.mul(x[2], diamond[1])); p2 = g.math('SUBTRACT', g.mul(x[1], diamond[0]), g.mul(x[2], diamond[1])); n = (diamond[0] ** 2 + diamond[1] ** 2) ** .5 * check
            tri = lambda p: g.math('PINGPONG', g.math('DIVIDE', p, n), .5); q = g.mul(g.math('MINIMUM', tri(p1), tri(p2)), 2.); geo = g.n('ShaderNodeNewGeometry'); sep = g.n('ShaderNodeSeparateXYZ'); g.put(sep.inputs[0], geo.outputs['True Normal']); q = g.lerp(g.ramp(g.math('ABSOLUTE', sep.outputs[0]), .82, .94), 1., q); worn = g.ramp(g.noise(.6, 2, seed=17), .42, .7); top = g.lerp(worn, .95, .62); q2 = g.math('MINIMUM', q, top)
            h = g.add(g.mul(h, .5), g.mul(q2, check * .26)); c = g.mix(g.mul(g.ramp(q, .34, .02), .34), c, (.018, .009, .005)); c = g.mix(g.mul(g.ramp(q, .72, .9), .12), c, [min(1, w * 1.5) for w in light]); r = g.add(r, g.ramp(q, .4, .05, 0., .07)); r = g.lerp(g.mul(worn, g.ramp(q, .5, .7)), r, .3)
        c = g.mix(g.mul(e, .6), c, [min(1, w * 1.55) for w in light]); c = g.mix(g.ramp(a, .75, .25, 0., .75), c, (.02, .012, .008)); d = g.mul(g.dust(), .35); c = g.mix(d, c, (.16, .12, .085)); g.done(c, g.math('MINIMUM', r, 1.), 0., h, bev=.05)
    return f


def plastic(base, rough=(.46, .62), grain=.004, wear=.3, light=None, size=22, dusty=.5, scr=.35, edge_d=.1, seam=False):
    """Moulded plastic: fine leather-like grain, rubbed shiny where it is held."""
    def f(g):
        e = g.edge(edge_d, wear); s = g.scratch(scr); d = g.mul(g.dust(), dusty); m = g.smudge(); c = g.mix(g.ramp(g.noise(.9, 3, seed=30), .3, .75), [v * .97 for v in base], [min(1, v * 1.03) for v in base])
        c = g.mix(g.mul(e, .7), c, light or [min(1, v * 1.8 + .02) for v in base]); c = g.mix(g.mul(s, .45), c, light or [min(1, v * 1.7 + .04) for v in base]); c = g.mix(g.ramp(g.ao(.4), .7, .25, 0., .55), c, [v * .3 for v in base]); c = g.mix(d, c, (.15, .125, .1))
        r = g.lerp(m, rough[0], rough[1]); r = g.lerp(e, r, rough[0] * .8); r = g.lerp(d, r, .9); v = g.n('ShaderNodeTexVoronoi', feature='SMOOTH_F1'); v.inputs['Scale'].default_value = size; g.put(v.inputs['Vector'], g.pos)
        h = g.add(g.mul(v.outputs['Distance'], grain), g.mul(s, -.002))
        if seam: line = g.ramp(g.math('ABSOLUTE', g.xyz()[0]), .045, .018); h = g.add(h, g.mul(line, -.03)); c = g.mix(g.mul(line, .8), c, (.06, .045, .02))      # where the two halves of the shell meet
        g.done(c, r, 0., h, bev=.05)
    return f


def flat(col, rough=.5, met=0.):
    """Paint dots and dark insides."""
    def f(g): g.done(g.mix(g.noise(6, 4), [v * .75 for v in col], [min(1, v * 1.2) for v in col]), g.lerp(g.noise(8, 3, seed=4), rough - .1, min(1., rough + .1)), met, None)
    return f
