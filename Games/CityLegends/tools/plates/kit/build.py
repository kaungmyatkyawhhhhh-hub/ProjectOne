"""build.py: the 3D number plate, version 5 (27 Dec 2026). The owner's "the license plate looks abit fake" was solved with real letter
shapes (version 4), but far from the middle of the map Roblox can only place a corner on a grid of 1/256 stud (1.3 mm) in x and 1/512 in
z: every curve made of corners looked chewed. So the mesh is a few big flat pieces now, and all that is fine or round is in the pictures
(paint.py). Each letter is ONE flat tile, lying flush in an opening of the sheet's face, with a floor of plain paint under every seam.

    python tools/plates/kit/build.py [folder] [mesh]   -> PlatePieces5.glb (+ the AT and SET lines in PlatePlace.luau), plate5b_*.png (paint.py;
                                                          "mesh" = leave the pictures as they are), PlateKit5.glb (whole plates with pictures, for
                                                          look.py) and PlateKit5_snapped.glb (the same as the engine draws it at the car's place)
Units: mm; x right as you read it, y up, z towards the reader. 1 mm = 0.003 studs. Where the colour picture is see-through the
MeshPart's own Color shows, so black and red are the same pieces."""
import math, os, re, sys
import numpy as np
from layout import *

HERE = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/')
uv = lambda x, y: (x / N, y / N)
UP = (0, 0, 1)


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


def mid_of(rect): x, y, w, h = rect; return uv(x + w / 2, y + h / 2)


def on(name):
    """mm on the sheet -> place on the third picture, for a patch of layout.PATCH"""
    X, Y, w, h, x0, y0, x1, y1, turn = PATCH[name]; b = BLEED
    if turn: return lambda x, y: uv(X + b + (y - y0) / (y1 - y0) * (w - 2 * b), Y + b + (x - x0) / (x1 - x0) * (h - 2 * b))
    return lambda x, y: uv(X + b + (x - x0) / (x1 - x0) * (w - 2 * b), Y + b + (y1 - y) / (y1 - y0) * (h - 2 * b))


paint = lambda x, y: mid_of(PAINTED)
black = lambda x, y: mid_of(DARK)


def poly(m, P, z, tex, n=UP):
    """a flat piece, its corners in order"""
    v = [m.v((*p, z), n, tex(*p)) for p in P]
    for i in range(1, len(v) - 1): m.tri(v[0], v[i], v[i + 1])


def rect(m, x0, y0, x1, y1, z, tex, n=UP): poly(m, ((x0, y0), (x1, y0), (x1, y1), (x0, y1)), z, tex, n)


def sliver(m, z, x=0., y=0.):
    """a speck of a triangle that looks away from the reader (never drawn from the front): it gives a flat piece its thickness, and the
    sheet's box a front that stands clear of the face, so the third line drawn there cannot flicker"""
    v = [m.v((*p, z), (0, 0, -1), mid_of(DARK)) for p in ((x - .5, y - .5), (x + .5, y - .5), (x, y + .5))]; m.tri(*v)


def corner():
    """the round corner in three steps, laid round the outside of the true curve (0.35 mm off at most; the picture has the true one)"""
    r = R / math.cos(math.radians(15)); return [(W / 2 - R + r * math.cos(math.radians(a)), H / 2 - R + r * math.sin(math.radians(a))) for a in (15, 45, 75)]


def rim():
    """the sheet's outline, with the corners of the face's pieces in it, so that wall and face share every point"""
    q = [(W / 2, TOP)] + corner() + [(SIDE, H / 2)]; return q + [(-x, y) for x, y in q[::-1]] + [(-x, -y) for x, y in q] + [(x, -y) for x, y in q[::-1]]


