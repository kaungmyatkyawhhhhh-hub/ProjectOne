"""Blind test, today's sounds against the bank's (26 Dec 2026, owner: "have a second AI Blind-test old vs new and keep the winner").
  python tools/sound/blind.py make <out folder>       -> <out>/blind_play.luau (run it with execute_luau in the CLIENT of a Play,
                                                          standing still, no menu) and says how many seconds to record
  python tools/sound/record.py <out>/rec.wav <seconds>   in the background, FIRST; nothing else may play on this PC
  python tools/sound/blind.py cut <out folder>        -> part_1.wav ..: pairs A and B, equally loud, order by chance;
                                                          swap_1.wav ..: the same pairs the other way round; ask.txt; key.json (do not show the judge)
  python tools/sound/blind.py read <out folder> <answers.txt> <answers of the swapped ones.txt>   lines "3 A" -> who wins
A sound only wins if it wins both ways round. Volumes and pitches are the callers' own.
The judge: ChatGPT (5 of 6 known pairs right, hears identical ones), second Gemini (4 of 6), tested 27 Dec 2026. Gemini: pairs found by their time in one long file = 3 of 6 right, ten files at
once = it mixed them up, a VOICE that says "Pair 1. Sound A." = every clear pair right. It hears what a sound is, not a bad recording
and not that two are the same: so both orders, and quality is measured here (treble, clipping), not asked."""
import json, os, random, re, subprocess, sys, wave
import numpy as np
LONG, LONGS = 6, ("Shutter", "Escaped", "PrisonBreakout", "CableZip", "PowerDown", "PowerUp")
MARK, HEAD, GAP, PAIRS = "electronicpingshort.wav", 1.5, 0.45, 5
# name, how often, seconds between, the call, what the judge is told
T = [
 ("GunLight", 5, 0.3, 'P("GunLight", 0.5)', "a small quick made-up toy-like pistol of a paper-kite theme, five quick shots"),
 ("GunHeavy", 2, 0.9, 'P("GunHeavy", 0.75)', "a big slow made-up gun of a rain-and-thunder theme, two shots"),
 ("GunReload", 2, 1.2, 'P("GunReload", 0.4)', "reloading a gun"),
 ("RobStart", 2, 1.4, 'P("RobStart", 0.7)', "a robbery begins"),
 ("RobNote", 6, 0.35, 'P("RobNote", 0.8, 0.95 + i * 0.05)', "snatching paper money notes out of an ATM, six in a row, climbing"),
 ("RobNoteOut", 4, 0.5, 'P("RobNoteOut", 0.25, 1.4)', "a note flies out of the ATM's slot"),
 ("RobRed", 2, 1, 'P("RobRed", 0.35, 0.6)', "touched a dye-stained note: a mistake"),
 ("RobTick", 8, 0.2, 'P("RobTick", 0.3 + i * 0.06, 0.9 + i * 0.05)', "clicks of a vault's dial getting nearer the right number"),
 ("RobSlip", 2, 1, 'P("RobSlip", 0.6, 0.8)', "the dial slips: a mistake"),
 ("RobBolt", 3, 0.8, 'P("RobBolt", 1, 0.9 + i * 0.06)', "a heavy vault bolt slides open"),
 ("RobCash", 3, 0.7, 'P("RobCash", 0.75, 0.9 + i * 0.06)', "a bundle of money goes into a bag"),
 ("RobSeen", 2, 1.4, 'P("RobSeen", 0.3, 0.6)', "somebody saw you: danger"),
 ("RobCrack", 3, 0.8, 'P("RobCrack", 0.9)', "a glass cutter slips, the glass gets a crack"),
 ("RobGlassOut", 2, 1.2, 'P("RobGlassOut", 0.9)', "a cut round piece of glass comes out"),
 ("RobStone", 3, 0.6, 'P("RobStone", 0.55, 1.4 + i * 0.15)', "picking up a gem"),
 ("RobTruckHit", 3, 0.6, 'P("RobTruckHit", 0.7, 1.7)', "a shot hits the metal lock of a money truck"),
 ("RobFull", 2, 1.4, 'P("RobFull", 0.8)', "the bag is full: run"),
 ("RobCaught", 2, 1.6, 'P("RobCaught", 0.9)', "the police caught you: handcuffs"),
 ("CrashLight", 3, 0.9, 'A.crash(25)', "a car bumps something lightly"),
 ("CrashMedium", 2, 1.4, 'A.crash(60)', "a car crash at medium speed"),
 ("CrashHeavy", 2, 2, 'A.crash(115)', "a heavy car crash at high speed"),
 ("Scrape", 4, 0.35, 'A.scrape(0.8)', "a car's side grinds along a wall"),
 ("HornCar", 2, 0.8, 'P("HornCar", 0.75)', "a short car horn"),
 ("HornBus", 2, 1.3, 'P("HornBus", 0.75)', "a city bus horn"),
 ("UICash", 4, 0.6, 'P("UICash", 0.55)', "you get money: a reward sound"),
]
# (27 Dec: HornBus has real bus recordings now)
if os.environ.get("ONLY"): # a second recording of some events: ONLY=RobSeen,RobRed python tools/sound/blind.py make <out> (the same ONLY for cut and read)
    T = [e for e in T if e[0] in os.environ["ONLY"].split(",")]
