"""sound_list.py (26 Dec 2026): which moments of the game make no sound. Owner: "sound is a crucial part of games too".
  python tools/sound/sound_list.py          one line per event: file:line, event, its sounds, SHARED = only sounds that other events use too
  python tools/sound/sound_list.py --all    also the silent ones: known gaps, and quiet on purpose
Events = every branch of a server message in src/client, and the player's own actions in ACTIONS below. Sounds in helper functions are
followed, also into other files. quiet_events.txt holds the silent events that are allowed, each with its reason.
Exit code 1 = a NEW silent event, or a sound name that exists nowhere. Reads code only: it can't hear whether a sound is good or loud
enough (tools/sound/listen.py), and it can't see events that start from a changed attribute or from an answer to InvokeServer."""
import gc, glob, os, re, sys

gc.disable()  # (a third faster: three million words, and nothing to clean up before the end)

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(os.path.dirname(os.path.dirname(HERE)))
sys.stdout.reconfigure(encoding="utf-8")

# the player's own actions: name, file, and the function (or a piece of code that stands in it) that has to make the sound; None = the
# whole file
ACTIONS = [
    ("engine, wind and tyres", "client/Audio", "Audio.engine"),
    ("gear change", "client/Audio", "self.shift"),
    ("starter motor", "client/Audio", "self.crank"),
    ("exhaust pop", "client/Audio", "self.pop"),
    ("road under the car", "client/Driving", 'roar.Name = "RoadRoar"'),
    ("crash", "client/Driving", "reportCrash"),
    ("scrape along a wall", "client/Driving/Step", "s.scrapeT[sd] = 0"),
    ("hard landing", "client/Driving/Step", "s.airT > 0.25"),
    ("nitro", "client/Driving/Render", "if not s.boostWas then"),
    ("close pass", "client/Driving", 'remote("CutUp"):FireServer('),
    ("blinker", "client/Driving/Render", "if lit ~= before then"),
    ("car door", "client/CarDoors", "play"),
    ("knock over a lamp, tree or pole", "client/Knockables", "knock"),
    ("traffic goes past", "client/TrafficSounds", "sound"),
    ("other cars honk", "client/TrafficSounds", "blow"),
    ("steps of people", "client/PedSounds", "plant"),
    ("a person is hit", "client/PedSounds", "PedSounds.hit"),
    ("city background", "client/Audio", 'amb.Name = "Ambience"'),
    ("market you drive past", "client/PlaceSounds", None),  # (no such script yet: the plan makes it)
    ("rain", "client/Audio", "Audio.rainLoop"),
    ("race countdown", "client/Activities", "countdown"),
    ("race checkpoint", "client/Activities", "Magnitude < A.CheckpointRadius then"),
    ("race finished", "client/Activities", "finishRace"),
    ("delivery starts", "client/Activities", "startJob"),
    ("delivery done", "client/Activities", "finishJob"),
    ("duel finished", "client/Activities", "finishDuel"),
    ("chip found", "client/Activities", "LEGENDS CHIP"),
    ("job stop done", "client/JobsClient", 'invoke("arrive")'),
    ("shutter clock runs out", "client/BankClient", "Out before the shutter is down"),
    ("robbery: notes", "client/HandGames", "me.combo += 1"),
    ("robbery: vault wheel", "client/HandGames", "turn"),
    ("robbery: wheel let go", "client/HandGames", "letGo"),
    ("robbery: glass cut slips", "client/HandGames", "slip"),
    ("shot", "client/GunsClient", "looks"),
    ("gun out or away", "client/GunsClient", "changed"),
    ("seen in jail", "client/JailClient", "watched"),
    ("arrested, into the cell", "client/JailClient", "enter"),
    ("button", "client/UI", "b.Activated:Connect(Audio.click)"),
    ("money comes in", "client/UI", "showPopup"),
    ("level up", "client/UI", "showLevel"),
    ("crate opens", "client/CrateOpening", None),
    ("wheel prize", "client/RewardsClient", 'UI.popup(if super then "SUPER SPIN" else "SPIN"'),
    ("daily gift", "client/Main", "UI.onDailyClaim"),
    ("photo mode", "client/PhotoMode", "PhotoMode.open"),
]
# Audio.<name>() -> the sound it plays (play, ui and pickCustom: from what stands between the brackets)
AUDIO = {"cutUp": "CutUp", "crash": "Crash", "scrape": "Crash", "click": "UIClick", "boom": "Impact", "passBy": "PassBy", "whoosh": "wind",
         "tick": "tick", "backfire": "boom", "engineStart": "EngineStart", "engine": "Engine", "rainLoop": "wind"}
