"""test_layers.py (28 Dec 2026): the owner's two sound rules, without Studio. 1. Every gun has 7 layers: snap, body, thump; impact, texture,
spray, signature. 2. Every hit, footstep and pickup plays at another pitch each time, 0.92 to 1.08. It also reads src/ for sounds that go
round Audio, and plants faults in copies of the files: each one must be caught. It can't hear anything.
  python tools/sound/test_layers.py            (needs lua 5.4 on the PATH, or LUA=path; `fast` = without the planted faults)"""
import atexit, glob, json, os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path.insert(0, UI)
sys.stdout.reconfigure(encoding="utf-8")
import luau

t0 = time.time()
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
top = tempfile.mkdtemp()
atexit.register(shutil.rmtree, top, True)
src = {}
for f in glob.glob(ROOT + "/src/**/*.lua", recursive=True):
    src[os.path.relpath(f, ROOT + "/src").replace("\\", "/")] = open(f, encoding="utf-8").read()
TESTED = ("client/Audio.lua", "client/TyreSound.lua", "client/SoundPlay.lua", "client/PedSounds.lua")

# Files that make a Sound themselves. Each was read on 28 Dec; "how" must stay true. A new one fails until somebody has looked at it
OWN = {
    "client/CarRadio.lua": "the radio: whole songs, no hits",
    "client/WorkPad.lua": "loops (hose, mop)",
    "client/Audio.lua": "tested in the .lua", "client/SoundPlay.lua": "tested in the .lua", "client/PedSounds.lua": "tested in the .lua",
    "client/CarDoors.lua": "a car's doors, handpicked", "client/CarJobsClient.lua": "alarm loop", "client/Driving/init.lua": "engine roar", "client/HandGames.lua": "a loop",
    "client/HumClient.lua": "three loops", "client/TrolleyClient.lua": "two loops",
    "client/LightsOutClient.lua": "loops of the dark bank", "client/LivingMap.lua": "city beds and calls", "client/Police.lua": "siren", "client/TrafficSounds.lua": "traffic, horns", "client/TyreSound.lua": "skids, their own dice (tyres_test.py)", "client/TruckClient.lua": "alarm loop",
    "client/WorldFx.lua": "a hum", "server/Bank.lua": "alarm loop", "server/Crime.lua": "alarm loop", "server/FlatWindows.server.lua": "a window's switch",
    "server/Gate.lua": "gate motor", "server/GemShowcase.lua": "alarm loop", "server/Houses.lua": "garage motor", "server/Openables.server.lua": "doors and drawers",
    "server/Towers.lua": "music, a loop", "server/Cortion.server.lua": "a kick: CODE below; the rest are loops",
}
# where the rule stands in code this test can't run
CODE = {
    "server/Cortion.server.lua": [r"oofPitch = 0\.92 \+ math\.random\(\) \* 0\.16", r"s\.PlaybackSpeed = id, 1\.2, oofPitch"],
    "client/Sprint.lua": [r'SoundPlay\.pitch\("OwnStep"\)', r'run\.PlaybackSpeed = SoundPlay\.pitch\("OtherStep"\)', r'land\.PlaybackSpeed = SoundPlay\.pitch\("Landing"\)', r"\n\totherSteps\(dt\)", r"footsteps\(h, 1 \+"],
    "client/Punch.lua": [r"Audio\.play\(key, s\[1\] \* \(k or 1\), s\[2\] \* SoundPlay\.pitch\(key\), where\)"],
    "client/GunsClient.lua": [r'1\.7 \* SoundPlay\.pitch\("HitTick"\)', r"if own and not SoundPlay\.play\(own, 1, 1, m\.at\)"],
    "client/PedSounds.lua": [r'speed \* SoundPlay\.pitch\("Step"\)'],
}
# played by name, but no hit, step or pickup: buttons, engines, horns, tunes, warnings, tools in the hand, voices of machines
OTHER = set("""HopKey WorkFall WorkKick WorkGasBang WorkBell WorkClock WorkSlip WorkLamp WorkMeter WorkRadio WorkBang WorkBite WorkDrink WorkEmpty WorkFlare WorkGuest WorkLitter WorkMain WorkMop WorkPaper WorkPut WorkScrape WorkServe WorkTank WorkThrow WorkTool TrolleyLine TrolleySeen TrolleyDrop TrolleyGhost TrolleyPolice StreetCamUp StreetCamTurn StreetCamFlash StreetCamClean BountyUp RobOpen TruckHook TruckStrain TruckTorn TruckDoorsOff TrolleyAlarm TrolleyCar TrolleyFalls TrolleyFront TrolleyGoods TrolleyLeft TrolleyRed TrolleyRoll TrolleyShut TrolleySlide TrolleyStuck TrolleyTake RedPackBurst RedPackEnd RedPackKick RedPackLast RedPackRip HumDome HumHigh BaseDoorUp BaseDoorDown BaseSafe BaseTrophy BaseWatch BlackoutCough BlackoutGrille BlackoutKey BlackoutSwitch BlackoutVault FuelDone FuelFill CameraFlash CarLock CarUnlock CuffsClick CuffsDraw CuffsLock CuffsSlip CustomerWhistle CutUp DrainDrip DrainGate EngineStart Escaped FusePull
GrateOpen GratePull CableZip GunBought GunDraw GunEmpty GunLocker GunRack GunPump HandBeep HandbrakeChime HandbrakeDown HandbrakeUp HornCar LampPop LeverShift Lost LowFuel
PaddleClick PassBy PowerDown PowerUp RobAway RobCaught RobGreen RobLane RobLaneIn RobMiss RobNote RobNoteOut RobRedOut RobSeen RobSlip RobStare RobStart RobTick RobTooFast RobWatch Scrape
SearchLamp Engine Living RoundGoal SidePolice SideDrive Siren Shutter Spotted StunReady StunSafe StunSparks SedonaAlarm SedonaClip SedonaStar SedonaSwitch SedonaTake GarageLamps UIClick Wanted WingDown WingUp WiperSweep swoosh tick wind boom""".split())


