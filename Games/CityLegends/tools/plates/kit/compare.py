"""compare.py: our plate from the same place and in similar light as a real photo, side by side (27 Dec 2026).   python compare.py <folder> <photos>
The photos stay outside the vault (stock pictures); only the CC BY-SA ones may be shown there. The two photos of the two-line plate
(before 2021) were compared with version 3 of the kit: git show 203b91479:Games/CityLegends/tools/plates/kit/compare.py"""
import json, os, subprocess, sys
import cv2, numpy as np, trimesh
from PIL import Image
from trimesh.visual import TextureVisuals
from trimesh.visual.material import PBRMaterial
import build
from layout import *
BL = 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'


def pose(pts, inset, mid, only=None):
    """camera of a photo from the four corners of the sheet's outline moved in by 'inset' mm (TL TR BR BL)"""
    a, b = (W / 2 - inset) / 1000, (H / 2 - inset) / 1000; O = np.float64([(-a, b, 0), (a, b, 0), (a, -b, 0), (-a, -b, 0)]); best = None
    for f in ([only] if only else np.geomspace(500, 9000, 160)):
        C = np.float64([[f, 0, mid[0]], [0, f, mid[1]], [0, 0, 1]])
        for fl in (cv2.SOLVEPNP_IPPE, cv2.SOLVEPNP_ITERATIVE):
            ok, r, t = cv2.solvePnP(O, np.float64(pts), C, None, flags=fl)
            if not ok or t[2] < 0: continue
            e = np.abs(cv2.projectPoints(O, r, t, C, None)[0][:, 0] - pts).mean()
            if best is None or e < best[0] - 1e-3: best = (e, f, cv2.Rodrigues(r)[0], t.ravel())
    print('  corner error %.2f px, focal %.0f, %.2f m away' % (best[0], best[1], best[3][2])); return best[1], best[2].tolist(), best[3].tolist()


def plate(path, out, text, town, name=None, body='Body'):
    """one whole plate as a glb"""
    sc = build.scene({m.name: m for m in build.pieces()}, out, ((text, town, 'private', body, 0),))
    if name:
        V, T, F = [], [], []; step = min(NAME_STEP, NAME_MAX / len(name)); nr = step / NAME_STEP; cw, ch = CELL
        for i, c in enumerate(name):
            if c == ' ': continue
            k = CHARS.index(c); x = (i - (len(name) - 1) / 2) * step; w, h = cw / CELL_K * nr / 2, ch / CELL_K / 2; u, v = k % 12 * cw, k // 12 * ch; o = len(V)
            V += [(x - w, NAME_Y - h, 2.4), (x + w, NAME_Y - h, 2.4), (x + w, NAME_Y + h, 2.4), (x - w, NAME_Y + h, 2.4)]; T += [(u / 1024, 1 - (v + ch) / 512), ((u + cw) / 1024, 1 - (v + ch) / 512), ((u + cw) / 1024, 1 - v / 512), (u / 1024, 1 - v / 512)]; F += [(o, o + 1, o + 2), (o, o + 2, o + 3)]
        q = trimesh.Trimesh(np.array(V) / 1000, F, process=False); q.visual = TextureVisuals(uv=np.array(T), material=PBRMaterial(name='Name', baseColorTexture=Image.open(out + '/plate_names.png'), alphaMode='BLEND', roughnessFactor=.45, metallicFactor=0.)); sc.add_geometry(q)
    sc.export(path, include_normals=True)


JOBS = {
 # photo, crop of the screenshot, corners, inset, middle of the photo; the plate; the light
 '5j': dict(photo='5j1638.jpg', crop=(290, 200, 905, 480), pts=[(389, 274), (784, 272.5), (779, 427), (404, 429)], inset=2., mid=(595, 329), plate=dict(text='5J-1638', town='36', name='APEX WISH', body='Body2'), hdr='city.exr', turn=20, strength=1.5, car=(.10, .09, .11)),
 'bgo': dict(photo='bgo.jpg', crop=(320, 860, 550, 1010), pts=[(343, 907.2), (524.7, 891.7), (532.5, 974.2), (348.3, 989.7)], inset=2., mid=(360, 640), up=4, plate=dict(text='6R-5379', town='11', name='LIBERTY T-40X', body='Body2'), hdr='city.exr', turn=120, strength=1.0, sun=(2.6, (-.5, -.6, .9)), car=(.03, .03, .035)),
}


def main(out, photos, which):
    for n in which:
        J = JOBS[n]; x0, y0, x1, y1 = J['crop']; k = J.get('up', 2); mid = J.get('mid', ((x0 + x1) / 2, (y0 + y1) / 2)); print(n); f, R, t = pose([(x, y) for x, y in J['pts']], J['inset'], mid, J.get('f'))
        plate(f'{out}/cmp_{n}.glb', out, **J['plate'])
        job = dict(glb=f'{out}/cmp_{n}.glb', out=f'{out}/cmp_{n}_ours.png', size=((x1 - x0) * k, (y1 - y0) * k), f=f * k, mid=((mid[0] - x0) * k, (mid[1] - y0) * k), pose=(R, t), **{q: J[q] for q in ('hdr', 'turn', 'strength', 'sun', 'car', 'exposure') if q in J})
        json.dump(job, open(f'{out}/cmp_{n}.json', 'w')); r = subprocess.run([BL, '-b', '-t', '2', '--factory-startup', '--python', build.HERE + '/look.py', '--', 'job', out, f'{out}/cmp_{n}.json'], capture_output=True, text=True, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
        if not os.path.exists(job['out']) or 'Traceback' in r.stdout + r.stderr: print((r.stdout + r.stderr)[-1500:])
        a = Image.open(f'{photos}/{J["photo"]}').convert('RGB').crop(J['crop']); b = Image.open(job['out']).convert('RGB'); a = a.resize(b.size, Image.LANCZOS)
        if J.get('blur', n in ('bgo', '5j')): b = b.resize((b.width // k, b.height // k), Image.LANCZOS).resize(b.size, Image.LANCZOS)
        wide = a.width > a.height * 1.35; s = Image.new('RGB', (a.width, a.height * 2 + 8) if wide else (a.width * 2 + 8, a.height)); s.paste(a, (0, 0)); s.paste(b, (0, a.height + 8) if wide else (a.width + 8, 0)); s.save(f'{out}/cmp_{n}.png'); print('  ', s.size)


if __name__ == '__main__': main(sys.argv[1], sys.argv[2], sys.argv[3:] or list(JOBS))