COMMON = {"UIClick", "UITab", "UIOpen", "UIClose", "UIConfirm", "UICash"}  # the same meaning everywhere (a press, a window, money): never SHARED
OWNER = {"CutUp": "Earned", "EngineStart": "starter motor", "Crash": "crash", "UILevelUp": "level up", "PassBy": "close pass", "tick": "blinker", "wind": "engine, wind and tyres", "Engine": "engine, wind and tyres",
         "CameraFlash": "PoliceEvent.camera", "GunLight": ("shot", "GunFx"), "GunHeavy": ("shot", "GunFx")}  # whose sound it is; everybody else borrows it
NOW = {"task.spawn": 0, "task.defer": 0, "task.delay": 1, "pcall": 0, "xpcall": 0, "coroutine.wrap": 0}  # these run what they are given: which argument
MONEY = "if amount > 0 and color == Theme.Money then"  # client/UI showPopup: a popup has the coin sound only with a sum, in the money colour

TOKEN = re.compile(r"""(?:\s+|--\[(?P<a>=*)\[.*?\](?P=a)\]|--[^\n]*)*(?:(?P<s>\[(?P<b>=*)\[.*?\](?P=b)\]|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`)|(?P<n>[A-Za-z_]\w*)|(?P<o>\d[\w.]*|\.\.\.|[=~<>+\-*/%^]=|\.\.=?|::|->|\S))""", re.S)
BEFORE_VALUE = set("= ( , { [ + - * / % ^ .. == ~= < > <= >= # += -= *= /= ..= return and or not in until while if elseif".split())


def read(path, memo={}):
    if path not in memo:
        memo[path] = open(path, encoding="utf-8").read()
    return memo[path]


class Block:
    def __init__(self, kind, start, up):
        self.kind, self.start, self.up, self.end, self.kids, self.name, self.params, self.runs = kind, start, up, None, [], None, [], False
        self.parts = []  # an if: [where its condition starts, where its body starts, where its body ends]


