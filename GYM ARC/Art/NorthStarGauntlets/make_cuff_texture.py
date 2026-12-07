# The cuff's peppermint stripes as a crisp texture (u = round the cuff, v = along it, v=0 = the hand end; image row 0 =
# v=1 as Blender/Roblox read it). Numbers from sheet/build_spec.json "cuff". 4x supersampled, then Lanczos down.
import json, numpy as np
from PIL import Image
C = json.load(open('sheet/build_spec.json'))['cuff']; col = json.load(open('sheet/build_spec.json'))['colors']
W, H, SS = 2048, 512, 4
u = (np.arange(W * SS) + 0.5) / (W * SS); v = 1 - (np.arange(H * SS) + 0.5) / (H * SS)
U, Vv = np.meshgrid(u, v)
phase = (U * C['stripes'] + Vv * C['twist']) % 1.0
red = (phase < C['red_share']) & (Vv >= C['plain_bottom'])
hexc = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
img = np.where(red[..., None], hexc(col['red']), hexc(col['enamel']))
Image.fromarray(img.astype(np.uint8)).resize((W, H), Image.LANCZOS).save('tex/cuff_stripes.png')
print('ok')
