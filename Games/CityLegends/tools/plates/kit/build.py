"""build.py: the 3D number plate, second version (27 Dec 2026, owner: "the license plate looks abit fake"). Measured on 8 real plates, see
the vault note "2026-12-27 Number plate - real one against ours.md". What makes it real: only the flat top of a letter is white, the
soft slope round it has the colour of the sheet and catches the light; slim even strokes; the metal rises 1.2 mm, not 4; no plastic
frame, a thin folded sheet in front of a smaller dark holder; two flat screws in slots; seals and RTA pressed without paint.

    python tools/plates/kit/build.py [folder]   -> PlatePieces3.glb (+ the AT line in PlatePlace.luau), plate_*.png (paint.py),
                                                   PlateKit3.glb (two whole plates with pictures, for the gate and look.py)
Units: mm; x right as you read it, y up, z towards the reader. 1 mm = 0.003 studs. All pieces share one set of pictures (layout.py):
where the colour picture is see-through the MeshPart's own Color shows, so black and red are the same pieces."""
import math, os, re, sys
import numpy as np
from scipy import ndimage as nd
import shapely
from shapely.geometry import Polygon, box
import glyphs
from layout import *

HERE = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/')
uv = lambda x, y: (x / N, y / N)
TOL = .035                                          # mm a side may be off the true curve (owner's close-up, 27 Dec: at .14 the 8 and 3 had corners)
on_field = lambda x, y: uv((x + W / 2) * K, (H / 2 - y) * K)


class M:
    def __init__(s, name): s.name, s.V, s.N, s.T, s.C, s.F = name, [], [], [], [], []
    def v(s, p, n, t=(0, 0), c=(255, 255, 255)):
        L = math.sqrt(sum(q * q for q in n)) or 1; s.V.append(tuple(map(float, p))); s.N.append(tuple(q / L for q in n)); s.T.append(t); s.C.append(tuple(c)); return len(s.V) - 1
    def tri(s, a, b, c):
        A, B, C = (np.array(s.V[i]) for i in (a, b, c)); n = np.cross(B - A, C - A)
        if np.linalg.norm(n) < 1e-7: return
        s.F.append((a, b, c) if np.dot(n, sum(np.array(s.N[i]) for i in (a, b, c))) >= 0 else (a, c, b))
    def strip(s, A, B):
        """two rows of the same length, first point repeated at the end"""
        for i in range(len(A) - 1): s.tri(A[i], A[i + 1], B[i + 1]); s.tri(A[i], B[i + 1], B[i])
    def add(s, o, x=0., y=0.):
        k = len(s.V); s.V += [(p[0] + x, p[1] + y, p[2]) for p in o.V]; s.N += o.N; s.T += o.T; s.C += o.C; s.F += [tuple(i + k for i in f) for f in o.F]


def outline(d, n, sharp=.8):
    """the sheet's outline moved in by d, first point repeated: [(x, y, nx, ny, length so far)]"""
    w, h, r = W / 2 - d, H / 2 - d, max(R - d, sharp); P = []
    for cx, cy, a0 in ((w - r, h - r, 0), (-w + r, h - r, 90), (-w + r, -h + r, 180), (w - r, -h + r, 270)):
        for i in range(n + 1): a = math.radians(a0 + 90 * i / n); P.append((cx + r * math.cos(a), cy + r * math.sin(a), math.cos(a), math.sin(a)))
    P.append(P[0]); L, out = 0., []
    for i, p in enumerate(P):
        L += math.dist(p[:2], P[i - 1][:2]) if i else 0; out.append((*p, L))
    return out


def ramp(L, v):
    """a place on the slope picture: v 0 = foot, 1 = at the white"""
    x, y, w, h = RAMP; return uv(x + (L * .72) % 1000 + 8, y + 2 + (h - 4) * (1 - v))


def fill(m, g, z, tex, c=(255, 255, 255)):
    idx = {}
    def at(p):
        k = (round(p[0], 4), round(p[1], 4))
        if k not in idx: idx[k] = m.v((*p, z), (0, 0, 1), tex(*p), c)
        return idx[k]
    for t in shapely.constrained_delaunay_triangles(g).geoms: m.tri(*[at(p) for p in list(t.exterior.coords)[:3]])