class File:
    """one script as words, with its functions, ifs and loops"""
    all = {}

    def __init__(self, path):
        self.path, self.key, self.text = path, path.replace(os.sep, "/")[4:].replace("/init.lua", "").replace(".client.lua", "").replace(".server.lua", "").replace(".lua", ""), read(path)
        self.w, self.line, self.isname, n, at = [], [], [], 1, 0
        for m in TOKEN.finditer(self.text):
            i = m.start(m.lastgroup)
            n += self.text.count("\n", at, i)
            at = i
            self.w.append(m[m.lastgroup])
            self.line.append(n)
            self.isname.append(m.lastgroup == "n")
        self.functions, self.done = {}, {}
        self.blocks()
        self.short = dict(re.findall(r"^local (\w+) = ((?:Audio|SoundPlay)\.\w+)$", self.text, re.M))  # local hit = Audio.play
        self.modules = {m[1]: m[2] for m in re.finditer(r"(\w+)(?: ?:[^=\n]*)? = [^\n]*(?:require|mod)\([^\n]*?\"(\w+)\"\)*", self.text)}

    @staticmethod
    def get(key):
        if key not in File.all:
            hit = [p for p in ("src/%s.lua", "src/%s/init.lua", "src/%s.client.lua", "src/%s.server.lua") if os.path.exists(p % key)]
            File.all[key] = File(hit[0] % key) if hit else None
        return File.all[key]

    def chain(self, i):
        """the dotted name that ends at word i, and where it starts"""
        out, i0 = [self.w[i]], i
        while i0 > 1 and self.w[i0 - 1] in (".", ":") and self.isname[i0 - 2]:
            out[:0] = [self.w[i0 - 2], "."]
            i0 -= 2
        return "".join(out), i0

    def blocks(self):
        w, top = self.w, Block("file", 0, None)
        self.top, cur, open_, values, args = top, top, [], set(), []
        for i, t in enumerate(w):
            if t in "([{":
                open_.append(i)
            elif t in ")]}" and open_:
                open_.pop()
            if not self.isname[i] or (i and w[i - 1] in (".", ":") and t != "function"):
                continue
            if t == "function":
                b = Block("function", i, cur)
                j = i + 1
                if self.isname[j]:
                    while w[j + 1] in (".", ":"):
                        j += 2
                    b.name = self.chain(j)[0]
                elif w[i - 1] == "=":  # name = function / local name: type = function
                    j0 = i - 1
                    while j0 > 0 and self.line[j0 - 1] == self.line[i]:
                        j0 -= 1
                    j0 += w[j0] == "local"
                    j1 = j0
                    while w[j1 + 1] == "." and self.isname[j1 + 2]:
                        j1 += 2
                    b.name = "".join(w[j0:j1 + 1]) if not open_ or w[open_[-1]] != "{" else None
                elif open_ and w[open_[-1]] == "(" and self.isname[open_[-1] - 1]:
                    called = self.chain(open_[-1] - 1)[0]
                    b.runs = called in NOW or called.endswith(".Completed.Connect") or called.endswith(".Ended.Connect")
                if b.name:
                    self.functions.setdefault(b.name, b)
                while w[j] != "(":
                    j += 1
                d = 0
                for k in range(j, len(w)):
                    d += (w[k] in "([{") - (w[k] in ")]}")
                    if d == 1 and self.isname[k] and w[k - 1] in "(,":
                        b.params.append(w[k])
                    if d == 0:
                        break
                cur.kids.append(b)
                cur = b
            elif t == "if":
                p = w[i - 1] if i else ""
                value = i - 1 in values if p in ("then", "else") else p in BEFORE_VALUE
                b = Block("value" if value else "if", i, cur)
                b.parts.append([i + 1, None, None])
                cur.kids.append(b)
                cur = b
            elif t == "then":
                if cur.kind == "value":
                    values.add(i)
                else:
                    cur.parts[-1][1] = i + 1
            elif t in ("else", "elseif"):
                if cur.kind == "value":
                    if t == "else":
                        values.add(i)
                        cur.end = i
                        cur = cur.up
                else:
                    cur.parts[-1][2] = i
                    cur.parts.append([i + 1, i + 1 if t == "else" else None, None])
            elif t in ("for", "while"):
                b = Block("loop", i, cur)
                cur.kids.append(b)
                cur = b
            elif t == "do":
                if cur.kind == "loop" and not cur.parts:
                    cur.parts.append([i, i, None])
                else:
                    b = Block("do", i, cur)
                    cur.kids.append(b)
                    cur = b
            elif t == "repeat":
                b = Block("repeat", i, cur)
                cur.kids.append(b)
                cur = b
            elif t in ("end", "until"):
                if cur.kind == "if":
                    cur.parts[-1][2] = i
                cur.end = i
                if cur.up is None:
                    raise SystemExit("sound_list.py lost its place in %s, line %d" % (self.path, self.line[i]))
                cur = cur.up
        top.end = len(w)
        if cur is not top:
            raise SystemExit("sound_list.py lost its place in %s: a block without an end (line %d)" % (self.path, self.line[cur.start]))

    def inside(self, b):
        """the words of a function's body"""
        i, d = b.start, 0
        while self.w[i] != "(":
            i += 1
        while True:
            d += (self.w[i] in "([{") - (self.w[i] in ")]}")
            i += 1
            if d == 0:
                return i, b.end

    def later(self, a, z, at=None):
        """parts of a..z that only run later: functions given to a button and the like"""
        out = []
        for k in (at or self.top).kids:
            if k.end is not None and k.end >= a and k.start < z:
                if k.kind == "function" and k.start >= a and not k.runs:
                    out.append((k.start, k.end))
                else:
                    out += self.later(a, z, k)
        return out

    def args(self, i):
        """the arguments of the call whose bracket is word i, as lists of word numbers"""
        out, d = [[]], 0
        for k in range(i, len(self.w)):
            t = self.w[k]
            d += (t in "([{") - (t in ")]}")
            if d == 0:
                break
            if d == 1 and t == ",":
                out.append([])
            elif k > i:
                out[-1].append(k)
        return out

    def names_in(self, ks):
        """the sound names in an argument: "A", or if x == "b" then "A" else "B", or BUILTIN.a, or a local that was given one of these"""
        if len(ks) == 1 and self.isname[ks[0]]:  # local thud = if heavy then "ThudHeavy" else "ThudSoft"
            i = next((i for i in range(ks[0] - 1, max(0, ks[0] - 1500), -1) if self.w[i:i + 3] == ["local", self.w[ks[0]], "="]), None)
            if i is None:
                return []
            ks = [k for k in range(i + 3, min(i + 60, len(self.w))) if self.line[k] == self.line[i]]
            if "(" in (self.w[k] for k in ks):  # what a function gives back is no name
                return []
        return [self.w[k][1:-1] for k in ks if self.w[k][0] in "\"'" and self.w[k - 1] not in ("==", "~=", "..") and self.w[k + 1] != ".."] + [self.w[k + 2] for k in ks if self.w[k] == "BUILTIN" and self.w[k + 1] == "."]

    def only_if(self, i, a):
        """word i runs only in some cases: an if that starts after a stands round it"""
        b = self.top
        while b:
            b = next((k for k in b.kids if k.end is not None and k.start < i < k.end), None)
            if b and b.kind == "if" and b.start >= a:
                return True
        return False

    def calls(self, a, z, skip=(), buttons=False):
        """(name, its arguments, word) of every call that runs in a..z"""
        cuts = list(skip) if buttons else self.later(a, z) + list(skip)
        i = a
        while i < z:
            for c in cuts:
                if c[0] <= i < c[1]:
                    i = c[1]
                    break
            if i >= z:
                break
            if self.w[i] == "(" and self.isname[i - 1] and self.w[i - 1] not in BEFORE_VALUE and self.w[i - 1] not in ("then", "else", "do", "function"):
                name, i0 = self.chain(i - 1)
                name = self.short.get(name, name)
                if self.w[i0 - 1] != "function":
                    args = self.args(i)
                    yield name, args, i
                    if name in NOW and len(args) > NOW[name]:  # task.delay(3, UI.toast, "x")
                        g = args[NOW[name]]
                        if g and self.isname[g[0]] and self.w[g[0]] != "function" and all(self.isname[k] or self.w[k] == "." for k in g):
                            yield "".join(self.w[k] for k in g), args[NOW[name] + 1:], i
            i += 1

    def find(self, name):
        """(file, function) that a call's name means"""
        if name in self.functions:
            return self, self.functions[name]
        if "." in name:
            first, rest = name.split(".", 1)
            f = None
            for side in ("client/", "shared/"):
                f = f or (File.get(side + self.modules.get(first, first)) if first[0].isupper() else None)
            if f and f is not self:
                for n, b in f.functions.items():
                    if n.split(".", 1)[-1] == rest:
                        return f, b
            if f and rest.startswith("on") and name in hooks():
                g, line = hooks()[name]
                g = File.get(g)
                for n, b in g.functions.items():
                    if n == name or n == line:
                        return g, b
        return None, None

    def sounds(self, a, z, skip=(), seen=(), buttons=False):
        """the sounds that a..z plays; "Crash?" = only in some cases"""
        out = set()
        for name, args, i in self.calls(a, z, skip, buttons):
            last, got = name.rsplit(".", 1)[-1], set()
            first = args[0] if args else []
            if name in ("Audio.play", "Audio.pickCustom", "pickCustom", "SoundPlay.play"):
                got = self.names_in(first)
                got = {n for n in got if n in known() or n.startswith("rbxasset")} if got else {"(a sound)"}
            elif name in ("Audio.ui", "Audio.uiNow"):
                got = {"UI" + n for n in self.names_in(first)} or {"UI..."}
            elif name.startswith("Audio.") and last in AUDIO and self.key != "client/Audio":
                got = {AUDIO[last]}
            elif name == "UI.popup":
                colour, sum_ = "".join(self.w[k] for k in args[2]) if len(args) > 2 else "", [self.w[k] for k in args[1]] if len(args) > 1 else ["0"]
                real = re.search(r"^local %s = ([\w.]+)" % re.escape(colour), self.text, re.M)  # local WIN = Theme.Money
                if (real[1] if real else colour).endswith(("Theme.Money", "Pack.MONEY", "K.GREEN")) and sum_ != ["0"] and MONEY in File.get("client/UI").text:
                    got = {"UICash"}
            elif name == "UI.levelUp":
                got = {"UILevelUp"}
            elif name == "Instance.new" and self.names_in(first) == ["Sound"]:
                f = self.top
                while f.kids and (k := next((k for k in f.kids if k.end is not None and k.start < i < k.end), None)):
                    f = k
                while f.up and f.kind != "function":
                    f = f.up
                if f is not self.top and not re.search(r": Play \(|Playing =|return ", " ".join(self.w[i:f.end])):
                    continue  # only made here, something else starts it (the cash truck's alarm)
                m = re.search(r"SoundId.*? = (?:Config \. Sounds \. (\w+)|\"([^\"]+)\")", " ".join(self.w[i:i + 60]))
                got = {(m[1] or os.path.basename(m[2])) if m else "(a sound)"}
            else:
                f, b = self.find(name)
                if b in seen:
                    CIRCLES.append(name)
                elif b:
                    got = f.done.get(b)
                    if got is None:
                        n = len(CIRCLES)
                        got = f.sounds(*f.inside(b), seen=seen + (b,))
                        if len(CIRCLES) == n:
                            f.done[b] = got
                    if {"(a sound)", "(a sound)?"} & got:  # hit("HandTick", 0.3): the name comes from here
                        mine = {n for n in self.names_in(first) if n in known()}
                        got = {x for x in got if not x.startswith("(a sound)")} | mine if mine else got
            out |= {x.rstrip("?") + "?" for x in got} if got and self.only_if(i, a) else got
        out -= {x + "?" for x in out}
        return {x for x in out if not x.startswith("(a sound)")} or out


