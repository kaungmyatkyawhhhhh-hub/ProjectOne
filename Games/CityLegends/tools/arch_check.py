"""arch_check.py (31 Dec 2026): do the scripts in src/ still fit together? Reads only, no Studio, no packages, a few seconds.
  python tools/arch_check.py              src/ of this folder
  python tools/arch_check.py <folder>     the src/ in another folder (a copy)
  python tools/arch_check.py --prove      plants one fault of every kind in a copy in the temp folder: each has to be caught
FAIL (exit code 1) on: a script that is no good Luau, or uses a name nobody declared or only declares further down (tools/ui_pack/luau.py) |
a require of a module that is not there | server requiring client, client requiring server, shared requiring either | a new require circle |
Module.name where the module has no such name | a script over 190,000 characters (Studio stops at 200,000) | WaitForChild on the map
without a timeout.
Can't see: a require whose path is worked out while playing (counted in the last line), names in a module that builds itself, a map part
that comes in as a function's parameter, remotes, attributes, and whether anything plays right."""
import collections, glob, os, re, shutil, sys, tempfile, time
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = next(p for p in (os.path.normpath(os.path.join(HERE, *[".."] * n)) for n in range(1, 5)) if os.path.exists(p + "/tools/ui_pack/luau.py"))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(REPO, "tools", "ui_pack"))
import luau

MOST = 190_000
# What is allowed today, each with its reason. Take a line out when it is repaired; never add one to get a PASS.
CIRCLES = [{"client/UI", "client/RewardFx"}]  # RewardFx loads UI inside a function
FIELDS = set()  # "client/Some: Module.name"
WAITS = set()  # "client/Some: the call"

TREE = {("ReplicatedStorage", "Shared"): "shared", ("ServerScriptService", "Server"): "server", ("StarterPlayer", "StarterPlayerScripts", "Client"): "client"}
AT = {v: k for k, v in TREE.items()}
MAP = r"(?:workspace\b|game\.Workspace\b|game:GetService\(\"Workspace\"\)|Config\.(?:mapRoot|mapAt|activeMap)\()"
SKIP = re.compile(r"--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`", re.S)
blank = lambda s: re.sub(r"[^\n]", " ", s)


def views(t):
    """two texts of the same length: without comments, and without comments and what stands between quotes ({...} in `...` stays)"""
    def inside(m):
        s = m.group()
        if s.startswith("--"):
            return blank(s)
        if s[0] == "`":
            return re.sub(r"\{[^{}]*\}|[^{}]", lambda k: " " + k.group()[1:-1] + " " if len(k.group()) > 1 else blank(k.group()), s)
        return s[0] + blank(s[1:-1]) + s[-1]
    return SKIP.sub(lambda m: blank(m.group()) if m.group().startswith("--") else m.group(), t), SKIP.sub(inside, t)


def closing(bare, i):
    """the place of the bracket that closes the one at i"""
    d = 0
    for m in re.compile(r"[()\[\]{}]").finditer(bare, i):
        d += 1 if m.group() in "([{" else -1
        if d == 0:
            return m.start()
    return len(bare)


def grammar(name, text):
    """syntax, undeclared names, a line that starts with (, too many locals"""
    try:
        p = luau.convert(text, name)[1]
    except luau.Err as e:
        return ["not good Luau: %s" % e]
    except Exception as e:  # (the small reader itself fell over a half written file)
        return ["%s: luau.py can't read it: %r" % (name, e)]
    return ["%s:%d: %s is not declared here (or only further down)" % (name, l, n) for n, l in p.unknown.items()] + list(p.warns)


