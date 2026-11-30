# post.py: the navy outline and the 256 px export for the HUD icons (run after hud_icons.py).
#   python post.py <out_dir>
# Writes <name>.png (256 px, transparent, navy outline) and sheet.png (all of them on navy, at 256 and at 48 px).
import sys, glob, os
from PIL import Image, ImageFilter, ImageDraw

out = sys.argv[1] if len(sys.argv) > 1 else "out"
NAVY = (16, 28, 45)   # (v2: #101C2D, the reviewers' outline colour)
OUTLINE = 22  # px at the 640 px render (v2: about 2 px at a 48 px tile; 9 px vanished at that size)
SIZE = 256

done = []
for path in sorted(glob.glob(os.path.join(out, "*_raw.png"))):
    name = os.path.basename(path)[:-8]
    im = Image.open(path).convert("RGBA")
    box = im.getchannel("A").getbbox()
    im = im.crop(box)
    side = max(im.size) + 4 * OUTLINE
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
    alpha = canvas.getchannel("A")
    # the outline: the silhouette grown by OUTLINE px, in navy, under the art
    grown = alpha.filter(ImageFilter.MaxFilter(2 * OUTLINE + 1)).filter(ImageFilter.GaussianBlur(1.2)).point(lambda a: 255 if a > 110 else 0)
    grown = grown.filter(ImageFilter.GaussianBlur(0.8))
    line = Image.new("RGBA", canvas.size, NAVY + (0,))
    line.putalpha(grown)
    final = Image.alpha_composite(line, canvas).resize((SIZE, SIZE), Image.LANCZOS)
    final.save(os.path.join(out, name + ".png"))
    done.append((name, final))

# the check sheet: 256 px on the panel navy, and the real 48 px size underneath
cols = 6
rows = (len(done) + cols - 1) // cols
sheet = Image.new("RGB", (cols * 280, rows * 380), (38, 60, 87))
d = ImageDraw.Draw(sheet)
for i, (name, im) in enumerate(done):
    x, y = (i % cols) * 280 + 12, (i // cols) * 380 + 10
    sheet.paste(im, (x, y), im)
    small = im.resize((48, 48), Image.LANCZOS)
    d.rounded_rectangle([x + 90, y + 268, x + 166, y + 344], 12, fill=NAVY)
    sheet.paste(small, (x + 104, y + 276), small)
    d.text((x + 100, y + 350), name, fill=(245, 247, 252))
sheet.save(os.path.join(out, "sheet.png"))
print("ok", len(done))
