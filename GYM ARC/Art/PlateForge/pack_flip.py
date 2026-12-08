# flip/f_00..26.png (682 px) -> 3 sheets of 3x3 frames at 341 px (1023 -> padded 1024) + stills at 512, + a preview strip
from PIL import Image
import glob, os
fs = sorted(glob.glob("flip/f_*.png"))
os.makedirs("flip/upload", exist_ok=True)
for s in range(0, len(fs), 9):
    sheet = Image.new("RGB", (1024, 1024))
    for i, f in enumerate(fs[s:s + 9]):
        sheet.paste(Image.open(f).convert("RGB").resize((341, 341), Image.LANCZOS), ((i % 3) * 341, (i // 3) * 341))
    sheet.save(f"flip/upload/forge_sheet_{s // 9 + 1}.png")
for n in ("still_anvil", "still_plate", "still_hot"):
    Image.open(f"flip/{n}.png").resize((512, 512), Image.LANCZOS).save(f"flip/upload/forge_{n}.png")
strip = Image.new("RGB", (9 * 170, 3 * 170))
for i, f in enumerate(fs): strip.paste(Image.open(f).convert("RGB").resize((170, 170)), ((i % 9) * 170, (i // 9) * 170))
strip.save("flip/preview_all_frames.jpg")
print(len(fs), "frames")