def even(ring, tol, turn=30.):
    """a dense ring -> few points in even steps: never more than tol mm off the curve, never more than 'turn' degrees from side to side;
    steps change slowly with the bend, straight sides stay one piece. [(x, y)], [outward (nx, ny)], first point repeated"""
    ln = shapely.LineString(ring.coords); n = max(64, int(ln.length / .05)); h = ln.length / n
    F = shapely.get_coordinates(shapely.line_interpolate_point(ln, (np.arange(n) + .5) * h)); T = np.roll(F, -1, 0) - np.roll(F, 1, 0); a = np.unwrap(np.arctan2(T[:, 1], T[:, 0])); full = round((a[-1] - a[0]) / (2 * math.pi)) * 2 * math.pi
    lin = np.arange(n) * full / n; bend = lambda w: (lambda q: (q, np.abs(np.gradient(np.concatenate([q[-3:] - full, q, q[:3] + full]))[3:-3]) / h))(nd.gaussian_filter1d(a - lin, w / h, mode='wrap') + lin)
    (a, k), (_, wide) = bend(.08), bend(.7); tight = nd.gaussian_filter1d(nd.maximum_filter1d((k > .2).astype(float), int(1.6 / h) | 1, mode='wrap'), .2 / h, mode='wrap'); fine = k; k = k * tight + wide * (1 - tight)      # (big curves: read the bend over a wider piece, it is calmer)
    bent = nd.binary_closing(np.concatenate([fine > .004] * 3), iterations=int(.5 / h))[n:2 * n]; rho = np.where(bent, np.maximum(np.sqrt(k / (8 * tol)), k / math.radians(turn)), 0); rho = np.where(bent, nd.gaussian_filter1d(rho, .5 / h, mode='wrap'), 0)
    cut = [q for q in range(n) if bent[q] != bent[q - 1]] or [0]; pick = []
    for q, e in zip(cut, cut[1:] + [cut[0] + n]):
        I = np.arange(q, e) % n; pick.append(q)
        if bent[I[len(I) // 2]]: S = np.cumsum(rho[I]) * h; N_ = max(1, math.ceil(S[-1] - .05)); pick += [q + int(np.searchsorted(S, S[-1] * t / N_)) for t in range(1, N_)]
    pick = np.array(pick + pick[:1]) % n; return F[pick], np.stack([np.sin(a[pick]), -np.cos(a[pick])], 1)


def letter(m, c, size, ox=0., oy=0., slope=SLOPE, high=EMBOSS, tol=TOL):
    g = shapely.geometry.polygon.orient(glyphs.poly(c, *size), 1.); R = [even(r, tol) for r in (g.exterior, *g.interiors)]; keep = Polygon(R[0][0], [r[0] for r in R[1:]])
    # the white top, cut out of the white sheet at another place for every letter
    i = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-'.index(c); sx, sy, sw, sh = WHITE
    cx, cy = sx + 66 + (i * 151) % (sw - 132), sy + 115 + (i * 67) % (sh - 229)
    fill(m, shapely.affinity.translate(keep, ox, oy), high, lambda x, y: uv(cx + (x - ox) * K, cy - (y - oy) * K))
    # the slope: one row from the white's edge down to the sheet; the soft shoulder and foot are in the normal picture (paint.py). Every
    # ring runs with the metal on its left, so the picture's up is "towards the white" everywhere
    for P, D in R:
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); up, lo = [], []
        for p, d, l in zip(P, D, L):
            free = lambda s: g.distance(shapely.Point(p + d * s)) >= s - .03; s = slope
            if not free(s):                                 # (in a tight corner two slopes meet: the foot stops exactly there)
                a, b = .2, slope
                for _ in range(12): s = (a + b) / 2; a, b = (s, b) if free(s) else (a, s)
            up.append(m.v((ox + p[0], oy + p[1], high), (*(d * LEAN[1]), math.sqrt(1 - LEAN[1] ** 2)), ramp(l + i * 29, 1.))); lo.append(m.v((ox + p[0] + d[0] * s, oy + p[1] + d[1] * s, 0), (*(d * LEAN[0]), math.sqrt(1 - LEAN[0] ** 2)), ramp(l + i * 29, 0.)))
        m.strip(up, lo)


def holder(m, back=True, c=((255,) * 3, (255,) * 3)):
    """behind the sheet: a smaller dark holder and the bracket into the bumper"""
    T = lambda x, y: uv(DARK[0] + 8 + (x + W / 2) * 1.3, DARK[1] + 8 + (y + H / 2) * .28)
    O = outline(15, 1); A = [m.v((p[0], p[1], -13), (p[2], p[3], 0), T(*p[:2]), c[0]) for p in O]; B = [m.v((p[0], p[1], -1.0), (p[2], p[3], 0), T(*p[:2]), c[0]) for p in O]; m.strip(A, B)
    P = [m.v((p[0], p[1], -13), (0, 0, -1), T(*p[:2]), c[0]) for p in O[:-1]]
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])
    P = [m.v((p[0], p[1], -1.0), (0, 0, -1), T(*p[:2]), c[0]) for p in outline(0, 1)[:-1]]                       # (the sheet from behind)
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])
    x, y0, y1 = 92, -40, 34
    for a, b, n in (((x, y1), (-x, y1), (0, 1)), ((-x, y1), (-x, y0), (-1, 0)), ((-x, y0), (x, y0), (0, -1)), ((x, y0), (x, y1), (1, 0))):
        v = [m.v((*p, z), (*n, 0), T(*p), c[0]) for p, z in ((a, -13), (b, -13), (b, -62), (a, -62))]; m.tri(v[0], v[1], v[2]); m.tri(v[0], v[2], v[3])