CIRCLES = []


def hooks(memo={}):
    """UI.onJobsButton = ...: what other scripts hang on a button"""
    if not memo:
        for p in glob.glob("src/client/**/*.lua", recursive=True):
            for m in re.finditer(r"^\s*(\w+\.on\w+) = (function|(?!nil)[\w.]+)", read(p), re.M):
                memo[m[1]] = (p.replace(os.sep, "/")[4:].replace("/init.lua", "").replace(".client.lua", "").replace(".lua", ""), m[2])
        memo.setdefault("", None)
    return memo


def bank():
    """the real recordings of shared/SoundBank: {event: its ids}, without the events that are switched off (on = false)"""
    if not os.path.exists("src/shared/SoundBank.lua"):
        return {}
    f = File.get("shared/SoundBank")
    i = next(k for k in range(len(f.w)) if f.w[k:k + 4] == ["SoundBank", ".", "Events", "="]) + 4
    out = {}
    for a in f.args(i):
        words = [f.w[k] for k in a]
        if len(a) > 3 and "on = false" not in " ".join(words):
            out[words[1][1:-1] if words[0] == "[" else words[0]] = " ".join(words[k + 2] for k in range(len(words) - 2) if words[k:k + 2] == ["id", "="])
    return out


def known(memo=set()):
    """every sound name there is"""
    if not memo:
        f = File.get("shared/ConfigSounds")
        i = next(k for k in range(len(f.w)) if f.w[k:k + 4] == ["Config", ".", "Sounds", "="]) + 4
        memo |= {f.w[a[0]] for a in f.args(i) if len(a) > 1 and f.w[a[1]] == "="}
        a = File.get("client/Audio")
        i = next(k for k in range(len(a.w)) if a.w[k:k + 3] == ["local", "BUILTIN", "="]) + 3
        memo |= {a.w[x[0]] for x in a.args(i) if x}
        memo |= set(bank())
    return memo


