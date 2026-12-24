"""photo_ids.py: the studio photos (car_photos.py, part_photos.py) -> Roblox picture ids -> the client's tables.
  python tools/ui_pack/photo_ids.py stage <empty folder>   copies every photo that is new or was changed since its upload there and
                                                           prints their addresses for Studio's upload_image (serve the folder:
                                                           python -m http.server 34999 --bind 127.0.0.1)
  python tools/ui_pack/photo_ids.py take <same folder> <answers.json>   { address: "rbxassetid://..." } from upload_image (the folder: what
                                                           was really uploaded); without both: only writes the tables
The ids live in tools/ui_pack/photo_ids.json { file: [sha1, id] }. Writes src/client/CarPhotos.lua and the Photo table of PartArt.lua."""
import hashlib
import json
import os
import re
import shutil
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
DIRS = {"car": os.path.join(ROOT, "imports", "ui_pack", "carphotos"), "part": os.path.join(ROOT, "imports", "ui_pack", "partphotos")}
STORE = os.path.join(HERE, "photo_ids.json")
store = json.load(open(STORE)) if os.path.exists(STORE) else {}
files = {}
for kind, d in DIRS.items():
    for n in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        if n.endswith(".png"):
            files[kind + "." + n] = os.path.join(d, n)
sha = lambda p: hashlib.sha1(open(p, "rb").read()).hexdigest()
todo = [k for k, p in files.items() if store.get(k, [""])[0] != sha(p)]


def save(p, s):
    old = open(p, "rb").read() if os.path.exists(p) else b""
    b = s.replace("\n", "\r\n").encode() if b"\r\n" in old else s.encode()
    if b != old:
        open(p, "wb").write(b)


def tables():
    rows, left = [], []
    for n in sorted({k[4:-6] for k in files if k.startswith("car.")}):
        p, d = store.get("car.%s_p.png" % n), store.get("car.%s_d.png" % n)
        if not (p and d):
            left.append(n)
            continue
        w, h = Image.open(files["car.%s_p.png" % n]).size
        rows.append('\t%s = { "%s", "%s", %d, %d },' % (n, p[1], d[1], w, h))
    save(os.path.join(ROOT, "src", "client", "CarPhotos.lua"), """--[[
	CarPhotos (client): the studio photo of every car model (24 Dec 2026; made by tools/ui_pack/car_photos.py, written by
	tools/ui_pack/photo_ids.py: don't edit by hand). { paint layer, everything else, width, height }: the paint layer is white
	and takes the car's colour (ImageColor3), the second lies over it. Shown by MarketKit.photo / carPicture.
]]
return {
%s
} :: { [string]: { any } }
""" % "\n".join(rows))
    m = os.path.join(DIRS["part"], "map.json")
    if os.path.exists(m):
        p = os.path.join(ROOT, "src", "client", "PartArt.lua")
        s = open(p, encoding="utf-8", newline="").read()
        nl = "\r\n" if "\r\n" in s else "\n"
        rows = ['\t["%s"] = "%s",' % (icon, store["part.%s.png" % key][1]) for icon, key in sorted(json.load(open(m)).items()) if "part.%s.png" % key in store]
        s, n = re.subn(r"\tPhoto = \{.*?\}", lambda _: "\tPhoto = {" + nl + nl.join("\t" + r for r in rows) + nl + "\t}", s, count=1, flags=re.S)
        assert n == 1, "no PartArt.Photo table"
        open(p, "w", encoding="utf-8", newline="").write(s)
        print(len(rows), "part photos")
    print("cars without ids:", left or "none")


if sys.argv[1] == "stage":
    os.makedirs(sys.argv[2])  # (a new folder each time)
    for k in todo:
        shutil.copy(files[k], os.path.join(sys.argv[2], k))
    print(json.dumps(["http://127.0.0.1:34999/" + k for k in todo]))
else:
    if len(sys.argv) > 3:
        for url, i in json.load(open(sys.argv[3])).items():
            k = url.rsplit("/", 1)[1]
            assert re.fullmatch(r"rbxassetid://\d+", i), (url, i)
            store[k] = [sha(os.path.join(sys.argv[2], k)), i]
        json.dump(store, open(STORE, "w"), indent=0, sort_keys=True)
    tables()