def sheet(m, words):
    n = 10; b0, b1, b2 = BAND
    O = [outline(d, n) for d in (0, 0, b0, b1, b2)]
    row = lambda o, z, lean, v, s=1: [m.v((p[0], p[1], z), (p[2] * lean * s, p[3] * lean * s, math.sqrt(max(.01, 1 - lean * lean))), ramp(p[4] * .9 if s > 0 else 1000 - p[4] * .9, v)) for p in o]
    m.strip(row(O[0], -1.0, .99, .1), row(O[1], .1, .92, .1)); m.strip(row(O[1], .1, .72, .1), row(O[2], EMBOSS, .45, 1.))
    flat = lambda o: [m.v((p[0], p[1], EMBOSS), (0, 0, 1), on_field(*p[:2])) for p in o]; m.strip(flat(O[2]), flat(O[3]))
    m.strip(row(O[3], EMBOSS, LEAN[1], 1., -1), row(O[4], 0, LEAN[0], 0., -1))
    g = Polygon([p[:2] for p in O[4]])
    if words:                                                  # (RTA has its own patch of the picture)
        x, y, w, h = RTA; q = box(x - w / 2, y - h / 2, x + w / 2, y + h / 2); g = g.difference(q); px, py, pw, ph = RTAP
        fill(m, q, 0., lambda a, b: uv(px + (a - x + w / 2) / w * pw, py + (y + h / 2 - b) / h * ph))
        for c, X in REGION: letter(m, c, (glyphs.SMALL[0], glyphs.SMALL[1], glyphs.SMALL[2]), X, REGION_Y, 2.0, 1.0)
        letter(m, '-', glyphs.BIG, DASH_X, BIG_Y)
    fill(m, g, 0., on_field); holder(m); return m


def turned(m, x, y, pic, prof, n=24):
    """a screw: prof = [(radius, height, lean outwards)], flat on top; picture from the front"""
    px, py = BOLT[pic]; k = BOLT_PX / BOLT_MM; T = lambda a, b: uv(px + BOLT_PX / 2 + a * k, py + BOLT_PX / 2 - b * k); rows = []
    for r, z, lean in prof: rows.append([m.v((x + r * math.cos(a), y + r * math.sin(a), z), (math.cos(a) * lean, math.sin(a) * lean, math.sqrt(1 - lean * lean)), T(min(r, 12.8) * math.cos(a), min(r, 12.8) * math.sin(a))) for a in (2 * math.pi * i / n for i in range(n + 1))])
    for A, B in zip(rows, rows[1:]): m.strip(A, B)
    P = rows[-1][:-1]
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])