def missing():
    """names of sounds in the code that exist nowhere: {name: file:line}"""
    text = "".join(read(p) for p in glob.glob("src/shared/Config*.lua") + glob.glob("src/shared/Exhaust*.lua"))
    made = set(re.findall(r"Config\.Sounds\.(\w+) =", text)) | known()
    starts = set(re.findall(r"Sounds\[\"(\w+_)\"? ?\.?\.?", text)) | {re.match(r"[A-Za-z]+_", k)[0] for k in made if "_" in k}
    out = {}
    for p in sorted(glob.glob("src/**/*.lua", recursive=True)):
        raw = read(p)
        if not re.search(r"Audio\.|pickCustom|Config\.Sounds|\bhit\(\"", raw):
            continue
        f = File.get(p.replace(os.sep, "/")[4:].replace("/init.lua", "").replace(".client.lua", "").replace(".server.lua", "").replace(".lua", ""))
        for k, t in enumerate(f.w):
            names = []
            if t == "(" and f.isname[k - 1]:
                name = f.chain(k - 1)[0]
                name = f.short.get(name, name)
                first = f.args(k)[0]
                if name in ("Audio.play", "Audio.pickCustom", "pickCustom"):  # (SoundPlay.play: a name that is not in the bank gives today's sound)
                    names = f.names_in(first)
                    names += [f.w[x][1:-1] for x in first if f.w[x][0] == '"' and f.w[x + 1] == ".." and f.w[x - 1] != ".." and f.w[x][1:-1] not in starts]
                elif name in ("Audio.ui", "Audio.uiNow"):
                    names = ["UI" + n for n in f.names_in(first)]
                elif name in f.functions and "Config.Sounds[" in f.text and f.w[k - 2] != "function":
                    b = f.functions[name]
                    if "Config . Sounds [" in " ".join(f.w[b.start:b.end]):
                        names = f.names_in(first)
            elif t == "Sounds" and f.w[k - 2:k] == ["Config", "."] and f.w[k + 1] == "." and f.w[k + 3] != "=":
                names = [f.w[k + 2]]
            elif t == "custom" and f.key == "client/Audio" and f.w[k + 1] == "." and f.isname[k + 2]:
                names = [f.w[k + 2]]
            for n in names:
                if n not in made and not n.startswith("rbxasset"):
                    out.setdefault(n, "%s:%d" % (f.path.replace(os.sep, "/")[4:], f.line[k]))
    return out


