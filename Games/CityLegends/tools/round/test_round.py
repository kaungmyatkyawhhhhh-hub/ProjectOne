"""test_round.py: the start of a visit without Studio (vault "City Legends/2026-12-27 Start of the round - flow.md"): compiles every file it
touches, then plays the server's part, the client's part and the menu's pages on a fake clock (test_server.lua, test_client.lua, test_menu.lua).
python tools/round/test_round.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(ROOT, "tools", "ui_pack")]
sys.stdout.reconfigure(encoding="utf-8")
import luau

bad = 0
t0 = time.time()


def check(ok, what):
    global bad
    bad += not ok
    print(("ok    " if ok else "FAIL  ") + what)


def read(path):
    return open(path, encoding="utf-8").read()


FILES = """server/Round server/Police server/CashTruck server/Guide server/Jobs server/Rob server/Main.server server/Track server/Offers client/SidePage client/Police client/JailClient client/RoundClient
client/RobClient client/MainMenu client/MenuPages client/PackKit client/Main.client client/OffersClient client/RewardsClient client/ShortCash
shared/Config shared/Strings shared/StringsMore""".split()


def risky(text):  # a line that starts with ( is read as a call of the line before it
    code = [l for l in re.sub(r"--\[\[.*?\]\]", "", text, flags=re.S).splitlines() if re.sub(r"--.*", "", l).strip()]
    return [b.strip() for a, b in zip(code, code[1:]) if b.strip().startswith("(") and not re.search(r"\b(then|do|else|repeat)$|;$|\bfunction\b.*\)$", re.sub(r"--.*", "", a).strip())]


KNOWN = {"server/Jobs": 1, "server/Rob": 1, "client/JailClient": 2}  # (names undeclared.py doesn't know, there before this work)
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
tmp = own_tmp()
wrong = []
for f in FILES:
    path = f"{ROOT}/src/{f}.lua"
    text = read(path)
    out, p = luau.convert(text, f)
    open(f"{tmp}/one.lua", "w", encoding="utf-8").write(out)
    r = subprocess.run([lua, "-e", f"assert(loadfile([[{tmp}/one.lua]]))"], capture_output=True, text=True)
    names = subprocess.run([sys.executable, f"{ROOT}/tools/undeclared.py", path], capture_output=True, text=True, encoding="utf-8", errors="replace").stdout
    n = int(re.findall(r"undeclared names: (\d+)", names)[-1])
    if r.returncode or p.warns or p.unknown or p.main > 200 or len(text) >= 200000 or n > KNOWN.get(f, 0) or risky(text):
        wrong.append(f"{f}: {r.stderr[-200:]} {p.warns} {p.unknown} {p.main} locals, {len(text)} characters, {n} undeclared, {risky(text)}")
check(not wrong, f"{len(FILES)} files compile, under 200,000 characters and 200 locals, every name declared, no line starts with ( {wrong or ''}")

# what the stand-ins stand for is really in Main.server
main = read(f"{ROOT}/src/server/Main.server.lua")
spawn = main[main.index("local function spawnFor("):main.index("local oldCar = getSession(player).car")]
check(0 < spawn.index('GetAttribute("Lockup")') < spawn.index("ctx.holdCar(player, opts)") < spawn.index("profile.Selected = carId"), "spawnFor asks holdCar before it changes anything")
claim = main[main.index("ClaimStarter.OnServerInvoke"):main.index("-- fast travel from the world map")]
check('profile.Claimed = true\n\tplayer:SetAttribute("PickCar", nil)' in claim, "ClaimStarter takes PickCar off")
check(main.index('"Crime")).init') < main.index('"Round")).init'), "Round starts after the prison")
old = "Onboarding Levels Crates Shop Offer ShortCash Round".split()
track = read(f"{ROOT}/src/server/Track.lua")
funnels = re.findall(r"^\t(\w+) = \{ \"", track[track.index("local FUNNELS"):track.index("local LEVELS")], re.M)
check(funnels == old, f"funnels: {len(funnels)} of 10, the old ones in their place")

for d in ("shared", "client", "client/Driving"):
    os.makedirs(f"{tmp}/client", exist_ok=True)
    for f in glob.glob(f"{ROOT}/src/{d}/*.lua"):
        n = os.path.basename(f)[:-4]
        if "." not in n and os.path.getsize(f) <= 260000:
            open(f"{tmp}/client/{n}.lua", "w", encoding="utf-8").write(luau.convert(read(f), n)[0])
os.makedirs(f"{tmp}/server", exist_ok=True)
for n in ("Round", "Guide", "Jobs", "Track", "Jail", "Police"):
    open(f"{tmp}/server/{n}.lua", "w", encoding="utf-8").write(luau.convert(read(f"{ROOT}/src/server/{n}.lua"), n)[0])
for f in glob.glob(f"{ROOT}/src/shared/*.lua"):
    shutil.copy(f"{tmp}/client/{os.path.basename(f)}", f"{tmp}/server/")
# Main.client's own two functions, cut out of it (the rest needs the whole game)
mc = read(f"{ROOT}/src/client/Main.client.lua")
ask = mc[mc.index("local function requestDrive("):mc.index("-- the towers' garages: parked cars get")]
side = mc[mc.index("\tside = function(which: string, quiet: boolean?)"):mc.index("\tsettings = settings,\n\tsaveSettings")]
glue = """return function(E)
	local player, Driving, OnFoot, UI, MainMenu, remotes, SpawnCar, Config, playerCars = E.player, E.Driving, E.OnFoot, E.UI, E.MainMenu, E.remotes, E.SpawnCar, E.Config, E.playerCars
	local showMenu, stopOrbit, tryAttach, data = E.showMenu, E.stopOrbit, E.tryAttach, E.data
	local pendingAttach, arrivedYet, driveAskedAt, driveRequest = false, false, 0, 0
""" + ask + "\nlocal api = {\n" + side + "}\nreturn api, function() return pendingAttach, arrivedYet end, function() pendingAttach = false end\nend\n"
open(f"{tmp}/client/Glue.lua", "w", encoding="utf-8").write(luau.convert(glue, "Glue")[0])

R = f"{ROOT}/tools/ui_pack/roblox.lua"
for name, args in (("test_server.lua", [f"{tmp}/server", R]), ("test_client.lua", [f"{tmp}/client", R]), ("test_menu.lua", [f"{tmp}/client", f"{ROOT}/tools/ui_pack/preview.lua", tmp])):
    env = dict(os.environ, W="667", H="375", INSET="58", PHONE="1", TAG="small", GAMELANG="en")
    r = subprocess.run([lua, f"{HERE}/{name}", *args], capture_output=True, text=True, encoding="utf-8", errors="replace", env=env)
    print(r.stdout.rstrip()[-3500:] + ("\n" + r.stderr[-1500:] if r.stderr else ""))
    check(r.returncode == 0, name)
shutil.rmtree(tmp, ignore_errors=True)
print(("ALL GOOD" if not bad else f"{bad} THINGS ARE WRONG") + f" ({time.time() - t0:.0f} s)")
sys.exit(1 if bad else 0)
