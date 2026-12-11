# NorthStar glow sprites (7 Dec 2026, owner: "it look just like a part floating"): a soft bloom and a lens-flare cross,
# white on transparent (tinted in game). 512 px, premultiplied-safe (colour stays white, only alpha varies).
import numpy as np
from PIL import Image
N = 512
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
cx = cy = (N - 1) / 2
dx, dy = (x - cx) / (N / 2), (y - cy) / (N / 2)
r = np.sqrt(dx * dx + dy * dy)

def save(alpha, name):
    a = np.clip(alpha, 0, 1)
    img = np.zeros((N, N, 4), np.uint8)
    img[..., :3] = 255
    img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(f"textures/{name}.png")

# bloom: hot core + wide soft falloff, fades to 0 well before the edge
core = np.exp(-(r / 0.10) ** 2)
soft = np.exp(-(r / 0.38) ** 2) * 0.55
wide = np.clip(1 - r, 0, 1) ** 3 * 0.25
save((core + soft + wide) * np.clip((1 - r) / 0.15, 0, 1), "ns_glow")

# flare: 4 long thin spikes + 4 short diagonals + a small ring, all fading to the edge
def spike(ang, length, width):
    c, s = np.cos(ang), np.sin(ang)
    u = dx * c + dy * s
    v = -dx * s + dy * c
    along = np.clip(1 - np.abs(u) / length, 0, 1) ** 2.2
    return along * np.exp(-(v / (width * (0.25 + along))) ** 2)
fl = spike(0, 1.0, 0.025) + spike(np.pi / 2, 1.0, 0.025) + 0.6 * spike(np.pi / 4, 0.55, 0.02) + 0.6 * spike(-np.pi / 4, 0.55, 0.02)
ring = 0.35 * np.exp(-((r - 0.32) / 0.012) ** 2)
fl = fl + ring + np.exp(-(r / 0.06) ** 2)
save(fl * np.clip((1 - r) / 0.1, 0, 1), "ns_flare")
print("ok")
