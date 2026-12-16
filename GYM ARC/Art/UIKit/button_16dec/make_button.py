# LOADLINE finished button layers (16 Dec, owner on the TRAIN button: "This looks so low effort and low quality").
# Same geometry as loadline_15dec/make_clip.py: 128x128, ONE clipped bottom-right corner (28 px), 9-slice
# SliceCenter Rect(32, 32, 96, 96). All white + alpha, tinted in Studio with ImageColor3.
#   btn_outline.png : a solid ~6 px ring (≈2.5 px at SliceScale 0.43) -> tint near-black, round face + lip together
#   btn_rim.png     : inner light edge just inside the outline: bright along the top, faint down the sides, none at the
#                     bottom (alpha constant along the stretched middle, so it 9-slices cleanly)
#   btn_sheen.png   : a soft white band in the top slice only (fades to 0 by row 30)
# Checks: every column of the middle rows (32..96) is identical, and every row of the middle columns is identical.
from PIL import Image, ImageDraw, ImageChops, ImageFilter
import numpy as np, os
S, K, CLIP = 128, 4, 28
OUT = os.path.dirname(os.path.abspath(__file__))

def mask(inset):
	m = Image.new("L", (S * K, S * K), 0)
	s, c, i = S * K, CLIP * K, inset * K
	pts = [(i, i), (s - i, i), (s - i, s - c - i * 0.4), (s - c - i * 0.4, s - i), (i, s - i)]
	ImageDraw.Draw(m).polygon(pts, fill=255)
	return m

def save(alpha_big, name):
	a = alpha_big.resize((S, S), Image.LANCZOS)
	im = Image.new("RGBA", (S, S), (255, 255, 255, 0)); im.putalpha(a)
	im.save(os.path.join(OUT, name))
	arr = np.array(a, dtype=int)
	mid = arr[40:88, :]
	assert (mid == mid[0:1, :]).all(), name + ": changes along y in the middle"
	midc = arr[:, 40:88]
	assert (midc == midc[:, 0:1]).all(), name + ": changes along x in the middle"
	return im

# 1) outline ring
ring = ImageChops.subtract(mask(0), mask(6))
save(ring, "btn_outline.png")

# 2) rim light: a 2.5 px ring just inside the outline, weighted by side
inner_ring = ImageChops.subtract(mask(6), mask(8.5))
w = np.zeros((S * K, S * K), dtype=float)
ys = np.arange(S * K)[:, None] / K
xs = np.arange(S * K)[None, :] / K
top = np.clip((20 - ys) / 12, 0, 1)            # top edge band: 1 near the top, 0 below row 20
side = 0.22 * np.clip((96 - ys) / 30, 0, 1)    # sides: faint, fading out inside the bottom slice
side = np.where(ys < 96, 0.22, side)
w = np.maximum(top * 0.75, side)
w = np.where(ys > 100, 0, w)                   # nothing along the bottom / clipped corner
rim = (np.array(inner_ring, dtype=float) * w).clip(0, 255).astype("uint8")
save(Image.fromarray(rim), "btn_rim.png")

# 3) sheen: soft band across the top, inside the face, gone by row 30
sheen = np.array(mask(8), dtype=float) / 255
band = np.clip((30 - ys) / 22, 0, 1) ** 1.4 * 0.16
sh = (sheen * band * 255).clip(0, 255).astype("uint8")
save(Image.fromarray(sh), "btn_sheen.png")

# preview: ember + carbon button on carbon, 3x
def comp(face_top, face_bot, lip, outline, w=300, h=64):
	from PIL import Image as I
	sc = 0.43 * 3
	def nine(img, W, H, tint, alpha=1.0):
		src = img.resize((int(S * sc), int(S * sc)), I.LANCZOS)
		c = int(32 * sc); W, H = int(W), int(H)
		out = I.new("RGBA", (W, H), (0, 0, 0, 0))
		bx = [0, c, src.width - c, src.width]; by = bx
		tx = [0, c, W - c, W]; ty = [0, c, H - c, H]
		for i in range(3):
			for j in range(3):
				p = src.crop((bx[i], by[j], bx[i + 1], by[j + 1])).resize((max(1, tx[i + 1] - tx[i]), max(1, ty[j + 1] - ty[j])))
				out.paste(p, (tx[i], ty[j]))
		r, g, b = tint
		arr = np.array(out).astype(float)
		arr[..., 0] = r; arr[..., 1] = g; arr[..., 2] = b; arr[..., 3] *= alpha
		return I.fromarray(arr.astype("uint8"))
	fill = I.open(os.path.join(OUT, "..", "loadline_15dec", "clip_fill.png"))
	W, H = w, h; lipH = 5
	bg = I.new("RGBA", (W + 40, H + 40), (21, 22, 26, 255))
	lipl = nine(fill, W, H, lip); bg.alpha_composite(lipl, (20, 20))
	face = nine(fill, W, H - lipH, (255, 255, 255))
	g = np.linspace(0, 1, H - lipH)[:, None]
	ft, fb = np.array(face_top, float), np.array(face_bot, float)
	arr = np.array(face).astype(float)
	for k in range(3): arr[..., k] = ft[k] * (1 - g) + fb[k] * g
	bg.alpha_composite(I.fromarray(arr.astype("uint8")), (20, 20))
	bg.alpha_composite(nine(I.open(os.path.join(OUT, "btn_sheen.png")), W, H - lipH, (255, 255, 255)), (20, 20))
	bg.alpha_composite(nine(I.open(os.path.join(OUT, "btn_rim.png")), W, H - lipH, (255, 214, 190)), (20, 20))
	bg.alpha_composite(nine(I.open(os.path.join(OUT, "btn_outline.png")), W, H, outline), (20, 20))
	return bg
a = comp((255, 140, 96), (214, 88, 52), (122, 44, 26), (26, 10, 6))
b = comp((70, 73, 81), (44, 46, 52), (18, 19, 22), (8, 8, 10))
sheet = Image.new("RGBA", (a.width, a.height * 2), (21, 22, 26, 255)); sheet.alpha_composite(a, (0, 0)); sheet.alpha_composite(b, (0, a.height))
sheet.save(os.path.join(OUT, "preview_layers.png"))
print("ok")
