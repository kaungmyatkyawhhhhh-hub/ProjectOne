# Packs toon_flipbooks.py frames into 4x4 sheets; also writes an additive copy (black bg) per sheet.
import os
from PIL import Image, ImageFilter
# (review r2: "add a 2-3 px dark ink outline") each frame gets a dark outline under it: its alpha grown by INK px
INK = {"puff": 4, "ring": 2}  # (review r3: the puff's line a touch heavier, the ring's lighter)
def inked(im, ink):
    a = im.getchannel("A").point(lambda v: 255 if v > 40 else 0)
    grown = a.filter(ImageFilter.MaxFilter(ink * 2 + 1))
    out = Image.new("RGBA", im.size, (30, 26, 36, 0)); out.putalpha(grown)
    out.alpha_composite(im)
    return out
D = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Assets\vfx\toon"
for name in ("puff", "ring"):
    sheet = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    for f in range(16):
        sheet.paste(inked(Image.open(os.path.join(D, "_frames", f"{name}_{f:02d}.png")).convert("RGBA"), INK[name]), ((f % 4) * 256, (f // 4) * 256))
    sheet.save(os.path.join(D, f"vfx_toon_{name}_flipbook4x4_1024.png"))
    prev = Image.new("RGBA", sheet.size, (30, 34, 52, 255)); prev.alpha_composite(sheet); prev.convert("RGB").save(os.path.join(D, f"_preview_{name}.jpg"))
print(os.listdir(D))
