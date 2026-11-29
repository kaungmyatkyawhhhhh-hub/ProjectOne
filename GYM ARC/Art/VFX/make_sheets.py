# Packs toon_flipbooks.py frames into 4x4 sheets; also writes an additive copy (black bg) per sheet.
import os
from PIL import Image
D = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Assets\vfx\toon"
for name in ("puff", "ring"):
    sheet = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    for f in range(16):
        sheet.paste(Image.open(os.path.join(D, "_frames", f"{name}_{f:02d}.png")).convert("RGBA"), ((f % 4) * 256, (f // 4) * 256))
    sheet.save(os.path.join(D, f"vfx_toon_{name}_flipbook4x4_1024.png"))
    prev = Image.new("RGBA", sheet.size, (30, 34, 52, 255)); prev.alpha_composite(sheet); prev.convert("RGB").save(os.path.join(D, f"_preview_{name}.jpg"))
print(os.listdir(D))
