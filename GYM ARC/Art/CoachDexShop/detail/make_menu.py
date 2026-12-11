# Chalkboard menu art for the Coach Dex menu board (real prices from Config.PumpShop, 8 Dec 2026).
import random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
random.seed(3)
FD = "C:/Users/kaung/AppData/Local/Roblox/Versions/version-11f155f3450f4c8e/content/fonts/"
W, H = 2048, 420
im = Image.new("RGB", (W, H), (35, 48, 42)); d = ImageDraw.Draw(im)
for _ in range(900):   # chalk dust smudges
    x, y = random.randrange(W), random.randrange(H); r = random.randint(8, 40)
    d.ellipse((x - r, y - r, x + r, y + r), fill=(40 + random.randint(0, 10), 55 + random.randint(0, 10), 48 + random.randint(0, 8)))
im = im.filter(ImageFilter.GaussianBlur(6)); d = ImageDraw.Draw(im)
title = ImageFont.truetype(FD + "LuckiestGuy-Regular.ttf", 120)
name = ImageFont.truetype(FD + "Montserrat-Black.ttf", 40)
price = ImageFont.truetype(FD + "LuckiestGuy-Regular.ttf", 56)
d.text((40, 70), "MENU", font=title, fill=(255, 214, 80))
d.text((48, 220), "COACH DEX", font=ImageFont.truetype(FD + "LuckiestGuy-Regular.ttf", 52), fill=(245, 240, 225))
d.line((370, 40, 370, H - 40), fill=(220, 220, 205), width=4)
ITEMS = [("SHAKE", 250), ("COCONUT WATER", 250), ("PRE-WORKOUT", 900), ("CREATINE", 1200), ("PROTEIN", 1200),
         ("BCAA RECOVERY", 4300), ("MASS GAINER", 5000), ("WHEY ISOLATE", 5700), ("MONSTER MIX", 9000), ("TITAN SERUM", 15000)]
cw = (W - 420) / 5
for i, (n, p) in enumerate(ITEMS):
    col, row = i % 5, i // 5
    x = 420 + col * cw; y = 40 + row * 190
    fs = 40
    while ImageFont.truetype(FD + "Montserrat-Black.ttf", fs).getlength(n) > cw - 30: fs -= 2
    d.text((x, y + (40 - fs) / 2), n, font=ImageFont.truetype(FD + "Montserrat-Black.ttf", fs), fill=(245, 240, 225))
    cx, cy, r = x + 26, y + 100, 24                                    # gold coin
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(242, 182, 50), outline=(160, 100, 20), width=5)
    d.ellipse((cx - 11, cy - 11, cx + 11, cy + 11), outline=(255, 230, 140), width=4)
    d.text((x + 64, y + 68), f"{p:,}", font=price, fill=(255, 214, 80))
for _ in range(2500):  # chalk grain over the text
    x, y = random.randrange(W), random.randrange(H)
    d.point((x, y), fill=(35 + random.randint(0, 20), 48 + random.randint(0, 20), 42 + random.randint(0, 20)))
im.save("menu_board.png"); print(im.size)
