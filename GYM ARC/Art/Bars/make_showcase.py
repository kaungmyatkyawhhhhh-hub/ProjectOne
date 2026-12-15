from PIL import Image, ImageDraw, ImageFont
import os, sys; SUF = sys.argv[1] if len(sys.argv) > 1 else ""; os.chdir(os.path.join(os.environ.get("BARS_OUT", os.path.dirname(os.path.abspath(__file__))), "render"))
f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 30); fs = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 22)
names = ["GYM BAR", "POWER BAR", "BLACK IRON BAR", "TITAN BAR", "JUGGERNAUT BAR", "LEGEND BAR"]
s = Image.new("RGB", (2100, 1320), (18, 18, 20)); d = ImageDraw.Draw(s)
d.text((20, 15), "GYM ARC bars (Blender renders)", fill="white", font=f)
for i in range(6):
    x, y = (i % 3) * 700, 60 + (i // 3) * 450
    s.paste(Image.open(f"hero_T{i+1}.png").convert("RGB").resize((700, 450)), (x, y)); d.text((x + 16, y + 12), f"{i+1}  {names[i]}", fill=(235, 225, 200), font=fs)
    s.paste(Image.open(f"collar_T{i+1}.png").convert("RGB").resize((350, 300)), (i * 350, 960))
d.text((20, 1265), "inner collars, the lifter's side", fill=(180, 180, 185), font=fs)
s.save(f"bars_showcase{SUF}.jpg", quality=90)
E = Image.open("endcaps_face.png").convert("RGB"); cell = E.height // 6; row = Image.new("RGB", (1200, 200))
for i in range(6):
    row.paste(E.crop((E.width // 2 - cell // 2, i * cell + (E.height - 6 * cell) // 2, E.width // 2 + cell // 2, (i + 1) * cell)).resize((200, 200)), (i * 200, 0))
row.save(f"endcaps_row{SUF}.jpg", quality=90)