def sheet(m, screws=1, words=True):
    """the sheet: frame, line one, dash and the field under the number are pictures; the number's row and the year's two digits are open"""
    c = [(SIDE, TOP), (W / 2, TOP)] + corner() + [(SIDE, H / 2)]
    for n, sx, sy in (('TR', 1, 1), ('TL', -1, 1), ('BL', -1, -1), ('BR', 1, -1)): poly(m, [(x * sx, y * sy) for x, y in c], 0, on(n))
    put = lambda n, tex=None, r=None: rect(m, *(r or PATCH[n][4:8]), 0, tex or on(n))
    for n in ('top', 'bottom', 'left', 'right', 'low', 'L0', 'R0', f'LB{screws}', f'RB{screws}'): put(n)
    y0, y1 = ROW; ends = (BIG_X[0] - TILE[0] / 2, BIG_X[-1] + TILE[0] / 2) if words else (-ROW_W / 2, ROW_W / 2); put('', paint, (-SIDE, y0, ends[0], y1)); put('', paint, (ends[1], y0, SIDE, y1))
    if words: put('words'); put('dash')
    else: put('', paint, (PATCH['words'][4], y1, PATCH['RB1'][4], TOP))
    rect(m, -172, y0 - 7, 172, TOP + 7, FLOOR, paint)                             # the floor under every seam, 5 mm past the outermost one
    P = rim(); d = [(lambda t: (math.copysign(1, x) * t[0], math.copysign(1, y) * t[1]))((1, .02) if abs(y) <= TOP + .01 else (.02, 1) if abs(x) <= SIDE + .01 else (abs(x) - W / 2 + R, abs(y) - H / 2 + R)) for x, y in P]
    a, b = ([m.v((*p, z), (*q, .15), paint(0, 0)) for p, q in zip(P + P[:1], d + d[:1])] for z in (0, -THICK)); m.strip(a, b)
    poly(m, P, -THICK, black, (0, 0, -1)); holder(m); sliver(m, FRONT, -89.5, 54.5); return m                                # (in front of the black slot: not even a renderer that draws backs shows it)


def tile(m, name):
    big = name.startswith('Big_') or name == 'Fill'; w, h = TILE if big else SMALL_TILE; down = 0 if big else SMALL_DOWN
    if name == 'Fill': tex = paint
    else: _, X, Y, cw, ch = CELLS[name]; tex = lambda x, y: uv(X + cw / 2 + x * K, Y + ch / 2 - (y + down) * K)
    rect(m, -w / 2, -h / 2 - down, w / 2, h / 2 - down, 0, tex); sliver(m, -2.4); return m


def holder(m, c=((255,) * 3, (255,) * 3)):
    """behind the sheet: a smaller dark holder and the bracket into the bumper"""
    O = outline(15, 1); A = [m.v((p[0], p[1], -13), (p[2], p[3], 0), black(0, 0), c[0]) for p in O]; B = [m.v((p[0], p[1], -1.0), (p[2], p[3], 0), black(0, 0), c[0]) for p in O]; m.strip(A, B)
    P = [m.v((p[0], p[1], -13), (0, 0, -1), black(0, 0), c[0]) for p in O[:-1]]
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])
    x, y0, y1 = 92, -40, 34
    for a, b, n in (((x, y1), (-x, y1), (0, 1)), ((-x, y1), (-x, y0), (-1, 0)), ((-x, y0), (x, y0), (0, -1)), ((x, y0), (x, y1), (1, 0))):
        v = [m.v((*p, z), (*n, 0), black(0, 0), c[0]) for p, z in ((a, -13), (b, -13), (b, -62), (a, -62))]; m.tri(v[0], v[1], v[2]); m.tri(v[0], v[2], v[3])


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
    P = [m.v((p[0], p[1], -1.0), (0, 0, -1), black(0, 0), (24, 24, 25)) for p in outline(0, 1)[:-1]]                # (the sheet from behind)
    for i in range(1, len(P) - 1): m.tri(P[0], P[i], P[i + 1])
    holder(m, c=((24, 24, 25), (24, 24, 25))); return m


def pieces():
    out = [sheet(M('Body'), 1), sheet(M('Body2'), 2), sheet(M('Blank'), 1, False), plain(''), plain('Taxi'), tile(M('Fill'), 'Fill')]
    return out + [tile(M(n), n) for n in CELLS]


