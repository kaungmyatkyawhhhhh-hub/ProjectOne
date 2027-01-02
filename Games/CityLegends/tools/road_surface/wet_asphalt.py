"""wet_asphalt.py: the rain version of YgnRoadAsphalt (26 Dec 2026): the owner's own asphalt under a thin film of water.
Same colour picture (the code darkens the part); only the normal and roughness maps change: where the film lies, the stones
are covered (flat normal), the rest is damp. (2 Jan 2027, owner: "it doesnt look like rain and looks like a pattern instead": the film's big soft
areas repeated every 5 studs down the whole street. Now nothing larger than a hand is in the picture: one even wet sheen.)
  python tools/road_surface/wet_asphalt.py -> imports/sync/wet/asphalt_wet_{rough,normal}.png"""
import os
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(__file__), '..', '..')
S = os.path.join(R, 'imports', 'road_surface'); O = os.path.join(R, 'imports', 'sync', 'wet')
n = np.asarray(Image.open(os.path.join(S, 'asphalt_normal.png')).convert('RGB'), float) / 127.5 - 1
rough = np.asarray(Image.open(os.path.join(S, 'asphalt_roughness.png')).convert('L'), float) / 255
N = n.shape[0]
rng = np.random.default_rng(26)
def noise(lo, hi, p):
    f = np.fft.fftfreq(N) * N
    k = np.hypot(*np.meshgrid(f, f)); a = np.where((k >= lo) & (k <= hi), 1 / np.maximum(k, 1) ** p, 0)
    z = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * a)); return (z - z.mean()) / z.std()
f = noise(24, 160, .6)
film = np.clip((f + 0.25) / 1.1 + .5, 0, 1); film = film * film * (3 - 2 * film)
fine = noise(40, 300, .4)
r = .27 + .012 * f + .02 * fine + .10 * (rough - rough.mean())
w = (.34 - .08 * film)[..., None]
m = np.concatenate([n[..., :2] * w, n[..., 2:]], -1); m /= np.linalg.norm(m, axis=-1, keepdims=True)
os.makedirs(O, exist_ok=True)
Image.fromarray(np.uint8(np.clip(r, .05, 1) * 255)).save(os.path.join(O, 'asphalt_wet_rough.png'))
Image.fromarray(np.uint8((m + 1) * 127.5)).save(os.path.join(O, 'asphalt_wet_normal.png'))
print(N, 'film', film.mean().round(2), 'rough', r.min().round(2), r.mean().round(2), r.max().round(2))
