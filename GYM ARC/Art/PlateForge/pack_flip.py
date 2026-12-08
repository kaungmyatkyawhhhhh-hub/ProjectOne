# flip/f_00..47.png (512 px) -> 3 sheets of 4x4 frames at 256 px + stills at 512, + a preview strip
from PIL import Image
import glob, os
fs = sorted(glob.glob("flip/f_*.png"))
os.makedirs("flip/upload", exist_ok=True)
for old in glob.glob("flip/upload/forge_sheet_*.png"): os.remove(old)
for s in range(0, len(fs), 16):  # 4x4 frames of 256 px per 1024 sheet
    sheet = Image.new("RGB", (1024, 1024))
    for i, f in enumerate(fs[s:s + 16]):
        sheet.paste(Image.open(f).convert("RGB").resize((256, 256), Image.LANCZOS), ((i % 4) * 256, (i // 4) * 256))
    sheet.save(f"flip/upload/forge_sheet_{s // 16 + 1}.png")
for n in ("still_anvil", "still_plate", "still_hot"):
    Image.open(f"flip/{n}.png").resize((512, 512), Image.LANCZOS).save(f"flip/upload/forge_{n}.png")
strip = Image.new("RGB", (12 * 128, 4 * 128))
for i, f in enumerate(fs): strip.paste(Image.open(f).convert("RGB").resize((128, 128)), ((i % 12) * 128, (i // 12) * 128))
strip.save("flip/preview_all_frames.jpg")
print(len(fs), "frames")