SIDES = ("old", "new")
if os.environ.get("FIRST"): # moments that never had a sound: recorded for the owner's ear (listen_file.py), there is nothing to compare
    SIDES = ("new",)
    T = [(n, k, g, 'SP.play("%s", 1)' % n, s) for n, k, g, s in (("Wanted", 1, 1, "First star"), ("Escaped", 1, 1, "You got away"), ("ParcelUp", 1, 1, "You take the parcel"),
        ("Delivered", 1, 1, "Delivered"), ("Lost", 1, 1, "Second in a duel"), ("Spotted", 1, 1, "Police radio"), ("Shutter", 4, 1, "The shutter comes down"), ("Keys", 1, 1, "Your new car"),
        ("GunHitLight", 3, 0.5, "A shot hits, small"), ("GunHitHeavy", 2, 1, "A shot hits, big"), ("KnockPole", 2, 1.2, "You hit a pole"), ("KnockTree", 2, 1.2, "You hit a small tree"))]
    if os.environ["FIRST"] == "prison": # (27 Dec) the prison, the punch and the falling poles
        T = [(n, k, g, 'P("%s", %s)' % (n, v), s) for n, k, g, v, s in (("PunchSwing", 3, 0.6, 0.6, "Punch, into the air"), ("PunchHit", 3, 0.6, 0.8, "Punch hits a player"), ("PunchMetal", 2, 0.7, 0.8, "Punch on metal"),
            ("PunchWood", 2, 0.7, 0.8, "Punch on wood"), ("PrisonDoor", 1, 1, 1, "Your cell door"), ("PrisonGate", 1, 1, 1, "A gate slides"), ("PrisonGateEnd", 2, 1, 1, "The gate shuts"),
            ("GratePull", 3, 0.8, 1, "You pull the drain lid"), ("GrateOpen", 1, 1, 1, "The lid is open"), ("DrainDrip", 3, 0.6, 1, "Drops in the drain"), ("DrainGate", 1, 1, 1, "A water gate"),
            ("CableGrab", 1, 1, 1, "You grab the cable"), ("CableZip", 1, 1, 1, "You ride the cable"), ("CableLand", 1, 1, 1, "You land"), ("FusePull", 3, 0.6, 1, "You knock the fuses out"),
            ("PowerDown", 1, 1, 1, "The power goes off"), ("PowerUp", 1, 1, 1, "The power is back"), ("PrisonBreakout", 1, 1, 1, "You are free"), ("SearchLamp", 1, 1, 1, "The lamp finds you"),
            ("KnockPole", 1, 1, 1, "A pole is hit"), ("KnockPoleLand", 1, 1, 1, "The pole lands"), ("KnockSign", 1, 1, 1, "A sign is hit"), ("KnockTreeLand", 1, 1, 1, "A tree lands"))]
    T = [(n, 1 if n == "Shutter" else k, g, c, s) for n, k, g, c, s in T]
QUESTION = ("In this audio a voice says 'Pair %d. Sound A.' and then you hear a game sound, then 'Sound B.' and another one, and so on for %d pairs. "
 "For each pair write one line: what you hear in A (a few words), what you hear in B, then which one fits the moment better and sounds more like a real recording of the real thing: "
 "A, B, or = if they are the same sound. Some sounds may be wrong on purpose. The moments:")
def plan():
    t, out = HEAD, []
    for name, n, gap, call, says in T:
        for which in SIDES:
            long = (n - 1) * gap + (LONG if name in LONGS else 1.9)
            out.append((name, which, round(t, 3), round(long, 3))); t += long + GAP
    return out, t
