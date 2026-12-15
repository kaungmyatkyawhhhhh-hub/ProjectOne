import json, sys
from PIL import Image, ImageDraw, ImageFont
R = json.load(open(sys.argv[1]))
S = 4; X0, X1, Z0, Z1 = -162, 153, -92, 20
W, H = int((X1 - X0) * S), int((Z1 - Z0) * S)
im = Image.new("RGB", (W, H), (24, 25, 28)); d = ImageDraw.Draw(im)
def px(x, z): return ((x - X0) * S, (Z1 - z) * S)
ZC = {"FreeWeights": (55, 45, 40), "Power": (45, 50, 58), "Machines": (40, 52, 45), "Cardio": (55, 45, 58), "Mat": (50, 50, 40), "Walkways": (70, 70, 70), "ArmRoom": (60, 42, 30)}
GROUP = {"chest": ("FlatBench InclineBench ProFlatBench ProInclineBench", (230, 120, 90)),
         "legs": ("SquatRack ProSquatRack HackSquat ProHackSquat LegPress ProLegPress LegCurl CalfRaise HipThrust", (110, 170, 240)),
         "back": ("Deadlift ProDeadlift BarbellRow ProBarbellRow OverheadPress ProOverheadPress", (240, 200, 90)),
         "arms": ("BicepCurl TricepPushdown LateralRaise ReverseFly CableWoodchop Shrugs", (170, 120, 230)),
         "body": ("PullUpBar ProPullUpBar Dips HangingLegRaise CrunchBench ProCrunchBench", (110, 210, 140)),
         "cardio": ("Treadmill ProTreadmill Bike Rower", (230, 110, 180)),
         "db": ("DBCurl ProDBCurl DumbbellRack PlateTree", (150, 150, 150))}
def col(n):
    for g, (names, c) in GROUP.items():
        if n in names.split(): return c
    return (200, 200, 200)
for r in R:
    if r["k"] == "f":
        a = px(r["x"] - r["hx"], r["z"] + r["hz"]); b = px(r["x"] + r["hx"], r["z"] - r["hz"])
        d.rectangle([a, b], fill=ZC.get(r["n"], (40, 40, 40)), outline=(90, 90, 90))
        d.text((a[0] + 4, a[1] + 4), r["n"], fill=(200, 200, 200))
for r in R:
    if r["k"] == "m":
        a = px(r["x"] - r["hx"], r["z"] + r["hz"]); b = px(r["x"] + r["hx"], r["z"] - r["hz"])
        d.rectangle([a, b], fill=col(r["n"]), outline=(0, 0, 0))
        if r["n"] not in ("DBCurl", "ProDBCurl", "DumbbellRack"):
            d.text((a[0], b[1] + 1), r["n"].replace("Pro", "P.")[:10], fill=(235, 235, 235))
    elif r["k"] == "n":
        c = px(r["x"], r["z"]); d.ellipse([c[0] - 4, c[1] - 4, c[0] + 4, c[1] + 4], fill=(255, 60, 60))
y = 6
for g, (_, c) in GROUP.items():
    d.rectangle([W - 120, y, W - 108, y + 12], fill=c); d.text((W - 102, y), g, fill=(230, 230, 230)); y += 18
d.text((8, H - 16), "GYM ARC main hall plan, v-relayout 15 Dec (north = facade at top, mirror wall at bottom; red dots = NPCs)", fill=(230, 230, 230))
im.save(sys.argv[2]); print(im.size)