WASHER = [(8.8, 0, .97), (8.7, .9, .75), (8.3, 1.1, .05), (5.9, 1.1, .05)]
def screws(name, left, right):
    m = M(name)
    for (x, y), kind in zip(BOLTS, (left, right)):
        if kind == 'cross': turned(m, x, y, 0, WASHER + [(5.75, 1.1, .95), (5.3, 2.2, .75), (3.6, 2.9, .28)])
        if kind == 'cap': turned(m, x, y, 1, [(9.4, 0, .97), (9.3, 1.5, .85), (8.6, 2.2, .45), (6.8, 2.4, .06)])
        if kind == 'old': turned(m, x + 2, y + .8, 2, [(4.9, 0, .97), (4.7, 1.0, .8), (3.2, 1.9, .3)])
    return m


# ---- the cheap one for street cars far away: corner colours, no pictures, its number is drawn (Plates.draw)
SKIN = {'': ((26, 27, 29), (36, 37, 40)), 'Taxi': ((122, 12, 18), (170, 18, 27))}


def plain(kind):
    m = M('Plain' + kind); dark, col = SKIN[kind]; b0, b1, b2 = BAND; n = 3
    lit = lambda c, up, k: tuple(max(0, min(255, q * (1 - k * .75 + k * .75 * up))) for q in c); WHITE_ = (212, 213, 209)
    def row(d, z, lean, c, k=.4, s=1): return [m.v((p[0], p[1], z), (p[2] * lean * s, p[3] * lean * s, math.sqrt(max(.01, 1 - lean * lean))), (0, 0), lit(c, p[3] * s, k)) for p in outline(d, n)]
    m.strip(row(0, -1.0, .99, dark), row(b0, EMBOSS, .5, dark)); m.strip(row(b0, EMBOSS, 0, WHITE_, 0), row(b1, EMBOSS, 0, WHITE_, .12)); m.strip(row(b1, EMBOSS, .7, col, .8, -1), row(b2, 0, .05, col, .5, -1))
    P = [m.v((p[0], p[1], 0), (0, 0, 1), (0, 0), col if p[1] > 0 else tuple(q + 8 for q in col)) for p in outline(b2, n)[:-1]]
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])
    for (x, y), r in zip(BOLTS, (7.5, 9.)):
        o = [(x + r * math.cos(a), y + r * math.sin(a), math.cos(a), math.sin(a)) for a in (2 * math.pi * i / 8 for i in range(9))]
        m.strip([m.v((p[0], p[1], 0), (p[2], p[3], .4), (0, 0), lit((120, 120, 121), p[3], .7)) for p in o], [m.v((p[0] - p[2], p[1] - p[3], 1.3), (p[2], p[3], .8), (0, 0), lit((170, 171, 172), p[3], .5)) for p in o])
        Q = [m.v((p[0] - p[2], p[1] - p[3], 1.3), (0, 0, 1), (0, 0), (164, 165, 166)) for p in o[:-1]]
        for i in range(1, len(Q) - 1): m.tri(Q[0], Q[i], Q[i + 1])
    holder(m, c=((24, 24, 25), (24, 24, 25))); return m


def pieces():
    out = [sheet(M('Body'), True), sheet(M('Blank'), False), plain(''), plain('Taxi'), screws('Bolts1', 'cross', 'cap'), screws('Bolts2', 'cap', 'old')]
    for c in '0123456789ABCDEFGHJKLMNPQRSTUVWXYZ': m = M('Big_' + c); letter(m, c, glyphs.BIG); out.append(m)
    for c in '0123456789': m = M('Small_' + c); letter(m, c, glyphs.SMALL, slope=2.0, high=1.0); out.append(m)
    return out


def whole(D, text, town, bolts='Bolts1'):
    m = M('Plate'); m.add(D['Body']); m.add(D[bolts])
    for c, x in zip(text.replace('-', ''), BIG_X): m.add(D['Big_' + c], x, BIG_Y)
    for c, x in zip(town, SMALL_X): m.add(D['Small_' + c], x, REGION_Y)
    return m