def make(out):
    os.makedirs(out, exist_ok=True)
    rows, end = plan()
    calls = "\n".join('\t{ "%s", %d, %s, function(i) %s end },' % (n, k, g, c) for n, k, g, c, _ in T)
    open(out + "/blind_play.luau", "w", encoding="utf-8", newline="\n").write('''-- made by tools/sound/blind.py
local SS, RS, CP = game:GetService("SoundService"), game:GetService("ReplicatedStorage"), game:GetService("ContentProvider")
local client = game.Players.LocalPlayer.PlayerScripts:FindFirstChild("Client")
local A = require(client.Audio)
local SP = require(client.SoundPlay)
local Bank = require(RS.Shared.SoundBank)
-- (this script's own copy of Audio knows none of our sound ids until it has loaded them: the old side was silent)
A.startMusic = function() end
A.preload()
local P = A.play
local list = {
%s
}
-- everything else is quiet
local quiet = Instance.new("SoundGroup") quiet.Name = "_BlindQuiet" quiet.Volume = 0 quiet.Parent = SS
local was = {}
local function hush(d) if d:IsA("Sound") and d.Name ~= "_Mark" then was[d] = d.SoundGroup or false d.SoundGroup = quiet end end
for _, root in { workspace, SS } do for _, d in root:GetDescendants() do hush(d) end end
local c1 = workspace.DescendantAdded:Connect(hush)
Bank.force("new")
local need = 0
for _, e in list do if Bank.get(e[1]) then SP.load(e[1]) need += 1 end end
local t = os.clock()
local missing = {}
repeat
	task.wait(0.25)
	missing = {}
	for _, d in SS:GetDescendants() do if d:IsA("Sound") and Bank.Events[d.Name] and not d.IsLoaded then table.insert(missing, d.Name) end end
until #missing == 0 or os.clock() - t > 25
for _, d in SS:GetDescendants() do if d:IsA("Sound") and Bank.Events[d.Name] then d.SoundGroup = nil was[d] = nil end end
-- the old ones too: played once each, unheard (27 Dec: six of them were still loading and came out silent)
local c2 = SS.DescendantAdded:Connect(function(d) if d:IsA("Sound") then task.defer(function() d.SoundGroup = quiet end) end end)
Bank.force("%s")
for _, e in list do pcall(e[4], 1) task.wait(0.1) end
task.wait(5)
c2:Disconnect()
local mark = Instance.new("Sound") mark.Name = "_Mark" mark.SoundId = "rbxasset://sounds/%s" mark.Volume = 0.6 mark.Parent = SS
CP:PreloadAsync({ mark })
local onKey = SP.onKey SP.onKey = nil
local said = {}
task.spawn(function()
	task.wait(1)
	local t0 = os.clock() mark:Play()
	local at = %s
	for _, e in list do
		for _, which in { %s } do
			while os.clock() - t0 < at do task.wait() end
			Bank.force(which)
			local n, gap = e[2], e[3]
			for i = 1, n do
				local ok, err = pcall(e[4], i)
				if not ok then table.insert(said, e[1] .. ": " .. tostring(err)) end
				if i < n then local till = at + i * gap while os.clock() - t0 < till do task.wait() end end
			end
			at += (n - 1) * gap + (if ({ %s })[e[1]] then %s else 1.9) + %s
		end
	end
	while os.clock() - t0 < at do task.wait() end
	c1:Disconnect()
	Bank.force(nil) SP.onKey = onKey
	for d, g in was do if d.Parent then d.SoundGroup = g or nil end end
	quiet:Destroy() mark:Destroy()
	print("[Blind] done " .. table.concat(said, " | "))
end)
return "plays %d events, not loaded: " .. table.concat(missing, " ")
''' % (calls, SIDES[0], MARK, HEAD, ", ".join('"%s"' % w for w in SIDES), ", ".join("%s = true" % n for n in LONGS), LONG, GAP, len(T)))
    print("events", len(T), "| record at least %d seconds, plus the time the files need to load (up to 25)" % (end + 6))
def load(p):
    w = wave.open(p); a = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, w.getnchannels()).mean(1) / 32768; return a, w.getframerate()
