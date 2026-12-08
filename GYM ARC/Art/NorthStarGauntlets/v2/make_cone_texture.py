# v2 peppermint cone texture: u = round the cone (0..1), v = along it (0 wrist end .. 1 rim end).
# 8 thick diagonal stripes about 45 deg on the measured cone (circumference ~2.9 H, length ~0.38 H), supersampled.
import numpy as np
from PIL import Image
W, H, SS = 1024, 256, 4
N, TWIST = 8, 1.05          # stripes round the cone, stripe periods of shift from end to end
RED = np.array([217, 38, 38]); WHITE = np.array([246, 239, 226])
u = (np.arange(W * SS) + 0.5) / (W * SS); v = (np.arange(H * SS) + 0.5) / (H * SS)
U, V = np.meshgrid(u, v)
red = (np.floor(U * N + V * TWIST) % 2) == 0
img = np.where(red[..., None], RED, WHITE).astype(np.float32)
img = img.reshape(H, SS, W, SS, 3).mean(axis=(1, 3))
Image.fromarray(img.astype(np.uint8)).save('cone_stripes.png')
print('ok')