def files(text):
    """everything wrong in the source itself"""
    bad = []
    for f, t in text.items():
        if 'Instance.new("Sound")' in t and f not in OWN:
            bad.append(f"{f} makes a Sound of its own: a hit, step or pickup belongs in Audio.play")
    for f, list_ in CODE.items():
        bad += [f"{f}: the pitch rule is gone: {rx}" for rx in list_ if not re.search(rx, text[f])]
    lua_test = open(os.path.join(HERE, "test_layers.lua"), encoding="utf-8").read()
    known = set(re.findall(r'"(\w+)"', lua_test)) | OTHER
    bank = text["shared/SoundBank.lua"]
    guns = set(re.findall(r'"(Gun\w+|Stun\w+|Cuffs\w+)"', text["shared/GunData.lua"]))
    for f, t in text.items():
        if not f.startswith("client/"):
            continue
        code = re.sub(r"--\[\[.*?\]\]|--[^\n]*", "", t, flags=re.S)
        for call in re.findall(r"(?:Audio\.play|SoundPlay\.play|\bhear|\bhit|SidePage\.sound)\(((?:if [^,]*?then )?\"\w+\"[^,)]*)", code):
            for key in re.findall(r'"(\w+)"', call):
                if key not in known and key not in guns and not key.startswith("UI") and key != "cuffs":
                    bad.append(f"{f} plays {key}: is it a hit, step or pickup? Put it in test_layers.lua, or in OTHER here")
    for name in re.findall(r"^\t(\w+) = \{ on = \w+, [^\n]*tune = ", bank, re.M):
        if name in re.findall(r'"(\w+)"', re.search(r"local EVENTS = \{(.*?)\}", lua_test)[1]):
            bad.append(f"{name}: a hit, step or pickup that keeps its pitch (tune)")
    # (1 Jan 2027: setTyres was missing: an error every frame while a car's own recordings were still coming)
    a = text["client/Audio.lua"]
    passed = set(re.findall(r'"(\w+)"', " ".join(re.findall(r"^local (?:SETTERS|OTHERS) = \{(.*?)\}", a, re.M))))
    eng = a[a.index("local function buildEngine"):a.index("local SETTERS")] if "local function buildEngine" in a else a[:a.index("local SETTERS")]
    for name in re.findall(r"^\tfunction self\.(\w+)\(", eng, re.M):
        if name not in passed and name != "destroy":
            bad.append(f"the stand-in engine has no {name}")
    return sorted(set(bad))


conv = {}
for f, t in src.items():
    n = os.path.basename(f)[:-4]
    if (f.startswith("shared/") and f.count("/") == 1 and len(t) < 260000) or f in TESTED:
        try:
            conv[n] = luau.convert(t, n)[0]
        except Exception as e:  # (somebody is in the middle of editing it; the test says so if it needs it)
            print("skipped", n, e)
ids = os.path.join(top, "ids.txt")
measured, names = (json.load(open(os.path.join(HERE, n + ".json"), encoding="utf-8")) for n in ("measured", "names"))
open(ids, "w").write("\n".join(i for i in measured if i in names))


