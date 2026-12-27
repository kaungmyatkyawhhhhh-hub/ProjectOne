"""run.py: tests the crates and the Night Market without Studio, on the game's own files.
Makes a car / part list out of src/shared (Cars, CarMeta, PartData), then test.lua runs CrateLogic, CrateRules,
NightRules, server/Crates and server/NightMarket under plain Lua 5.4 with a small stand-in for Roblox: 1,000,000
Premium crates, the pity, duplicates, double taps, two players for the last one, a plate store that is slow or down.
Usage: python tools/market/run.py [crates]      (about 10 s; needs lua 5.4: on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.normpath(os.path.join(HERE, "..", "..", "src"))
read = lambda n: open(os.path.join(SRC, "shared", n + ".lua"), encoding="utf-8").read()

cars, meta, parts = read("Cars"), read("CarMeta"), read("PartData")
META = {m[0]: m[1:] for m in re.findall(r'(\w+) = \{ p = (\d+), s = "(\w)", r = "(\w+)" \}', meta)}


def ids(name):
    s = cars.index("Cars." + name + " = {")
    return set(re.findall(r"(\w+) = true", cars[s:cars.index("} ::", s)]))


off, old = ids("RETIRED"), ids("OLD_MODELS")
rows, names = [], {}
for line in re.findall(r'\{ Id = "[^\n]*', cars[cars.index("local list: { CarSpec } = {"):cars.index("Cars.RETIRED = {")]):
    i = re.search(r'Id = "(\w+)"', line)[1]
    model = re.search(r'Model = "(\w+)"', line)
    if i in off or (model[1] if model else i) in old or "Pending = true" in line or i not in META:
        continue
    rows.append(i)
    names[i] = re.search(r'Name = "([^"]+)"', line)[1]
rows += [i for i in ("bugotti_veyron_sport", "bugotti_veyron_top") if i in META and i not in rows]
out = ["return {"]
for i in rows:
    p, s, r = META[i]
    out.append('\t{ Id = "%s", Name = "%s", Price = %s, Source = "%s", Rarity = "%s" },' % (i, names.get(i, i), p, "Local" if s == "L" else "Import", r))
out.append("}, {")
real = {m[0]: (int(m[1]), int(m[2])) for m in re.findall(r"(\w+) = \{ (\d+), (\d+) \}", parts[parts.index("PartData.Real = {"):parts.index("PartData.RealShare")])}
share = dict(C=0, U=0.2, R=0.5, E=0.8, L=1)
word = dict(C="Common", U="Uncommon", R="Rare", E="Epic", L="Legendary")
for slot, body in re.findall(r'\nadd\("(\w+)", "[^"]*", \{\n(.*?)\n\}\)', parts, re.S):
    for letter, pid, name, icon, rest in re.findall(r'\{ "(\w)", "(\w+)", "([^"]+)", "(\w+)", ([^\n]*)', body):
        lo, hi = real.get(slot, (0, 0))
        more = "".join(", " + m for m in re.findall(r'(?:needs|perk|desc) = "[^"]*"', rest))
        out.append('\t%s = { slot = "%s", rarity = "%s", list = %d, name = "%s", icon = "%s"%s },' % (pid, slot, word[letter], round((lo + (hi - lo) * share[letter]) / 10) * 10, name, icon, more))
cats = parts[parts.index("PartData.Cats = {") + 16:]
out.append("}, " + cats[:cats.index("\n}") + 2])

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")


def data():
    path = os.path.join(own_tmp(), "data.lua")
    open(path, "w", encoding="utf-8").write("\n".join(out))
    return path


if __name__ == "__main__":
    t = time.time()
    code = subprocess.call([lua, os.path.join(HERE, "test.lua"), SRC, data(), sys.argv[1] if len(sys.argv) > 1 else "1000000"])
    print("%d cars, %.1f s" % (len(rows), time.time() - t))
    sys.exit(code)