class Script:
    def __init__(self, path, root):
        self.path = os.path.relpath(path, root).replace("\\", "/")[4:]  # client/Driving/init.lua
        raw = open(path, encoding="utf-8", errors="replace", newline="").read()
        self.text = raw.replace("\r\n", "\n")
        self.name = re.sub(r"(\.server|\.client)?\.luau?$", "", self.path)
        if self.name.endswith("/init"):
            self.name = self.name[:-5]
        self.side = self.path.split("/")[0]
        self.where = AT[self.side] + tuple(self.name.split("/")[1:])  # its place in the game
        self.code, self.bare = views(self.text)
        self.uses, self.alias, self.unread = [], {}, 0
        self.faults, self.late = grammar(self.path, self.text), self.waits()

    def line(self, i):
        return self.text.count("\n", 0, i) + 1

    def places(self, expr, depth=0):
        """every place in the game an expression can mean; [] = can't tell"""
        expr = re.sub(r"^\w+ and ", "", expr.strip())  # (shared and shared:WaitForChild(...))
        m = re.match(r"\(?\s*(script|game:GetService\(\s*\"(\w+)\"\s*\)|game\.(\w+)|[A-Za-z_]\w*)", expr)
        if not m or depth > 6:
            return []
        if m[1] == "script":
            at = [self.where]
        elif m[2] or m[3]:
            at = [(m[2] or m[3],)]
        else:
            d = re.search(r"^[ \t]*local %s\b[^=\n]*= ([^\n]+)" % m[1], self.code, re.M)
            at = self.places(d[1], depth + 1) if d else []
        rest = expr[m.end():]
        while rest and at:
            s = re.match(r"\s*\.(\w+)", rest) or re.match(r"\s*:(?:WaitForChild|FindFirstChild)\(([^()]*)\)", rest)
            if not s:
                break  # (":: any", a closing bracket, "and ...")
            if s[1] == "Parent" and "(" not in s[0]:
                at = [p[:-1] for p in at]
            else:
                names = re.findall(r'"([^"]+)"', s[1]) if "(" in s[0] else [s[1]]
                at = [p + (n,) for p in at for n in names]
            rest = rest[s.end():]
        return at

    def requires(self, known):
        """fills uses: (line, module or None, how it is written, runs while loading?)"""
        def add(i, expr, name=None):
            at = self.places(expr)
            if not at:
                self.unread += 1
            for p in at:
                side = next((TREE[p[:n]] for n in (2, 3) if p[:n] in TREE), None)
                full = side + "/" + "/".join(p[len(AT[side]):]) if side else ".".join(p)
                self.uses.append((self.line(i), full if full in known else None, full, self.bare[self.bare.rfind("\n", 0, i) + 1] not in " \t"))
                if name and full in known and len(at) == 1:
                    self.alias[name] = full
        for m in re.finditer(r"\brequire\s*\(|\bpcall\(\s*require\s*,", self.bare):
            i = self.bare.index("(", m.start())
            text = self.code[m.end():closing(self.bare, i)]
            n = re.search(r"\blocal (\w+)[^=\n]*= \(?$", self.bare[self.bare.rfind("\n", 0, m.start()) + 1:m.start()])
            loader = re.fullmatch(r"\s*script\.Parent:WaitForChild\((\w+)(?:, ?\d+)?\)(?: :: \w+)?", text)
            f = loader and re.findall(r"local function (\w+)\((\w+)", self.bare[max(0, m.start() - 300):m.start()])
            if f and f[-1][1] == loader[1]:  # local function mod(name) return require(script.Parent:WaitForChild(name)) end
                for c in re.finditer(r"\b%s\(\"" % f[-1][0], self.bare):
                    call = re.match(r"\"(\w+)\"\)", self.code[c.end() - 1:])
                    if call:
                        n = re.search(r"\blocal (\w+)[^=\n]*= $", self.bare[self.bare.rfind("\n", 0, c.start()) + 1:c.start()])
                        add(c.start(), "script.Parent." + call[1], n and n[1])
            else:
                add(m.start(), text, n and n[1])

    def makes(self):
        """the names this module gives away: M.name = , function M.name, { name = }, M["name"]. A `local function name` alone is not given away"""
        b = self.bare
        out = set(re.findall(r"[.:](\w+)\s*(?::[^=\n(]+)?=(?!=)", b)) | set(re.findall(r"\bfunction [\w.]+[.:](\w+)", b)) | set(re.findall(r'\["(\w+)"\]', self.code)) | set(re.findall(r"\bexport type (\w+)", b))
        for left in re.findall(r"^[ \t]*(\w+\.\w+(?:, ?\w+\.\w+)+) ?=(?!=)", b, re.M):  # M.A, M.B = 1, 2
            out |= {x.split(".")[-1] for x in re.split(r", ?", left)}
        own = set(re.findall(r"\blocal (?:function )?(\w+)", b))
        for m in re.finditer(r"(^[ \t]*|[{,;(][ \t]*)(\w+)[ \t]*=(?!=)(?=([^\n]*))", b, re.M):
            start = b.rfind("\n", 0, m.start(2)) + 1
            before = b[start:m.start(2)].strip()
            if m[2] not in out and (m[2] not in own or m[3].rstrip().endswith(",") or (before and ("{" in before or not before.startswith("local")))):
                out.add(m[2])
        return out

    def waits(self):
        """WaitForChild without a timeout on workspace, the map, or a local that comes from them"""
        names, out = set(), []
        if ":WaitForChild(" not in self.bare:
            return out
        for m in re.finditer(r"\blocal (\w+)[^=\n]*= ([^\n]+)|\bfor [\w_]+, (\w+)[^\n]*? in ([^\n]+)|(%s|\b\w+\b)" % MAP, self.bare):
            who, expr = m[1] or m[3], m[2] or m[4]
            if who:
                e = re.sub(r"^(?:ipairs|pairs)?\(+", "", self.code[m.start(2 if m[1] else 4):m.end()].strip())
                hit = re.match(MAP, e) or (re.match(r"\w+", e) and re.match(r"\w+", e)[0] in names and re.match(r"\w+\s*[.:]", e))
                (names.add if hit else names.discard)(who)
        root = MAP + "|" + "|".join(r"\b%s\b" % n for n in sorted(names)) if names else MAP
        for m in re.finditer(r":WaitForChild\(", self.bare):
            end = closing(self.bare, m.end() - 1)
            if "," in self.bare[m.end():end]:
                continue
            a = max(self.bare.rfind(c, 0, m.start()) for c in "\n=;,")  # (the chain in front of it, on its own line)
            front = self.code[a + 1:m.start()]
            k = None
            for k in re.finditer(root, front):
                pass
            if k and (k.start() == 0 or front[k.start() - 1] not in ".:\"'") and re.fullmatch(r"[^\s]*", re.sub(r"\([^()]*\)", "()", front[k.start():])):
                out.append((self.line(m.start()), (front[k.start():] + self.code[m.start():end + 1]).strip()))
        return out