def remote_of(f, i):
    """the server message whose OnClientEvent is word i"""
    j = i - 2
    if f.w[j] == ")":
        d = 0
        while True:
            d += (f.w[j] == ")") - (f.w[j] == "(")
            if d == 0:
                break
            j -= 1
        names = [t[1:-1] for t in f.w[j:i] if t[0] == '"'] or [f.w[j + 1]]
        if f.w[j + 1][0] == '"':
            return names[0]
        var = f.w[j + 1]
    else:
        var = f.w[j]
    for _ in range(3):  # local r = Remotes:WaitForChild("Knock"), then remote = if r then r else nil
        for k in range(i, 0, -1):
            if f.w[k] == var and (f.w[k + 1] in ("=", ":") and f.w[k - 1] != "." and (f.w[k - 1] == "local" or f.w[k + 1] == "=")):
                row = [x for x in range(k, min(k + 60, i)) if f.line[x] <= f.line[k] + 1]
                for x in row:
                    if f.w[x] in ("WaitForChild", "FindFirstChild", "remote") and f.w[x + 2][0] == '"' and f.w[x + 2][1:-1] != "Remotes":
                        return f.w[x + 2][1:-1]
                other = [f.w[x + 1] for x in row if f.w[x] == "if" and f.isname[x + 1]]
                if other:
                    var = other[0]
                    break
        else:
            break
    return var


