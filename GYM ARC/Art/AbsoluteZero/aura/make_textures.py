# AZ sprites (white on transparent, tinted in game): a 6-arm snowflake for the ice dust (sheet panel 6) and a 6-point
# frost flash star for the freeze pulse (panel 5 frame 3). Soft glows reuse NorthStar's white ns_glow / ns_flare.
import numpy as np
from PIL import Image
N = 256; y, x = np.mgrid[0:N, 0:N].astype(np.float32); c = (N - 1) / 2; dx, dy = (x - c) / (N / 2), (y - c) / (N / 2)
def save(a, name):
    img = np.zeros((N, N, 4), np.uint8); img[..., :3] = 255; img[..., 3] = (np.clip(a, 0, 1) * 255).astype(np.uint8)
    Image.fromarray(img, 'RGBA').save('textures/%s.png' % name)
def bar(ang, l0, l1, w):
    u = dx * np.cos(ang) + dy * np.sin(ang); v = -dx * np.sin(ang) + dy * np.cos(ang)
    return ((u > l0) & (u < l1)) * np.exp(-(v / w) ** 2) * np.clip((l1 - u) / 0.08, 0, 1)
flake = np.zeros((N, N), np.float32)
for k in range(6):
    a = k * np.pi / 3; flake = np.maximum(flake, bar(a, 0, 0.92, 0.035))
    for t, L in ((0.45, 0.22), (0.7, 0.15)):
        px, py = np.cos(a) * t, np.sin(a) * t
        for s in (1, -1):
            b = a + s * np.pi / 3; u = (dx - px) * np.cos(b) + (dy - py) * np.sin(b); v = -(dx - px) * np.sin(b) + (dy - py) * np.cos(b)
            flake = np.maximum(flake, ((u > 0) & (u < L)) * np.exp(-(v / 0.03) ** 2))
r = np.sqrt(dx * dx + dy * dy); flake = np.maximum(flake, np.exp(-(r / 0.12) ** 2))
save(flake + 0.25 * np.exp(-(r / 0.5) ** 2), 'az_snowflake')
star = np.exp(-(r / 0.12) ** 2) + 0.35 * np.exp(-(r / 0.4) ** 2)
for k in range(6):
    a = k * np.pi / 3; u = dx * np.cos(a) + dy * np.sin(a); v = -dx * np.sin(a) + dy * np.cos(a)
    star += (u > 0) * np.clip(1 - u, 0, 1) ** 2.5 * np.exp(-(v / (0.02 + 0.05 * np.clip(1 - u, 0, 1))) ** 2)
save(star * np.clip((1 - r) / 0.1, 0, 1), 'az_flash')