def load(job):
    """(in its own process)"""
    return Script(*job)


def rings(edges):
    """groups of scripts that need each other"""
    idx, low, stack, on, out = {}, {}, [], set(), []
    def go(v):
        idx[v] = low[v] = len(idx)
        stack.append(v)
        on.add(v)
        for w in sorted(edges.get(v, ())):
            if w not in idx:
                go(w)
                low[v] = min(low[v], low[w])
            elif w in on:
                low[v] = min(low[v], idx[w])
        if low[v] == idx[v]:
            ring = set()
            while v not in ring:
                ring.add(stack.pop())
            on.difference_update(ring)
            if len(ring) > 1 or v in edges.get(v, ()):
                out.append(ring)
    for v in sorted(edges):
        if v not in idx:
            go(v)
    return out


def check(root, pool):
    F = pool.map(load, [(p, root) for p in sorted(glob.glob(root + "/src/**/*.lua*", recursive=True)) if p.endswith((".lua", ".luau"))], chunksize=4)
    known, bad = {s.name: s for s in F}, []
    if not F:
        return ["no scripts in " + root], ""
    for s in F:
        bad += s.faults
        if len(s.text) > MOST:
            bad.append("%s: %d characters, the limit here is %d" % (s.path, len(s.text), MOST))
        s.requires(known)
    every, loading = collections.defaultdict(set), collections.defaultdict(set)
    for s in F:
        for line, module, said, top in s.uses:
            to = said.split("/")[0]
            if to in AT and to != s.side and to != "shared":
                bad.append("%s:%d: %s requires %s (%s)" % (s.path, line, s.side, to, said))
            if not module:
                bad.append("%s:%d: requires %s, there is no such module" % (s.path, line, said))
            else:
                every[s.name].add(module)
                if top:
                    loading[s.name].add(module)
        for line, call in s.late:
            if s.name + ": " + call not in WAITS:
                bad.append("%s:%d: no timeout: %s" % (s.path, line, call))
    for ring in rings(loading):
        bad.append("a circle while loading, the game stops there: " + ", ".join(sorted(ring)))
    for ring in rings(every):
        if not any(ring <= c for c in CIRCLES) and ring not in rings(loading):
            bad.append("a new circle: " + ", ".join(sorted(ring)))
    # Module.name: does the module make that name? (or does another script add it: Config.Camera = ... in ConfigFeel)
    made = {n: known[n].makes() for n in {n for s in F for n in s.alias.values()}}
    added = {m for s in F for m in re.findall(r"\b(\w+\.\w+)\s*(?:=(?!=)|[-+*/.]+=)|\bfunction (\w+[.:]\w+)", s.bare)}
    added = {x.replace(":", ".") for pair in added for x in pair if x}
    for s in F:
        for a, module in s.alias.items():
            if len(re.findall(r"\blocal %s\b" % a, s.bare)) > 1:
                continue  # (two things with one name in this script: can't tell them apart)
            for m in re.finditer(r"(?<![\w.:\"])%s[.:](\w+)" % a, s.bare):
                if m[1] not in made[module] and a + "." + m[1] not in added and "%s: %s.%s" % (s.name, a, m[1]) not in FIELDS:
                    bad.append("%s:%d: %s.%s: %s has no %s" % (s.path, s.line(m.start()), a, m[1], module, m[1]))
    n = sum(len(v) for v in every.values())
    return bad, "%d scripts, %d requires followed, %d not readable, %d known circle(s), biggest script %d characters" % (len(F), n, sum(s.unread for s in F), len(CIRCLES), max(len(s.text) for s in F))


