# outline.py <letters>: how much of a body reads as a drawn outline = share of skin/cloth area on thin dark lines (much darker than the surface a short way off, on BOTH sides)
import sys, numpy as np, trimesh; from scipy.spatial import cKDTree
for l in sys.argv[1].split(','):
    for D in (sys.argv[2].split(',') if len(sys.argv) > 2 else ('r54',)):      # old versions never change: r51 y 22.5% h 16.0%, r53 y 4.1% h 2.0%
        try: G = trimesh.load(f'{D}/Body30{l}.glb').geometry
        except Exception as e: print(D, l, 'missing'); continue
        bad = tot = two = 0
        for n, g in G.items():
            if 'Hand' in n or 'Foot' in n or 'LowerTorso' in n: continue
            P, f = trimesh.sample.sample_surface(g, 6000, seed=1); b = trimesh.triangles.points_to_barycentric(g.triangles[f], P); c = (np.asarray(g.visual.vertex_attributes['color'] if 'color' in g.visual.vertex_attributes else g.visual.vertex_colors)[:, 0].astype(float)[g.faces[f]] * b).sum(1) / 255
            t = cKDTree(P); w = np.ptp(g.vertices[:, 0]); near = t.query_ball_point(P, .13 * w); up = np.array([np.percentile(c[i], 75) for i in near]); dk = np.flatnonzero(c < up - .13); bad += len(dk) * g.area / 6000; two += sum(np.linalg.norm((lambda d: d / np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9))(P[[j for j in near[i] if c[j] > c[i] + .13]] - P[i]).mean(0)) < .45 for i in dk if any(c[j] > c[i] + .13 for j in near[i])) * g.area / 6000; tot += g.area
        print(D, l, 'dark strips %.1f%%, of these bright on BOTH sides (a drawn line) %.1f%%' % (100 * bad / tot, 100 * two / tot))
