"""A picture of the road wear without Studio (27 Dec 2026).
    python tools/roads/look.py                    -> build/road_wear/view_<place>.jpg: before | now | new, and one real photo
    python tools/roads/look.py count | drive normal 1 | drive low 1     the module's own numbers (offline.lua)
The marks are not drawn by hand here: offline.lua runs the real src/client/RoadWear.lua on the real lanes and says which Beams
lie where. The ground is our own asphalt picture (5 studs a tile, as YgnRoadAsphalt) at the brightness the road has on a noon
screenshot of the game (82, 86, 95). See-through layers mix in linear light, as Roblox does. Not in it: slopes, shadows,
the shine of the asphalt, cars, houses. The real photo stays in build/ (never in the vault)."""
import glob, json, math, os, re, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
BUILD = os.path.join(ROOT, 'build', 'road_wear')
PIC = os.path.join(ROOT, 'imports', 'sync', 'roads')
sys.path.insert(0, os.path.join(ROOT, 'tools', 'ui_pack'))

lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
unlin = lambda c: np.where(c <= 0.0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - 0.055)


def lanes():
    out = []
    for k in range(1, 100):
        f = os.path.join(ROOT, 'src', 'shared', f'YangonLanes1to1_{k}.lua')
        if not os.path.exists(f):
            break
        for m in re.finditer(r'\{ road = "([^"]*)", way = (-?\d+), lane = (\d+), kind = "(\w+)", closed = (\w+), yangon = true,(.*?)pts = \{ ([^}]*) \}', open(f, encoding='utf-8').read()):
            p = [float(v) for v in m[7].split(',') if v.strip()]
            out.append((''.join(c for c in m[1] if ' ' <= c <= 'z' and c not in "\\'"), int(m[3]), np.array(p[:len(p) // 3 * 3]).reshape(-1, 3)))
    return out


def prepare(L):
    import luau
    t = luau.convert(open(os.path.join(ROOT, 'src', 'client', 'RoadWear.lua'), encoding='utf-8').read(), 'RoadWear.lua')[0]
    for a, b in (('LANE', 'road_lane'), ('PATCH', 'road_patch'), ('CRACK', 'road_crack')):
        t, n = re.subn(r'local %s = "rbxassetid://\d+"' % a, 'local %s = "%s"' % (a, b), t)
        assert n == 1, a
    for a in ('s . pos', 'point ( l , j )', 'point ( l , ( k + 1 ) )'):       # (Lua tables can't use a vector's value as a key)
        assert t.count(f'stops [ {a} ]') == 1, a
        t = t.replace(f'stops [ {a} ]', f'stops [ VKEY ( {a} ) ]')
    os.makedirs(BUILD, exist_ok=True)
    open(os.path.join(BUILD, 'mod.lua'), 'w', encoding='utf-8').write(t)
    with open(os.path.join(BUILD, 'lanes.lua'), 'w', encoding='utf-8') as f:
        f.write('return {\n' + ''.join("{ yangon = true, road = '%s', lane = %d, pts = {%s} },\n" % (r, k, ','.join('%.2f' % v for v in p.ravel())) for r, k, p in L) + '}\n')


def lua(*args):
    exe = glob.glob(os.path.expanduser('~/OneDrive/Documents/lua-5.4*/lua.exe'))[0]
    r = subprocess.run([exe, os.path.join(HERE, 'offline.lua'), BUILD, *map(str, args)], capture_output=True, text=True, timeout=280)
    if r.returncode:
        raise SystemExit(r.stderr)
    return r.stdout


class Pic:
    """a picture with its smaller copies; at(u, v, px) reads it, px = how many of its pixels one screen point covers"""
    def __init__(self, a):
        self.m = [a.astype(np.float32)]
        while min(self.m[-1].shape[:2]) > 1:
            b = self.m[-1]
            b = b[:b.shape[0] // 2 * 2, :b.shape[1] // 2 * 2]
            self.m.append((b[::2, ::2] + b[1::2, ::2] + b[::2, 1::2] + b[1::2, 1::2]) / 4)

    def one(self, k, u, v, wrap):
        a = self.m[k]
        h, w = a.shape[:2]
        x, y = u * w - 0.5, v * h - 0.5
        x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
        fx, fy = (x - x0)[..., None], (y - y0)[..., None]
        g = (lambda i, n: i % n) if wrap else (lambda i, n: np.clip(i, 0, n - 1))
        X0, X1, Y0, Y1 = g(x0, w), g(x0 + 1, w), g(y0, h), g(y0 + 1, h)
        return (a[Y0, X0] * (1 - fx) + a[Y0, X1] * fx) * (1 - fy) + (a[Y1, X0] * (1 - fx) + a[Y1, X1] * fx) * fy

    def at(self, u, v, px, wrap=False):
        k = np.clip(np.log2(np.maximum(px, 1)), 0, len(self.m) - 1)
        out = np.zeros(u.shape + self.m[0].shape[2:], np.float32)
        lo = np.floor(k).astype(int)
        for i in np.unique(lo):
            s = lo == i
            f = (k[s] - i)[..., None]
            out[s] = self.one(i, u[s], v[s], wrap) * (1 - f) + self.one(min(i + 1, len(self.m) - 1), u[s], v[s], wrap) * f
        return out


def rgba(path):
    a = np.asarray(Image.open(path).convert('RGBA')).astype(np.float32) / 255
    return np.dstack([lin(a[..., :3]), a[..., 3:]])


def along(line, X, Z, reach):
    """for ground points: how far along the line, how far beside it (+ = right), and which are near at all"""
    s0, best, S, D, last = 0.0, np.full(X.shape, 1e9, np.float32), np.zeros(X.shape, np.float32), np.zeros(X.shape, np.float32), len(line) - 2
    for j, (a, b) in enumerate(zip(line, line[1:])):
        d = b - a
        n = math.hypot(*d)
        if n < 1e-6:
            continue
        i = np.flatnonzero((X > min(a[0], b[0]) - reach) & (X < max(a[0], b[0]) + reach) & (Z > min(a[1], b[1]) - reach) & (Z < max(a[1], b[1]) + reach))
        t = ((X[i] - a[0]) * d[0] + (Z[i] - a[1]) * d[1]) / n / n
        i, t = (lambda k: (i[k], np.clip(t[k], 0, 1)))((t >= 0) | (j > 0) if j < last else t <= 1 if j else (t >= 0) & (t <= 1))   # (square ends)
        ex, ez = X[i] - a[0] - d[0] * t, Z[i] - a[1] - d[1] * t
        q = np.hypot(ex, ez)
        k = q < best[i]
        best[i[k]], S[i[k]], D[i[k]] = q[k], (s0 + n * t)[k], (np.sign(d[0] * ez - d[1] * ex) * q)[k]
        s0 += n
    return S, D, best < reach, s0


OWN = {}
PICS = {}


def picture(path, load):
    if path not in PICS:
        PICS[path] = Pic(load(path))
    return PICS[path]


def draw(dump, L, cam, mesh, beams, size=(880, 500)):
    W, H = size
    SX, SY = 1, 2                                                             # looks per screen point
    at, d = np.array(dump['at']), np.array(dump['dir'])
    fov, pitch, back = (35, -6.5, 0) if cam == 'photo' else (70, -14, 0)
    f = H / 2 / math.tan(math.radians(fov / 2))
    px, py = np.meshgrid((np.arange(W * SX) + 0.5) / SX - W / 2, H / 2 - (np.arange(H * SY) + 0.5) / SY)
    c, s = math.cos(math.radians(pitch)), math.sin(math.radians(pitch))
    fw, up = f * c - py * s, f * s + py * c
    high = 3.6 if cam == 'photo' else 8.0
    sky = up > -0.004 * fw
    t = high / np.maximum(-up, 1e-6)
    side = np.array([-d[2], d[0]])                                            # to the right
    X = at[0] + (d[0] * fw + side[0] * px) * t
    Z = at[2] + (d[2] * fw + side[1] * px) * t
    dist = np.where(sky, 1e6, fw * t)
    foot = dist / f                                                           # studs across, one screen point
    ground = ~sky & (dist < 900)
    x, z, ft = X[ground], Z[ground], foot[ground]
    grain = picture(os.path.join(ROOT, 'imports', 'road_surface', 'asphalt_color.png'), lambda p: rgba(p)[..., :3])
    # (flat view: a tile's points get much closer together along the view than across: 2.5 times the across footprint, as the filter keeps them)
    col = grain.at(x / 5, z / 5, ft * 1024 / 5 * 1.6, True)
    col = col / grain.m[0].mean((0, 1)) * lin(np.array([82, 86, 95]) / 255)

    def over(alpha, rgb):
        nonlocal col
        col = col * (1 - alpha[:, None]) + rgb * alpha[:, None]
    sun = lin(np.array([86.0]) / 255)[0] / lin(np.array([110.0]) / 255)[0]      # light on a colour of ours
    near = [(r, k, p) for r, k, p in L if np.min(np.hypot(p[:, 0] - at[0], p[:, 2] - at[2])) < 500 and abs(p[np.argmin(np.hypot(p[:, 0] - at[0], p[:, 2] - at[2])), 1] - at[1]) < 14]
    own = OWN.setdefault((cam, *dump['at']), [])
    for r, k, p in [] if own else near:
        q = p[:, [0, 2]]
        i = np.hypot(q[:, 0] - at[0], q[:, 1] - at[2]) < 560
        a, b = np.argmax(i), len(i) - np.argmax(i[::-1])
        S, D, ok, _ = along(q[a:b], x, z, 9)
        own.append((S, D, ok))
    if mesh:
        pic = picture(mesh, rgba)
        for S, D, ok in own:
            o = ok & (np.abs(D) < 3.75)
            u = (0.02 + 0.96 * (D[o] / 7.5 + 0.5)) * 0.2
            got = pic.at(np.clip(u, 0, 0.1995), S[o] / 24 % 1, ft[o] * 204 / 7.5 * 1.3, False)
            al = np.zeros(len(x), np.float32)
            al[o] = got[:, 3]
            over(al, 0.004)
    if beams:
        for b in dump['beams']:
            P = np.array(b['p'])[:, [0, 2]]
            tt = np.linspace(0, 1, b['n'] + 1)[:, None]
            line = P[0] * (1 - tt) ** 3 + 3 * P[1] * (1 - tt) ** 2 * tt + 3 * P[2] * (1 - tt) * tt ** 2 + P[3] * tt ** 3
            lo, hi = line.min(0) - b['w'], line.max(0) + b['w']
            i = np.where((x > lo[0]) & (x < hi[0]) & (z > lo[1]) & (z < hi[1]))[0]
            if not len(i):
                continue
            S, D, ok, n = along(line, x[i], z[i], b['w'] / 2)
            i, S, D = i[ok], S[ok] / n, D[ok]
            t0 = picture(os.path.join(PIC, b['t'] + '.png'), rgba)
            k = np.interp(S, [q[0] for q in b['q']], [q[1] for q in b['q']])
            got = t0.at(D / b['w'] + 0.5, S, ft[i] * max(256 / b['w'], 0) * 1.3)
            al = np.zeros(len(x), np.float32)
            al[i] = got[:, 3] * k
            over(al, 0.004)
    # the paint: a dashed line between two lanes of one way, a full line at the outside (worn a little, as in the game)
    paint = np.zeros(len(x), np.float32)
    side0 = sorted(float((p[np.argmin(np.hypot(p[:, 0] - at[0], p[:, 2] - at[2]))][[0, 2]] - at[[0, 2]]) @ side) for _, _, p in near)
    half = min((abs(o) for o in side0 if abs(o) > 6.5), default=10) / 2           # the lane beside the camera's own
    for a in range(len(own)):
        S, D, ok = own[a]
        for sgn in (-1, 1):
            e = np.abs(D - sgn * half) - 0.22
            line = np.clip(0.5 - e / np.maximum(ft, 0.02), 0, 1) * np.clip(0.44 / np.maximum(ft, 0.44), 0, 1) * ok
            # is there another lane of the same way on that side?
            inner = np.zeros(len(x), bool)
            for j in range(len(own)):
                if j != a:
                    inner |= own[j][2] & (np.sign(own[j][1]) == -sgn) & (np.abs(own[j][1]) < 2 * half)
            paint = np.maximum(paint, line * np.where(inner, ((S % 36) < 12) & (sgn > 0), True))
    over(paint * 0.8, lin(np.array([176, 178, 180.0]) / 255))
    # past the outer lanes: a plain pavement grey, so that the road ends
    on = np.zeros(len(x), bool)
    for S, D, ok in own:
        on |= ok & (np.abs(D) < half + 0.9)
    col[~on] = lin(np.array([128, 126, 120.0]) / 255)
    img = np.zeros((H * SY, W * SX, 3), np.float32)
    img[:] = lin(np.array([176, 192, 208.0]) / 255)
    haze = np.clip(dist[ground] / 2600, 0, 0.6)[:, None]
    img[ground] = col * (1 - haze) + lin(np.array([176, 192, 208.0]) / 255) * haze
    img = img.reshape(H, SY, W, SX, 3).mean((1, 3))
    return Image.fromarray((np.clip(unlin(img), 0, 1) * 255).round().astype(np.uint8))


def main():
    L = lanes()
    prepare(L)
    if len(sys.argv) > 1:
        return print(lua(*sys.argv[1:]))
    old = os.path.join(ROOT, 'imports', 'sync', 'wear', 'lane_wear.png')
    new = os.path.join(PIC, 'lane_wear_v2.png')
    W, H = 880, 500
    # Kabar Aye Pagoda Road, a middle lane; three places taken at even steps, not picked for their marks
    best = min(((np.hypot(p[:, 0] - 35500, p[:, 2] - 27000).min(), i) for i, (r, k, p) in enumerate(L) if r.startswith('Kabar Aye') and k == 2 and len(p) > 260))[1]
    for name, cam, k in (('photo_a', 'photo', 100), ('photo_b', 'photo', 150), ('chase', 'chase', 200)):
        dump = json.loads(lua('dump', 'normal', best + 1, k, cam))
        low = json.loads(lua('dump', 'low', best + 1, k, cam))
        print(name, dump['road'], 'lane', best + 1, 'point', k, 'Beams', len(dump['beams']), 'low-end', len(low['beams']), flush=True)
        shots = [('now: wear meshes of 26 Dec', draw(dump, L, cam, old, False)), ('new: lane_wear_v2 on the meshes + RoadWear marks', draw(dump, L, cam, new, True)),
                 ('new, low-end mode: Beams only', draw(low, L, cam, None, True))]
        photo = os.path.join(BUILD, 'pyay_private.jpg')
        if os.path.exists(photo):
            i = Image.open(photo).convert('RGB').crop((274, 0, 1262, 742))
            shots.append(('real: Pyay Road (Commons, private copy)', i.resize((round(i.width * H / i.height), H))))
        s = Image.new('RGB', (W * 2 + 10, H * 2 + 10), (255, 255, 255))
        g = ImageDraw.Draw(s)
        for n, (label, i) in enumerate(shots):
            o = (n % 2 * (W + 10), n // 2 * (H + 10))
            s.paste(i, o)
            g.rectangle((o[0], o[1], o[0] + 12 + 7 * len(label), o[1] + 18), fill=(0, 0, 0))
            g.text((o[0] + 6, o[1] + 4), label, fill=(255, 255, 255))
        s.save(os.path.join(BUILD, f'view_{name}.jpg'), quality=90)


if __name__ == '__main__':
    main()
