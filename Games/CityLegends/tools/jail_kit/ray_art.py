"""ray_art.py (27 Dec 2026): imports/ui_pack/lamp_ray.png, the light of the search lamp for its Beam (client/JailClient): the same all
along (y: a Beam lays the picture's height along its length), full in the middle and gone at both sides (x). The Beam's own Transparency does the lamp's end and the ground's end."""
import numpy as np
from PIL import Image
H, W = 128, 32
y = np.abs(np.linspace(-1, 1, H)); k = np.clip((1 - y) / .5, 0, 1); a = (k * k * (3 - 2 * k)) * (.72 + .28 * np.exp(-(y / .35) ** 2))
im = np.full((H, W, 4), 255, np.uint8); im[..., 3] = (a[:, None] * 255).astype(np.uint8); Image.fromarray(im.transpose(1, 0, 2), 'RGBA').save('imports/ui_pack/lamp_ray.png')