def run(tag, text):
    """the source check, then the .lua with the changed files; the lines that failed"""
    bad = files(text)
    d = os.path.join(top, tag)
    os.makedirs(d)
    for n, t in conv.items():
        open(os.path.join(d, n + ".lua"), "w", encoding="utf-8").write(t)
    for f in text:
        if text[f] is not src.get(f) and os.path.basename(f)[:-4] in conv:
            open(os.path.join(d, os.path.basename(f)), "w", encoding="utf-8").write(luau.convert(text[f], f)[0])
    r = subprocess.run([lua, os.path.join(HERE, "test_layers.lua"), d, os.path.join(UI, "roblox.lua"), ids], capture_output=True, text=True, encoding="utf-8", errors="replace")
    said = r.stdout.splitlines()
    bad += [l[6:] for l in said if l.startswith("FAIL")]
    if r.returncode and not any(l.startswith("FAIL") for l in said):
        bad.append("CRASH " + r.stderr[-400:])
    return bad, [l for l in said if l.startswith("      ")]


def swap(f, old, new, regex=False):
    t = src[f]
    out = re.sub(old, new, t, count=1, flags=re.S) if regex else t.replace(old, new, 1)
    assert out != t, f"the planted fault does not fit any more: {f}: {old}"
    return {**src, f: out}


B, A = "shared/SoundBank.lua", "client/Audio.lua"
FAULTS = {
    "the Cicada has no thump": (swap(B, r'(GunFast = \{[^\n]*"body"), "thump" \}(.*?)\t\t\{ -- sub thump.*?\n\t\t\},\n', r"\1 }\2", True), "cicada: GunFast has no thump"),
    "the Kite's hit has no spray": (swap(B, r'(GunHitLight = \{[^\n]*"texture"), "spray" \}(.*?)\t\t\{ -- spray.*?\n\t\t\},\n', r"\1 }\2", True), "kite: GunHitLight has no spray"),
    "the stun gun's hit is off": (swap(B, "StunHit = { on = true", "StunHit = { on = false"), "stungun: StunHit is not in the bank"),
    "the Padauk's hit keeps its pitch": (swap(B, "GunHitFar = { on = true,", "GunHitFar = { on = true, tune = true,"), "GunHitFar: keeps its pitch"),
    "an id nobody measured": (swap(B, "id = 9116973", "id = 1116973") if "id = 9116973" in src[B] else swap(B, r"(GunLight = .*?id = )\d+", r"\g<1>123", True), "was never measured"),
    "a Cicada body of 0.2 s": (swap(B, r"(GunFast = .*?id = 9116341181[^\n]*?to = )[\d.]+", r"\g<1>1.2", True), "the next shot comes after"),
    "a shield hit without the rule": (swap(A, '"ShieldHit", ', ""), "stand-in ShieldHit"),
    "one pitch for everything": (swap("client/SoundPlay.lua", "return 1 + (p - 1) * (share or 1)", "return 1"), "bank GunHitLight"),
    "the pitch goes too far": (swap("client/SoundPlay.lua", "0.92, 1.08, 0.02", "0.8, 1.2, 0.02"), "bank Bump"),
    "a voice that never changes": (swap("client/PedSounds.lua", ' * SoundPlay.pitch("Oof")', ""), "a person's voice"),
    "a step's take twice running": (swap(A, "i = i % #list + 1", "i = i"), "Step: the same take twice running"),
    "other players' steps": (swap("client/Sprint.lua", 'run.PlaybackSpeed = SoundPlay.pitch("OtherStep")', "run.PlaybackSpeed = 1"), "client/Sprint.lua: the pitch rule is gone"),
    "the kick in the flat": (swap("server/Cortion.server.lua", "0.92 + math.random() * 0.16", "1"), "server/Cortion.server.lua: the pitch rule is gone"),
    "a new file with its own Sound": ({**src, "client/NewHit.lua": 'local s = Instance.new("Sound")\ns:Play()'}, "client/NewHit.lua makes a Sound"),
    "a new hit nobody sorted": ({**src, "client/NewHit.lua": 'Audio.play("BrandNewSmash", 1)'}, "plays BrandNewSmash"),
}

if __name__ == "__main__":
    bad, notes = run("real", src)
    print("\n".join("FAIL  " + b for b in bad) or "ok    7 layers for 5 guns; every hit, footstep and pickup keeps the pitch rule")
    print("\n".join(notes))
    missed = []
    if "fast" not in sys.argv:
        with ThreadPoolExecutor(4) as ex:
            got = ex.map(lambda k: run(f"f{k[0]}", k[1][1][0]), enumerate(FAULTS.items()))
            for (name, (_, want)), (found, _) in zip(FAULTS.items(), got):
                new = [l for l in found if l not in bad]
                if not any(want in l for l in new):
                    missed.append(name)
                    print("FAIL  planted, not caught:", name, new[:3])
        print(f"ok    {len(FAULTS) - len(missed)} of {len(FAULTS)} planted faults caught")
    print(("ALL PASS" if not bad and not missed else "FAILED") + f" ({time.time() - t0:.0f} s)")
    sys.exit(1 if bad or missed else 0)