def events():
    """(file, line, name, sounds) of every event"""
    for p in sorted(glob.glob("src/client/**/*.lua", recursive=True)):
        if "OnClientEvent" not in read(p):
            continue
        f = File.get(p.replace(os.sep, "/")[4:].replace("/init.lua", "").replace(".client.lua", "").replace(".lua", ""))
        for i, t in enumerate(f.w):
            if t != "OnClientEvent" or f.w[i + 1] != ":":
                continue
            g = f.args(i + 3)[0]
            if f.w[g[0]] == "function":
                b = next(x for x in walk(f.top) if x.kind == "function" and x.start == g[0])
            else:
                b = f.functions.get("".join(f.w[k] for k in g))
            if b:
                yield from branches(f, b, remote_of(f, i))
    for name, key, place in ACTIONS:
        f = File.get(key)
        if not f:
            yield key, 0, name, None
        elif place is None:
            yield f, 1, name, f.sounds(0, len(f.w), buttons=True)
        elif place in f.functions:
            b = f.functions[place]
            yield f, f.line[b.start], name, f.sounds(*f.inside(b))
        else:
            n = f.text.count("\n", 0, f.text.find(place)) + 1
            if place not in f.text:
                yield f, 0, name, None
                continue
            if "Audio." in place:
                yield f, n, name, {AUDIO[re.search(r"Audio\.(\w+)", place)[1]]}
                continue
            b = min((x for x in walk(f.top) if x.kind in ("function", "if", "do", "file") and f.line[x.start] <= n <= f.line[min(x.end, len(f.w) - 1)]), key=lambda x: x.end - x.start)
            a, z = f.inside(b) if b.kind == "function" else next((q[1], q[2]) for q in b.parts if f.line[q[0]] <= n <= f.line[q[2]]) if b.kind == "if" else (b.start, b.end)
            yield f, n, name, f.sounds(a, z)


def walk(b):
    for k in b.kids:
        yield k
        yield from walk(k)


def ifs(f, b, a, z):
    """the ifs in a..z that stand on their own (not in another if)"""
    for k in b.kids:
        if k.end is None or k.end < a or k.start >= z:
            continue
        if k.kind == "if" and k.start >= a:
            yield k
        elif k.kind != "function" or k.runs or k.start < a:
            yield from ifs(f, k, a, z)


def branches(f, b, remote):
    a, z = f.inside(b)
    mine = {b.params[0]: ""} if b.params else {}
    for k in range(a, z):  # local kind = info.kind
        if f.w[k] == "local" and f.w[k + 2] == "=" and f.w[k + 3] in mine and f.w[k + 4] == "." and f.line[k + 6] > f.line[k]:
            mine[f.w[k + 1]] = f.w[k + 5]

    def says(q):
        """what a condition asks for: ("robbery",) for info.kind == "robbery"; the fields it looks at otherwise"""
        texts, fields = [], []
        for k in range(q[0], q[1] - 1 if q[1] else q[0]):
            if f.w[k] in mine and f.w[k - 1] != ".":
                j = k
                while f.w[j + 1] == ".":
                    j += 2
                if f.w[j + 1] == "==" and f.w[j + 2][0] == '"':
                    texts.append(f.w[j + 2][1:-1])
                elif j > k or mine[f.w[k]]:
                    fields.append(f.w[j] if j > k else mine[f.w[k]])
        return texts, fields

    def one(name, q, line):
        """a branch, and the branches in it that ask for another word (info.how == "bail")"""
        inner = []
        for x in ifs(f, b, q[1], q[2]):
            for r in x.parts:
                t, _ = says(r)
                if t and r[1] and any(True for _ in f.calls(r[1], r[2])):
                    inner.append((r, name + "/" + "+".join(t)))
        whole = f.sounds(q[1], q[2], [(r[1], r[2]) for r, _ in inner])
        yield f, line, name, whole
        for r, n in inner:
            yield f, f.line[r[0]], n, whole | f.sounds(r[1], r[2])

    tops = list(ifs(f, b, a, z))
    asks = [x for x in tops if any(says(q)[0] for q in x.parts)]
    if not asks:  # no kind: every if that looks at a field of the message, and has more to do than return
        asks = [x for x in tops if any(says(q)[1] for q in x.parts) and any(True for q in x.parts for _ in f.calls(q[1], q[2]))]
    used = []
    for x in asks:
        for q in x.parts:
            t, fields = says(q)
            if not t and not any(True for _ in f.calls(q[1], q[2])):
                continue
            used.append((q[1], q[2]))
            yield from one(remote + "." + ("+".join(t) or "+".join(dict.fromkeys(fields)) or "else"), q, f.line[q[0]])
    plain = ("type", "typeof", "tostring", "tonumber")
    if any(n not in plain and not n.endswith(("WaitForChild", "FindFirstChild")) for n, _, i in f.calls(a, z, used) if not any(x.parts[0][0] <= i < (x.parts[-1][1] or 0) for x in asks)):
        yield f, f.line[b.start], remote, f.sounds(a, z, used)