def whole(D, text, town='', body='Body'):
    """what Plates.mount (src/shared/Plates.lua) puts together: [(piece, x, y, stretch x, stretch y)]"""
    if town:
        q = [('Big_' + c, x, BIG_Y, 1, 1) for c, x in zip(text.replace('-', ''), BIG_X)]
        return [(body, 0, 0, 1, 1)] + q + [('Small_' + town[i], SMALL_X[i], REGION_Y, 1, 1) if i < len(town) else ('Fill', SMALL_X[i], REGION_Y - SMALL_DOWN, SMALL_TILE[0] / TILE[0], SMALL_TILE[1] / TILE[1]) for i in range(2)]
    text = text.replace('O', '0'); step = min(TILE[0], ROW_W / len(text)); q = [('Big_' + c if 'Big_' + c in D else 'Fill', (i - (len(text) - 1) / 2) * step, BIG_Y, step / TILE[0], 1) for i, c in enumerate(text)]; rest = (ROW_W - step * len(text)) / 2
    return [('Blank', 0, 0, 1, 1)] + q + ([('Fill', s * (ROW_W - rest) / 2, BIG_Y, rest / TILE[0], 1) for s in (-1, 1)] if rest > .1 else [])


CAR = (34692.79, 48.25, 26889.88)                    # where the car stood when the letters looked chewed (studs)


def snap(V, turn, part):
    """what a 32 bit number leaves of a corner at the car's place. V: mm on the plate, before its part is moved by 'part' (mm); turn: the car's
    heading. First the part's own place is rounded, then the corner's; then back to mm on the plate"""
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn)); T = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]); f = lambda a: a.astype(np.float32).astype(np.float64); at = f(np.array(CAR) + T @ (np.array(part) * .003))
    return ((f(at + (T @ (V * .003).T).T) - np.array(CAR)) @ T) / .003


def scene(D, out, plates, turn=None):
    """whole plates with their pictures laid over the sheet's paint; with a turn: every corner where the engine puts it"""
    import trimesh
    from trimesh.visual import TextureVisuals
    from trimesh.visual.material import PBRMaterial
    from PIL import Image
    pic = lambda n, i: Image.open(f'{out}/plate5b_{n}{i + 1}.png'); MAT = {}; sc = trimesh.Scene()
    def mat(kind, i):
        if (kind, i) not in MAT:
            c = pic('color', i); base = Image.new('RGB', (N, N), PAINT[kind]); base.paste(c, (0, 0), c); zero = Image.new('L', (N, N))
            MAT[kind, i] = PBRMaterial(name=f'{kind}{i + 1}', baseColorTexture=base, normalTexture=pic('normal', i), metallicRoughnessTexture=Image.merge('RGB', (zero, pic('rough', i).resize((N, N)), zero)), metallicFactor=0.)
        return MAT[kind, i]
    for k, (text, town, kind, body, down) in enumerate(plates):
        for j, (n, x, y, fx, fy) in enumerate(whole(D, text, town, body)):
            m = D[n]; V = np.array(m.V); mid = (V.min(0) + V.max(0)) / 2; at = mid + (x, y + down, 0); V = (V - mid) * (fx, fy, 1); V = V + at if turn is None else snap(V, turn, at)
            t = trimesh.Trimesh(V / 1000, m.F, vertex_normals=np.array(m.N), process=False); t.visual = TextureVisuals(uv=np.array([(u, 1 - v) for u, v in m.T]), material=mat(kind, CELLS.get(n, (2,))[0])); sc.add_geometry(t, geom_name=f'p{k}_{j}_{n}')
    return sc


