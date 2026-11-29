# Downscale stitched frame to 1920x1080, light unsharp mask, cut into two 960x1080 PNG halves.
import sys
from PIL import Image, ImageFilter
src, stem = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGB").resize((1920, 1080), Image.LANCZOS)
im = im.filter(ImageFilter.UnsharpMask(radius=1.2, percent=60, threshold=2))
im.save(stem + "_full.png")
im.crop((0, 0, 960, 1080)).save(stem + "_L.png"); im.crop((960, 0, 1920, 1080)).save(stem + "_R.png")
print("ok")