def save(p, a, r):
    w = wave.open(p, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(r); w.writeframes((np.clip(a, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
def loud(a, r):
    n = r // 50; k = len(a) // n
    e = (a[:k * n].reshape(k, n) ** 2).mean(1); e = e[e > max(e.max() * 1e-3, 1e-9)] if k else e
    return np.sqrt(e.mean()) if len(e) else 0
def cut(out):
    a, r = load(out + "/rec.wav"); rows, end = plan()
    n = r // 100; e = np.sqrt((a[:len(a) // n * n].reshape(-1, n) ** 2).mean(1))
    # the mark is the first thing that sounds after half a second of silence (27 Dec: the car's engine was still running
    # when the recording began, and was taken for the mark: every clip was cut 11 s too early)
    on = np.flatnonzero(e > max(0.004, e.max() * 0.02)) # 1/100 s pieces with sound in them
    gap = np.flatnonzero(np.diff(on, prepend=0) >= 50) # those after half a second of silence
    first = (on[gap[0]] if len(gap) else on[0]) * n / r
    print("mark at %.2f s" % first)
    clip, table = {}, []
    for name, which, t, long in rows:
        x = a[int((first + t - 0.05) * r):int((first + t + long) * r)]; v = loud(x, r); clip[name, which] = x, v
        f = np.abs(np.fft.rfft(x)) ** 2; hz = np.fft.rfftfreq(len(x), 1 / r); roll = hz[np.searchsorted(np.cumsum(f), f.sum() * .99)] if f.sum() else 0
        table.append("%-12s %s %6.1f dB, %5d Hz holds 99%%, %3d samples at full scale" % (name, which, 20 * np.log10(v + 1e-9), roll, (np.abs(x) > .985).sum()))
    print("\n".join(table))
    os.makedirs(out + "/clips", exist_ok=True) # for listen_file.py
    for (name, which), (x, v) in clip.items(): save("%s/clips/%s_%s.wav" % (out, name, which), x, r)
    json.dump({n: s for n, *_, s in T}, open(out + "/clips/says.json", "w"))
    if len(SIDES) == 1: return
    good = [n for n, *_ in T if min(clip[n, "old"][1], clip[n, "new"][1]) > 0.0004]
    print("left out, one side silent:", [n for n, *_ in T if n not in good])
    vd = out + "/voice"
    if not os.path.exists(vd + "/sound_B.wav"):
        os.makedirs(vd, exist_ok=True); subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", os.path.join(os.path.dirname(os.path.abspath(__file__)), "say.ps1"), os.path.abspath(vd)], check=True)
    def voice(n):
        x, q = load(f"{vd}/{n}.wav"); k = np.nonzero(np.abs(x) > .005)[0]; x = x[k[0]:k[-1]]
        return np.interp(np.arange(int(len(x) * r / q)) * q / r, np.arange(len(x)), x) * .5
    def trim(x): # the silence behind it is cut, so that 25 pairs stay short
        k = np.nonzero(np.abs(x) > np.abs(x).max() * .01)[0]; return x[max(0, k[0] - int(.03 * r)):k[-1] + int(.05 * r)]
    hush = lambda s: np.zeros(int(s * r))
    rnd = random.Random(); key, says = [], {n: s for n, *_, s in T}
    order = good[:]; rnd.shuffle(order)
    ask = {"part": [], "swap": []}
    for p in range(0, len(order), PAIRS):
        tracks = {"part": [hush(.2)], "swap": [hush(.2)]}; no = p // PAIRS + 1
        for i, name in enumerate(order[p:p + PAIRS]):
            newIsA = rnd.random() < 0.5; key.append(dict(pair=p + i + 1, event=name, A="new" if newIsA else "old"))
            for kind in tracks:
                aNew = newIsA if kind == "part" else not newIsA; tracks[kind] += [voice(f"pair_{p + i + 1}"), hush(.35)]
                for letter, which in (("A", "new" if aNew else "old"), ("B", "old" if aNew else "new")):
                    x, v = clip[name, which]; x = trim(x) * (0.09 / v); tracks[kind] += [voice("sound_" + letter), hush(.3), x * min(1, 0.97 / np.abs(x).max()), hush(.7)]
                tracks[kind].append(hush(.4)); ask[kind].append((no, "Pair %d: %s." % (p + i + 1, says[name])))
        for kind in tracks: save("%s/%s_%d.wav" % (out, kind, no), np.concatenate(tracks[kind]), r)
    json.dump(key, open(out + "/key.json", "w"))
    for kind in ask:
        with open("%s/ask_%s.txt" % (out, kind), "w", encoding="utf-8") as f:
            for no in sorted({n for n, _ in ask[kind]}):
                mine = [l for n, l in ask[kind] if n == no]; first = (no - 1) * PAIRS + 1
                f.write("== %s_%d.wav\n%s %s End with one line like: ANSWERS %s\n" % (kind, no, QUESTION % (first, len(mine)), " ".join(mine), " ".join("%d?" % (first + k) for k in range(len(mine)))))
def read(out, a1, a2):
    key = {k["pair"]: k for k in json.load(open(out + "/key.json"))}
    say = lambda p: {int(m[1]): m[2] for m in re.finditer(r"(\d+)\s*[:.)-]?\s*([AB=])", open(p, encoding="utf-8").read())}
    x, y = say(a1), say(a2); win = {"new": [], "old": [], "not sure": []}
    for n, k in sorted(key.items()):
        other = {"new": "old", "old": "new"}; first = {"A": k["A"], "B": other[k["A"]]}.get(x.get(n)); second = {"B": k["A"], "A": other[k["A"]]}.get(y.get(n))
        win[first if first and first == second else "not sure"].append(k["event"])
    for w, l in win.items(): print("%-9s %2d: %s" % (w, len(l), ", ".join(l)))
if __name__ == "__main__":
    dict(make=make, cut=cut, read=read)[sys.argv[1]](*sys.argv[2:])
