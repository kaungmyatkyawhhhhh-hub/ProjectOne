# GYM ARC held items v2 (16 Dec 2026, owner: "remodel our items too cuz they look bad"): printed wrap labels.
# One 1024x256 wrap per item: u 0..1 goes once round the tub, the FRONT panel is the middle (u 0.5 = the face toward
# the camera / -Z in Roblox). Premium dark label (Silver's-style restraint): charcoal, the item's colour band, Montserrat.
import os, random
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = r"C:\ObsidianOne\Claude+Obsidian\Roblox Playbook\Tools\fonts\Montserrat.ttf"
FONTI = r"C:\ObsidianOne\Claude+Obsidian\Roblox Playbook\Tools\fonts\Montserrat-Italic.ttf"

def font(size, weight, italic=False):
    f = ImageFont.truetype(FONTI if italic else FONT, size)
    try: f.set_variation_by_axes([weight])
    except Exception: pass
    return f

# id: (line1, line2, claim, colour, kind)
ITEMS = {
    "Creatine": ("CREATINE", "MONOHYDRATE", "+25% EXP EVERY REP", "#E8343C"),
    "ProteinPowder": ("PROTEIN", "POWDER", "+25% GROWTH SPURT", "#F0882A"),
    "Supplements": ("DAILY", "SUPPLEMENTS", "+10% ALL GAINS", "#36C26B"),
    "PreWorkout": ("PRE", "WORKOUT", "+25% REP SPEED", "#36C2C2"),
    "ElitePreWorkout": ("PUMP", "SUPPLEMENT", "+30% REP SPEED  ·  AUTO REP", "#AA50FF"),
    "GainsSupp": ("GAINS", "SUPPLEMENT", "+60% EXP  ·  AUTO REP", "#F5BE28"),
    "StaminaSupp": ("RECOVERY", "SUPPLEMENT", "-35% STAMINA PER REP", "#3CC8B4"),
    "StarterBoost": ("2X EXP", "BOOST", "DOUBLE EXP EVERY REP", "#F6C75A"),
    "CoconutWater": ("COCONUT", "WATER", "STAMINA REFILLS 50% FASTER", "#3F8CFF"),
    "Shake": ("GYM ARC", "SHAKER", "", "#8E5CF0"),
}

def hexrgb(h): h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

def make(item, spec, W=1024, H=256):
    l1, l2, claim, col = spec
    c = hexrgb(col)
    dark = tuple(int(v * 0.35) for v in c)
    im = Image.new("RGB", (W, H), (20, 21, 24))
    d = ImageDraw.Draw(im)
    rnd = random.Random(item)
    for y in range(H):                                     # soft vertical sheen
        k = 1 + 0.10 * (1 - abs(y - H * 0.35) / (H * 0.65))
        d.line([(0, y), (W, y)], fill=tuple(min(255, int(v * k)) for v in (20, 21, 24)))
    # colour band at the bottom, all the way round, with a thin gold line above it
    d.rectangle([0, int(H * 0.74), W, H], fill=c)
    d.rectangle([0, int(H * 0.74), W, int(H * 0.74) + 3], fill=(210, 162, 74))
    d.rectangle([0, int(H * 0.06), W, int(H * 0.06) + 2], fill=(210, 162, 74))
    # FRONT panel (u 0.33..0.67)
    cx = W // 2
    g = font(17, 700)
    d.text((cx, int(H * 0.16)), "G Y M   A R C", font=g, fill=(210, 162, 74), anchor="mm")
    big = 60
    while d.textbbox((0, 0), l1, font=font(big, 900, True))[2] > 200 and big > 20: big -= 2   # fits the front (~ +-35 deg of the curve)
    sub = 26
    while d.textbbox((0, 0), l2, font=font(sub, 800, True))[2] > 190 and sub > 12: sub -= 1
    d.text((cx + 3, int(H * 0.38) + 3), l1, font=font(big, 900, True), fill=(0, 0, 0), anchor="mm")
    d.text((cx, int(H * 0.38)), l1, font=font(big, 900, True), fill=(245, 243, 238), anchor="mm")
    d.text((cx, int(H * 0.59)), l2, font=font(sub, 800, True), fill=c, anchor="mm")
    if claim:
        cs = 18
        while d.textbbox((0, 0), claim, font=font(cs, 800))[2] > 230 and cs > 10: cs -= 1
        d.text((cx, int(H * 0.87)), claim, font=font(cs, 800), fill=dark, anchor="mm")
    # ember tick left of the name
    tw = d.textbbox((cx, int(H * 0.38)), l1, font=font(big, 900, True), anchor="mm")
    d.rectangle([tw[0] - 18, int(H * 0.27), tw[0] - 12, int(H * 0.52)], fill=(224, 85, 42))
    # BACK: supplement-facts block + barcode (u 0..0.25 and 0.75..1 wrap round to the back)
    fx = int(W * 0.06)
    d.text((fx, int(H * 0.15)), "SUPPLEMENT FACTS", font=font(15, 800), fill=(230, 228, 222), anchor="lm")
    for i in range(6):
        y = int(H * 0.25) + i * 15
        d.line([(fx, y), (fx + 170, y)], fill=(70, 72, 78), width=1)
        d.rectangle([fx, y + 4, fx + rnd.randint(60, 120), y + 9], fill=(150, 150, 150))
        d.rectangle([fx + 140, y + 4, fx + 168, y + 9], fill=(150, 150, 150))
    bx = int(W * 0.80)
    d.rectangle([bx - 4, int(H * 0.2) - 4, bx + 104, int(H * 0.6) + 4], fill=(240, 240, 236))
    x = bx
    while x < bx + 100:
        w = rnd.choice((1, 1, 2, 3)); d.rectangle([x, int(H * 0.2), x + w - 1, int(H * 0.6)], fill=(15, 15, 15)); x += w + rnd.choice((1, 2))
    d.text((bx + 50, int(H * 0.66)), "2 LB  ·  907 G", font=font(14, 700), fill=(200, 198, 192), anchor="mm")
    out = os.path.join(HERE, "labels", item + "_v2.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    im.save(out)
    return out

if __name__ == "__main__":
    for k, v in ITEMS.items(): print(make(k, v))