def main(out):
    import trimesh, paint
    from trimesh.visual import ColorVisuals, TextureVisuals
    from trimesh.visual.material import PBRMaterial
    from PIL import Image
    os.makedirs(out, exist_ok=True); paint.main(out); P = pieces(); D = {m.name: m for m in P}
    print({m.name: len(m.F) for m in P}); print('a whole plate:', {t: len(whole(D, t, n).F) for t, n in (('8S-8888', '38'), ('9F-2486', '36'), ('HH-1104', '11'), ('6R-5379', '26'))})
    # for Studio: every piece side by side, ten times as big (tiny numbers get rounded), two markers give the scale and the turn back
    S, kit, at = .03, trimesh.Scene(), []
    def add(name, m, where, mid):
        V = (np.array(m.V) - mid) * S; plainone = name.startswith('Plain') or name.startswith('Kit')
        vis = dict(vertex_colors=np.array([(*[round(q) for q in c], 255) for c in m.C], np.uint8)) if plainone else {}
        t = trimesh.Trimesh(V, m.F, vertex_normals=np.array(m.N), process=False)
        t.visual = ColorVisuals(t, **vis) if plainone else TextureVisuals(uv=np.array([(u, 1 - v) for u, v in m.T]), material=PBRMaterial(name='Plate', baseColorFactor=(255, 255, 255, 255), roughnessFactor=.4, metallicFactor=0.))
        kit.add_geometry(t, geom_name=name, node_name=name, transform=trimesh.transformations.translation_matrix(where))
    for i, m in enumerate(P):
        V = np.array(m.V); mid = (V.min(0) + V.max(0)) / 2; add(m.name, m, (i % 8 * 14, i // 8 * 8, 0), mid); at.append(f'{m.name} = Vector3.new({", ".join(f"{q * .003:.5f}" for q in mid)})')
    for n, x in (('KitRef', 0), ('KitRefX', 100)):
        b = trimesh.creation.box((1, 1, 1)); t = trimesh.Trimesh(b.vertices, b.faces, process=False); t.visual = ColorVisuals(t, vertex_colors=np.tile(np.array([90, 90, 90, 255], np.uint8), (len(t.vertices), 1)))
        kit.add_geometry(t, geom_name=n, node_name=n, transform=trimesh.transformations.translation_matrix((x, -30, 0)))
    kit.export(out + '/PlatePieces3.glb', include_normals=True)
    p = HERE + '/PlatePlace.luau'; s = open(p, encoding='utf-8').read(); s, k = re.subn(r'(?m)^local AT = .*$', lambda _: f'local AT = {{ {", ".join(at)} }} -- the middle of every piece on the plate, studs (written by build.py)', s); assert k == 1; open(p, 'w', encoding='utf-8', newline='\n').write(s)
    # two whole plates with their pictures laid over black and red (gate, look.py)
    sc = trimesh.Scene(); tex = Image.open(out + '/plate_color.png'); nor, rough = Image.open(out + '/plate_normal.png'), Image.open(out + '/plate_rough.png').resize((N, N)); mr = Image.merge('RGB', (Image.new('L', rough.size), rough, Image.new('L', rough.size)))
    for k, (text, town, col) in enumerate((('9F-2486', '38', PAINT['private']), ('EE-5170', '36', PAINT['taxi']))):
        m = whole(D, text, town, f'Bolts{k + 1}'); base = Image.new('RGB', tex.size, col); base.paste(tex, (0, 0), tex)
        t = trimesh.Trimesh((np.array(m.V) + (0, -k * 200, 0)) / 1000, m.F, vertex_normals=np.array(m.N), process=False)
        t.visual = TextureVisuals(uv=np.array([(u, 1 - v) for u, v in m.T]), material=PBRMaterial(name=f'Plate{k + 1}', baseColorTexture=base, normalTexture=nor, metallicRoughnessTexture=mr, metallicFactor=0.)); sc.add_geometry(t, geom_name=f'Plate{k + 1}')
    sc.export(out + '/PlateKit3.glb', include_normals=True); return D


PAINT = {'private': (24, 25, 28), 'taxi': (184, 18, 28)}            # the sheet's own paint = the MeshPart's Color (Plates.lua PAINT)
if __name__ == '__main__': main(sys.argv[1] if len(sys.argv) > 1 else HERE + '/../../../build/plate3')
