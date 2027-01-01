"""Pavement boxes that did not fit in the place, as text per 512-stud tile (client/WalkFloor reads them).
  python tools/road_surface/walk33.py [share of the use kept, 0.97]     needs build/swarm31/floor/data/walk33.npz (rows of tile.py + use)
Writes imports/sync/walk33.rbxmx: Folder Walk > one tiny Part a tile > StringValue Boxes."""
import base64, collections, math, os, sys
import numpy as np, zstandard
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
T = 512
z = np.load(R + '/build/swarm31/floor/data/walk33.npz')
M, u = z['M'], z['u']
keep = float(sys.argv[1]) if len(sys.argv) > 1 else .97
o = np.argsort(-u)
o = o[:int(np.searchsorted(np.cumsum(u[o]) / u.sum(), keep)) + 1]
M = M[o]
tx, tz = (M[:, 0] // T).astype(int), (M[:, 2] // T).astype(int)
by = collections.defaultdict(list)
for j, k in enumerate(zip(tx.tolist(), tz.tolist())):
    by[k].append(j)
out, size = [], 0
for (a, b), J in sorted(by.items()):
    m = M[J]
    m = m[np.lexsort((m[:, 2], m[:, 0]))]
    y0 = math.floor(m[:, 1].min()) - 1
    yaw = np.mod(m[:, 7], 2 * math.pi)
    c = [(m[:, 0] - a * T) * 100, (m[:, 2] - b * T) * 100, (m[:, 1] - y0) * 100, m[:, 3] * 10, m[:, 4] * 10, m[:, 5] * 10000 + 32768, m[:, 6] * 10000 + 32768, yaw * 2000]
    c = [np.round(v) for v in c]
    assert all(v.min() >= 0 and v.max() < 65536 for v in c), (a, b, [(v.min(), v.max()) for v in c])
    raw = np.uint16(len(m)).tobytes() + np.float32(y0).tobytes() + b''.join(v.astype('<u2').tobytes() for v in c)
    s = base64.b64encode(zstandard.ZstdCompressor(level=19).compress(raw)).decode()
    size += len(s)
    y = float(np.median(m[:, 1]))
    out.append(f'<Item class="Part"><Properties><string name="Name">{a}_{b}</string><bool name="Anchored">true</bool><bool name="CanCollide">false</bool><bool name="CanTouch">false</bool><bool name="CanQuery">false</bool><bool name="CastShadow">false</bool><float name="Transparency">1</float><Vector3 name="size"><X>0.1</X><Y>0.1</Y><Z>0.1</Z></Vector3><CoordinateFrame name="CFrame"><X>{a * T + T / 2}</X><Y>{y:.1f}</Y><Z>{b * T + T / 2}</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame></Properties><Item class="StringValue"><Properties><string name="Name">Boxes</string><string name="Value">{s}</string></Properties></Item></Item>')
open(R + '/imports/sync/walk33.rbxmx', 'w').write('<roblox version="4"><Item class="Folder"><Properties><string name="Name">Walk</string></Properties>' + ''.join(out) + '</Item></roblox>')
near = collections.Counter()
for x, w in zip(M[:, 0], M[:, 2]):
    near[int(x // 70), int(w // 70)] += 1
worst = max(sum(near.get((a + i, b + j), 0) for i in (0, 1) for j in (0, 1)) for a, b in list(near))
print(len(M), 'boxes,', len(by), 'tiles, text', round(size / 1e6, 2), 'MB, biggest', max(map(len, out)), 'worst 140 x 140 studs', worst)
