"""Thin strips next to each other in a texture look like a barcode to Roblox's scan. weave() lays them in small crossing blocks, like a mat, and packs every block as one piece."""
import bpy, math, numpy as np


def islands(L):
    """[[(object, loop index), ...]]: the separate pieces of the unwrap."""
    out = []
    for o in L:
        u = o.data.uv_layers[0].data; up = {}; got = {}

        def root(x):
            while up.setdefault(x, x) != x: up[x] = up[up[x]]; x = up[x]
            return x
        key = lambda i: (o.data.loops[i].vertex_index, round(u[i].uv.x * 16384), round(u[i].uv.y * 16384))
        for p in o.data.polygons:
            k = [key(i) for i in p.loop_indices]
            for q in k[1:]: up[root(q)] = root(k[0])
        for p in o.data.polygons: got.setdefault(root(key(p.loop_indices[0])), []).extend((o, i) for i in p.loop_indices)
        out += got.values()
    return out


def lying(I):
    """The piece turned so its long side lies flat: (width, height, points from 0,0)."""
    q = np.array([o.data.uv_layers[0].data[i].uv[:] for o, i in I]); c = q - q.mean(0); best = None
    for a in np.linspace(0, math.pi / 2, 46):
        r = np.stack([c @ (math.cos(a), math.sin(a)), c @ (-math.sin(a), math.cos(a))], 1); s = np.ptp(r[:, 0]) * np.ptp(r[:, 1])
        if best is None or s < best[0] - 1e-12: best = (s, r)
    r = best[1] - best[1].min(0); w, h = r.max(0)
    if h > w: r = np.stack([r[:, 1], w - r[:, 0]], 1); w, h = h, w
    return w, h, r


def weave(L, margin, most=8, thin=.017):
    T = []
    for I in islands(L):
        w, h, r = lying(I)
        if h < thin and w > 1.8 * h: T.append((w, h, I, r))
    T.sort(key=lambda t: -t[0]); gap = margin * 1.3; glue = []; at = 4.; k = 0
    while k < len(T):
        x = top = 0.; long = T[k][0] > .09
        for turn in ((len(glue) % 2,) if long else (0, 1, 0, 1)):      # one block lying, one standing, twice; very long strips: four at a time, lying and standing in turn
            if k >= len(T): break
            l = T[k][0]; y = 0.; n = 0
            while k < len(T) and n < (4 if long else most) and (n == 0 or y + T[k][1] <= l * 1.05):
                w, h, I, r = T[k]; r = r + (0, y)
                if turn: r = np.stack([r[:, 1], l - r[:, 0]], 1)
                for (o, i), v in zip(I, r): o.data.uv_layers[0].data[i].uv = (at + x + v[0], 4 + v[1])
                y += h + gap; n += 1; k += 1
            x += y if turn else l + gap; top = max(top, l if turn else y - gap)
        glue.append((at, 4., at + x - gap, 4 + top)); at += x + 1
    if not glue: return
    m = bpy.data.meshes.new('glue'); V = [(j * 3 + a, 500 + b, 0) for j in range(len(glue)) for a, b in ((0, 0), (1, 0), (1, 1), (0, 1))]
    m.from_pydata(V, [], [tuple(range(j * 4, j * 4 + 4)) for j in range(len(glue))]); u = m.uv_layers.new(name='UVMap').data
    for j, (x0, y0, x1, y1) in enumerate(glue):
        for i, v in enumerate(((x0, y0), (x1, y0), (x1, y1), (x0, y1))): u[j * 4 + i].uv = v
    g = bpy.data.objects.new('glue', m); bpy.context.scene.collection.objects.link(g); g.select_set(True)      # a sheet under each block holds it together while packing
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(rotate=False, margin=margin, margin_method='FRACTION', shape_method='CONCAVE', merge_overlap=True)
    bpy.ops.object.mode_set(mode='OBJECT'); bpy.data.objects.remove(g); print('  weave', len(T), 'strips in', len(glue), 'blocks')