PLANTS = [  # (script, "end" = add to it or None = a new one, text, what the report has to say; None = only there for the next one)
    ("shared/ZZa.lua", None, 'local B = require(script.Parent.ZZb)\nreturn { b = B }\n', "circle while loading"),
    ("shared/ZZb.lua", None, 'local A = require(script.Parent.ZZa)\nreturn { a = A }\n', "circle while loading"),
    ("client/ZZc.lua", None, 'local M = {}\nfunction M.go()\n\treturn require(script.Parent:WaitForChild("ZZd"))\nend\nreturn M\n', "a new circle: client/ZZc, client/ZZd"),
    ("client/ZZd.lua", None, 'local C = require(script.Parent:WaitForChild("ZZc"))\nreturn { c = C }\n', "a new circle: client/ZZc, client/ZZd"),
    ("server/ZZe.lua", None, 'local P = require(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Client"):WaitForChild("Audio"))\nreturn P\n', "server requires client"),
    ("shared/ZZf.lua", None, 'local S = game:GetService("ServerScriptService"):WaitForChild("Server")\nreturn require(S:WaitForChild("Store"))\n', "shared requires server"),
    ("client/ZZg.lua", None, 'local G = require(script.Parent:WaitForChild("NotThere"))\nreturn G\n', "client/NotThere, there is no such module"),
    ("server/ZZh.lua", None, 'local H = {}\nfunction H.go(p)\n\treturn footRoot(p)\nend\nreturn H\n', "footRoot is not declared"),
    ("server/ZZi.lua", None, 'local I = {}\nfunction I.go()\n\treturn later()\nend\nlocal function later() end\nreturn I\n', "later is not declared"),
    ("server/ZZj.lua", None, 'local Store = require(script.Parent:WaitForChild("Store"))\nreturn { go = function() Store.movedAway() end }\n', "Store.movedAway"),
    ("server/ZZo.lua", None, 'local O = {}\nlocal function hidden() end\nO.go = function()\n\thidden()\nend\nreturn O\n', None),
    ("server/ZZp.lua", None, 'local O = require(script.Parent:WaitForChild("ZZo"))\nreturn { go = function() O.go() O.hidden() end }\n', "O.hidden"),
    ("shared/ZZk.lua", None, "return [[" + "x" * 190_001 + "]]\n", "characters, the limit here"),
    ("client/ZZl.lua", None, 'local map = workspace:WaitForChild("Yangon", 9)\nlocal roads = map:WaitForChild("Roads")\nreturn { roads }\n', 'no timeout: map:WaitForChild("Roads")'),
    ("client/ZZm.lua", None, 'local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))\nreturn { Config.mapRoot():WaitForChild("Sea") }\n', 'no timeout: Config.mapRoot():WaitForChild("Sea")'),
    ("client/ZZn.lua", None, "local x = = 1\nreturn x\n", "not good Luau"),
    ("client/Main.client.lua", "end", '\nlocal zz = mod("GoneModule")\n', "client/GoneModule, there is no such module"),
]


def prove(pool):
    d = tempfile.mkdtemp()
    try:
        shutil.copytree(REPO + "/src", d + "/src")
        want = []
        for f, old, new, says in PLANTS:
            open(d + "/src/" + f, "a" if old else "w", encoding="utf-8").write(new)
            if says:
                want.append((f, says))
        clean = set(check(REPO, pool)[0])
        bad = [b for b in check(d, pool)[0] if b not in clean]
        missed = [w for w in want if not any(w[1] in b for b in bad)]
        for b in bad:
            print("caught  " + b[:170])
        for w in missed:
            print("MISSED  %s: %s" % w)
        print("PLANTED %d, caught %d, other lines %d" % (len(want), len(want) - len(missed), sum(not any(w[1] in b for w in want) for b in bad)))
        return bool(missed)
    finally:
        shutil.rmtree(d, ignore_errors=True)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    t0 = time.time()
    with Pool(min(6, os.cpu_count() or 2)) as pool:
        if "--prove" in sys.argv:
            sys.exit(prove(pool))
        bad, note = check(os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else REPO, pool)
    for b in bad:
        print("FAIL  " + b)
    print("%s, %s, %.1f s" % ("PASS" if not bad else "%d FAULTS" % len(bad), note, time.time() - t0))
    sys.exit(1 if bad else 0)