def main():
    quiet, gaps, part = {}, {}, None
    for l in open(os.path.join(HERE, "quiet_events.txt"), encoding="utf-8").read().splitlines():
        if l.startswith("["):
            part = gaps if "known gaps" in l else quiet
        elif l.strip() and not l.startswith("#"):
            k, _, why = l.partition(" | ")
            part[k.strip()] = why.strip()
            if not why.strip():
                raise SystemExit("quiet_events.txt: no reason for " + k)
    rows = []
    for f, line, name, s in events():
        path = f if isinstance(f, str) else f.path.replace(os.sep, "/")[4:]
        rows.append((path, line, (f if isinstance(f, str) else f.key) + " " + name, name, s))
    used, files = {}, {}  # two names for one file are one sound: the player hears no difference
    for k, i in re.findall(r"^\s*(\w+) = \{? ?\"(rbxassetid://\d+)\"", read("src/shared/ConfigSounds.lua"), re.M):
        files[k] = i
    files.update(bank())  # Audio.play asks the bank first
    for r in rows:
        for s in r[4] or ():
            s = s.rstrip("?")
            used.setdefault(files.get(s, s), set()).add(r[3].split(".")[-1])
    silent, shared, new, seen, show = 0, 0, [], set(), "--all" in sys.argv
    for path, line, key, name, s in rows:
        own = {x.rstrip("?") for x in s or ()} - COMMON - {"(a sound)", "UI..."}
        lent = own and all(len(used[files.get(x, x)]) > 1 and not name.startswith(OWNER.get(x, "?")) for x in own)
        seen.add(key)
        text = "%-34s %-46s " % ("%s:%d" % (path, line), name)
        if s:
            shared += bool(lent)
            print(text + ", ".join(sorted(s)) + ("   SHARED" if lent else ""))
            if key in gaps or key in quiet:
                print("       ^ has a sound now: take its line out of quiet_events.txt")
        elif key in quiet:
            if show:
                print(text + "quiet on purpose: " + quiet[key])
        else:
            silent += 1
            if key not in gaps:
                new.append("NEW SILENT  %s:%d  %s%s" % (path, line, key, "  (the place in ACTIONS is gone)" if s is None else ""))
            elif show:
                print(text + "SILENT  known gap: " + gaps[key])
    lost = missing()
    for n, where in lost.items():
        if "missing " + n not in gaps:
            new.append("NEW MISSING  %s  the sound %s exists nowhere" % (where, n))
        elif show:
            print("%-34s %-46s MISSING  known gap: %s" % (where, n, gaps["missing " + n]))
    for k in [*quiet, *gaps]:
        if k not in seen and not (k.startswith("missing ") and k[8:] in lost):
            print("quiet_events.txt: no such event any more, take the line out: " + k)
    print("\n".join(new) + "\nGive it a sound, or a line with the reason in tools/sound/quiet_events.txt" if new else "nothing new")
    print("%d events, %d silent, %d shared, %d missing ids" % (len(rows), silent, shared, len(lost)))
    sys.exit(1 if new else 0)


main()