def main(out, pictures=True):
    import trimesh
    from trimesh.visual import ColorVisuals, TextureVisuals
    from trimesh.visual.material import PBRMaterial
    from PIL import Image
    os.makedirs(out, exist_ok=True)
    if pictures: import paint as pic; pic.main(out)
    P = pieces(); D = {m.name: m for m in P}; count = lambda t, n: sum(len(D[q[0]].F) for q in whole(D, t, n)); print({m.name: len(m.F) for m in P if m.name[:2] not in ('Bi', 'Sm')}, 'a letter:', len(D['Big_8'].F)); print('a whole plate:', {t: count(t, n) for t, n in (('8S-8888', '38'), ('AA-1234', '7'), ('GGFEST26', ''), ('LAUNCH 37', ''))})
    # for Studio: every piece side by side, ten times as big (tiny numbers get rounded), two markers give the scale and the turn back
    S, kit, at = .03, trimesh.Scene(), []
    def add(name, m, where, mid):
        V = (np.array(m.V) - mid) * S; plainone = name.startswith('Plain') or name.startswith('Kit')
        t = trimesh.Trimesh(V, m.F, vertex_normals=np.array(m.N), process=False)
        t.visual = ColorVisuals(t, vertex_colors=np.array([(*[round(q) for q in c], 255) for c in m.C], np.uint8)) if plainone else TextureVisuals(uv=np.array([(u, 1 - v) for u, v in m.T]), material=PBRMaterial(name='Plate', baseColorFactor=(255, 255, 255, 255), roughnessFactor=.4, metallicFactor=0.))
        kit.add_geometry(t, geom_name=name, node_name=name, transform=trimesh.transformations.translation_matrix(where))
    for i, m in enumerate(P):
        V = np.array(m.V); mid = (V.min(0) + V.max(0)) / 2; m.mid = mid; add(m.name, m, (i % 8 * 14, i // 8 * 8, 0), mid); at.append(f'{m.name} = Vector3.new({", ".join(f"{q * .003:.5f}" for q in mid)})')
    for n, x in (('KitRef', 0), ('KitRefX', 100)):
        b = trimesh.creation.box((1, 1, 1)); t = trimesh.Trimesh(b.vertices, b.faces, process=False); t.visual = ColorVisuals(t, vertex_colors=np.tile(np.array([90, 90, 90, 255], np.uint8), (len(t.vertices), 1)))
        kit.add_geometry(t, geom_name=n, node_name=n, transform=trimesh.transformations.translation_matrix((x, -30, 0)))
    kit.export(out + '/PlatePieces5.glb', include_normals=True)
    p = HERE + '/PlatePlace.luau'; s = open(p, encoding='utf-8').read(); sets = ', '.join(f'{n} = {q[0] + 1}' for n, q in CELLS.items())
    for key, val, why in (('AT', ', '.join(at), 'the middle of every piece on the plate, studs'), ('SET', sets, 'which set of pictures a piece uses; not listed = 3')):
        s, k = re.subn(rf'(?m)^local {key} = .*$', lambda _: f'local {key} = {{ {val} }} -- {why} (written by build.py)', s); assert k == 1, key
    open(p, 'w', encoding='utf-8', newline='\n').write(s)
    four = (('9F-8035', '38', 'private', 'Body', 0), ('EE-5170', '6', 'taxi', 'Body2', -200)); scene(D, out, four).export(out + '/PlateKit5.glb', include_normals=True)
    scene(D, out, (('GGFEST26', '', 'private', 'Blank', 0), ('LAUNCH 37', '', 'private', 'Blank', -200))).export(out + '/PlateKit5_events.glb', include_normals=True)
    for turn in (0, 33, 90): scene(D, out, (('3R-8035', '38', 'private', 'Body', 0),), turn).export(f'{out}/PlateKit5_snapped{turn}.glb', include_normals=True)
    return D


PAINT = {'private': (40, 41, 45), 'taxi': (184, 18, 28)}            # the sheet's own paint = the MeshPart's Color (Plates.lua PAINT)
if __name__ == '__main__': main(next((a for a in sys.argv[1:] if a != 'mesh'), HERE + '/../../../build/plate5'), 'mesh' not in sys.argv)
