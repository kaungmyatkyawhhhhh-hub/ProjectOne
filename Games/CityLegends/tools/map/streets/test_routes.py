"""test_routes.py (2 Jan 2027, was tools/map/test_routes.py of 1 January): bots for the maps' route line. The real client/RouteFinder (plain Lua 5.4,
buffers stand in as lists) finds the ways; everything is checked against the TRAFFIC'S OWN lanes (build/swarm34/map/lanes.json) and the built
streets (roads.json), not against our small graph.   python tools/map/test_routes.py [pairs]
  old    200 pairs without opts (races): the same points as the script in src/ gives
  new    300 pairs, half of them start or end in a side street; each also the old way: who is faster by the new clock
  fire   50 fires from the fire station and 50 from anywhere, with and without opts.against
Looks for the scripts next to itself first, then in src/. Writes routes.json (for draw_routes.py)."""
import collections, json, math, os, random, re, subprocess, sys, tempfile
import numpy as np
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = HERE
while not os.path.isdir(ROOT + "/src/client"): ROOT = os.path.dirname(ROOT)
sys.path[:0] = [ROOT + "/tools/ui_pack", HERE]; import luau
N = int(sys.argv[1]) if len(sys.argv) > 1 else 300
def path(n, d): return next(p for p in (f"{HERE}/{n}.lua", f"{ROOT}/src/{d}/{n}.lua") if os.path.exists(p))
D = json.load(open(ROOT + "/build/swarm34/map/lanes.json", encoding="utf-8"))
A = []
for a, k in D["live"]:
    l = D["lanes"][a - 1]
    if l["y"] and not l["skip"]:
        p = l["pts"][3 * (k - 1):3 * k + 3]
        if len(p) == 6: A.append(p)
A = np.array(A); random.seed(7)
R = json.load(open(ROOT + "/build/city_1to1/roads05_P1_P2_P3_P4_P5_P6_P7_P8_P9_P10_P11_P12/roads.json", encoding="utf-8"))
traffic = {l["road"] for l in D["lanes"] if l["y"]}
built = np.array([[*q[:3], max(q[6], q[7])] for r in R["roads"] + R["decks"] for q in r["s"]], float)
side = np.array([[*q[:3], q[3], q[4]] for r in R["roads"] if r["name"] not in traffic and len(r["s"]) > 12 for q in r["s"][4:-4:4]], float)
def main_spot():
    a = A[random.randrange(len(A))]; d = (a[3:] - a[:3]) / max(np.linalg.norm(a[3:] - a[:3]), 1e-6); return [*a[:3], d[0], d[2]]
def side_spot():
    a = side[random.randrange(len(side))]; s = random.choice((-1, 1)); return [*a[:3], a[3] * s, a[4] * s]
def pair(f, g, least=600):
    while True:
        a, b = f(), g()
        if math.hypot(a[0] - b[0], a[2] - b[2]) > least: return [*a, *b[:3]]
jobs = [("old", pair(main_spot, main_spot)) for _ in range(200)]
jobs += [("new", pair(*[(main_spot, main_spot), (main_spot, side_spot), (side_spot, main_spot), (side_spot, side_spot)][0 if k % 2 == 0 else 1 + k // 2 % 3])) for k in range(N)]
t = open(ROOT + "/src/shared/WorkSpots.lua", encoding="utf-8").read(); t = t[t.index("Fires = {"):]
fires = [[float(x) for x in m] for m in re.findall(r"\{ ([-\d.]+), ([-\d.]+), ([-\d.]+), \"", t)]
if not fires: fires = [[float(x) for x in m] for m in re.findall(r"\{ ([-\d.]+), ([-\d.]+), ([-\d.]+)", t)]
station = [35960., 31.5, 44576., 0., 1.]
jobs += [("fire", pair(lambda: station, lambda: random.choice(fires))) for _ in range(50)] + [("fire", pair(main_spot, lambda: random.choice(fires), 900)) for _ in range(50)]
GO = r'''
local dir = arg[1]
function __iter(t, ...) if type(t) == 'function' then return t, ... end return pairs(t) end
game = { GetService = function() local r = {} r.WaitForChild = function(_, n) return n == "Shared" and r or n end return r end }
Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
math.clamp = function(v, a, b) return v < a and a or v > b and b or v end
math.atan2 = function(y, x) return math.atan(y, x) end
table.find = function(t, v) for i, x in ipairs(t) do if x == v then return i end end end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
task = { wait = function() end }
bytes, fake, most, last = 0, 0, 0, 0
function CREATE(n) local m = collectgarbage("count") local t = table.pack(table.unpack({}, 1, 0)) t.n = nil for i = 0, n - 1 do t[i] = 0 end bytes = bytes + n LEN[t] = n fake = fake + collectgarbage("count") - m if os.clock() - last > 0 then lag = lag + os.clock() - last last = os.clock() end return t end lag = 0
LEN = setmetatable({}, { __mode = "k" })
function FILL(t) local c = os.clock() for i = 0, LEN[t] - 1 do if t[i] ~= 0 then t[i] = 0 end end c = os.clock() - c last = last + c lag = lag + c end
local loaded = {} function require(n) loaded[n] = loaded[n] or dofile(dir .. "/" .. n .. ".lua") return loaded[n] end
local R = dofile(dir .. "/RouteFinder.lua")
local O = dofile(dir .. "/Before.lua")
most, last = 0, os.clock()
local function rest() local n = os.clock() if n - last > most then most = n - last end last = n end
collectgarbage() collectgarbage("stop") local m0 = collectgarbage("count") most, last = 0, os.clock() local c0 = last
R.load(rest) rest() local ms = (os.clock() - c0 - lag) * 1000
local b0 = bytes fake = 0 collectgarbage() collectgarbage("restart")
print(string.format("LOAD %.0f %.2f %.0f", ms, most * 1000, b0 / 1024))
local T = R.test
local function out(r, ms, kb) local o = { string.format("ROUTE %.2f %.2f %.0f %.1f", ms, most * 1000, kb, r.long) }
	for _, k in ipairs({ "small", "against" }) do local l = {} for _, x in ipairs(r[k] or {}) do l[#l + 1] = x[1] .. ":" .. x[2] end o[#o + 1] = #l > 0 and table.concat(l, ",") or "-" end
	for i = 1, r.n do o[#o + 1] = string.format("%.1f %.1f %.1f", r.x[i], r.y[i], r.z[i]) end return table.concat(o, " ") end
local once
local function go(f, v, opts) -- (this PC does other things too: the quickest of three)
	local r, ms, kb = once(f, v, opts) local long = most
	for _ = 1, 2 do local _, m2 = once(f, v, opts) ms = math.min(ms, m2) long = math.min(long, most) end
	most = long return r, ms, kb
end
function once(f, v, opts)
	collectgarbage() collectgarbage("stop") local m = collectgarbage("count")
	most = 0 lag = 0 last = os.clock() local t0 = last
	local r = f(Vector3.new(v[1], v[2], v[3]), Vector3.new(v[4], 0, v[5]), Vector3.new(v[6], v[7], v[8]), rest, opts)
	rest() local ms = (os.clock() - t0 - lag) * 1000 local kb = collectgarbage("count") - m collectgarbage("restart")
	return r, ms, kb
end
go(R.find, { 35960, 31, 44576, 0, 1, 27000, 48, 27900 }, {}) -- (the first search makes its lists)
for line in io.lines(dir .. "/pairs.txt") do
	local what = line:match("%S+") local v = {} for n in line:gmatch("%S+", #what + 1) do v[#v + 1] = tonumber(n) end
	local r, ms, kb = go(R.find, v, nil)
	print(r and out(r, ms, kb) or "NONE")
	if what == "old" then
		local b = go(O.find, v, nil) print(b and out(b, 0, 0) or "NONE")
	else
		print(r and string.format("CLOCK %.3f", T.old(v)) or "CLOCK 0")
		for _, opts in ipairs(what == "fire" and { {}, { against = true } } or { {} }) do
			r, ms, kb = go(R.find, v, opts)
			print(r and string.format("CLOCK %.3f %.3f %d", T.new(), r.secs, R.steps) or "CLOCK 0") print(r and out(r, ms, kb) or "NONE")
		end
	end
end'''
# what only the test needs of the script's inside: the way as a list of pieces, timed by the script's own numbers (no ENTER, SLOW, AGAINST)
HOOK = '''
local T = {}
function T.time(way, start, goal)
	local t, was = start.cost + goal.cost, nil
	local function one(d, s0, s1)
		local p = d // 2
		local long = buffer.readu16(pl, p * 2)
		t += ((s1 or long) - (s0 or 0)) / SPEED[buffer.readu8(pf, p) % 16]
		local h, g = buffer.readu8(ph, p), buffer.readu8(pg, p)
		if d % 2 == 1 then h, g = (g + 45) % 90, (h + 45) % 90 end
		if was then local k = math.abs(was - h) t += turns[if k > 45 then 90 - k else k] end
		was = g
	end
	if #way == 0 then one(start.d, start.s, goal.s) return t end
	for i = #way, 1, -1 do one(way[i], if i == #way then start.s else nil) end
	one(goal.d, nil, goal.s)
	return t
end
function T.new() local l = RouteFinder.lastNew return T.time(l.way, l.start, l.goal) end
function T.old(v)
	local l = RouteFinder.lastOld
	local of, first, last = {}, {}, {}
	for p = 1, mains do local o = buffer.readu32(po, p * 4) if of[#of] ~= o then table.insert(of, o) first[#of] = p end last[#of] = p end
	local function at(e, s) for p = first[e], last[e] do local n = buffer.readu16(pl, p * 2) if s <= n or p == last[e] then return p, math.min(s, n) end s -= n end end
	local function spot(s, from) -- the same place, priced by the new clock
		local p, k = at(s.e, s.s)
		local x, y, z = if from then v[1] else v[6], if from then v[2] else v[7], if from then v[3] else v[8]
		local d = math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
		local over = math.max(0, d - buffer.readu8(pw, p))
		local c = d * 0.02 + math.min(over, 60) / 20 + math.max(0, over - 60) / 8 + math.max(0, math.abs(y - s.y) - 6)
		if from and s.cost >= 260 then c += START_ROUND end
		return { d = p * 2, s = k, cost = c }
	end
	local s, g = spot(l.start, true), spot(l.goal)
	if l.direct then
		local way = {}
		for p = g.d // 2 - 1, s.d // 2, -1 do table.insert(way, p * 2) end
		return T.time(way, s, g)
	end
	local way = {}
	for p = g.d // 2 - 1, first[l.goal.e], -1 do table.insert(way, p * 2) end
	for _, e in l.way do for p = last[e], first[e], -1 do table.insert(way, p * 2) end end
	for p = last[l.start.e], s.d // 2, -1 do table.insert(way, p * 2) end
	return T.time(way, s, g)
end
RouteFinder.test = T
'''
def sub1(s, a, b): assert s.count(a) == 1, (s.count(a), a); return s.replace(a, b)
def lists(s):  # buffer.readu16(b, i) -> b[i]: as quick as the real thing, which is built in
    def args(s, i):
        d, out, k = 1, [], i
        while True:
            c = s[i]
            if c == "(": d += 1
            elif c == ")":
                d -= 1
                if d == 0: out.append(s[k:i]); return out, i + 1
            elif c == "," and d == 1: out.append(s[k:i]); k = i + 1
            i += 1
    while True:
        m = re.search(r"buffer\s*\.\s*(\w+)\s*\(", s)
        if not m: return s
        a, e = args(s, m.end()); f = m[1]
        s = s[:m.start()] + (f"{a[0]}[{a[1]}]" if f.startswith("read") else f"{a[0]}[{a[1]}] = {a[2]}" if f.startswith("write") else f"CREATE({a[0]})" if f == "create" else f"FILL({a[0]})" if f == "fill" else f"LEN[{a[0]}]") + s[e:]
with tempfile.TemporaryDirectory() as tmp:
    for n in ("RoadGraph", "RoadStreets1", "RoadStreets2"):
        open(tmp + f"/{n}.lua", "w", encoding="utf-8").write(luau.convert(open(path(n, "shared"), encoding="utf-8").read(), n)[0])
    src = open(path("RouteFinder", "client"), encoding="utf-8").read()
    src = sub1(src, "	if direct then\n", "	RouteFinder.lastOld = if direct then { direct = true, start = direct[1], goal = direct[2] } else nil\n	if direct then\n")
    src = sub1(src, "	local s = startOf[c]\n", "	local s = startOf[c]\n	RouteFinder.lastOld = { way = way, start = s, goal = goalAt }\n")
    src = sub1(src, "	local start = bestStart\n", "	local start = bestStart\n	RouteFinder.lastNew = { way = way, start = start, goal = goal }\n")
    src = src[:src.rindex("return RouteFinder")] + HOOK + "\nreturn RouteFinder\n"
    open(tmp + "/RouteFinder.lua", "w", encoding="utf-8").write(lists(luau.convert(src, "RouteFinder")[0]))
    before = HERE + "/before_RouteFinder.lua"  # (the script of 1 January, to compare with)
    open(tmp + "/Before.lua", "w", encoding="utf-8").write(luau.convert(open(before, encoding="utf-8").read(), "Before")[0])
    open(tmp + "/pairs.txt", "w").write("\n".join(w + " " + " ".join("%.2f" % v for v in p) for w, p in jobs)); open(tmp + "/go.lua", "w").write(GO)
    out = subprocess.run(["lua", tmp + "/go.lua", tmp], capture_output=True, text=True)
    if out.returncode: print(out.stdout[-500:], out.stderr); sys.exit(1)
L = out.stdout.split("\n"); text = sum(len(re.sub(r'[^"]*"([^"]*)"', r"\1", open(path(n, "shared"), encoding="utf-8").read())) for n in ("RoadStreets2",)) + 54000 * 2 + 14000
ld = L[0].split(); print(f"load {ld[1]} ms here, longest stretch {ld[2]} ms; kept: buffers {ld[3]} KB + text about {text // 1024} KB; a search keeps {(30123 * 18) // 1024} KB of lists for the next one")
# ---------------- the checks
mid = (A[:, :3] + A[:, 3:]) / 2; v = A[:, 3:] - A[:, :3]; AL = np.maximum(np.linalg.norm(v[:, [0, 2]], axis=1), 1e-6); v2 = v[:, [0, 2]] / AL[:, None]
cell = collections.defaultdict(list)
for i, m in enumerate(mid): cell[(int(m[0] // 64), int(m[2] // 64))].append(i)
jx = collections.defaultdict(list)
for a, k, b, m in D["links"]:
    la, lb = D["lanes"][a - 1], D["lanes"][b - 1]
    if la["y"] and lb["y"]:
        p = la["pts"][3 * k:3 * k + 3] or la["pts"][-3:]; q = lb["pts"][3 * (m - 1):3 * m]; jx[(int(p[0] // 64), int(p[2] // 64))].append((p[0], p[2], q[0], q[2]))
BT = cKDTree(built[:, [0, 2]])
import surf
def lane(x, u, way=1):
    c = (int(x[0] // 64), int(x[2] // 64)); ids = np.array([i for a in (-1, 0, 1) for b in (-1, 0, 1) for i in cell.get((c[0] + a, c[1] + b), ())], int)
    if not len(ids): return False
    w = x[[0, 2]] - A[ids][:, [0, 2]]; s = np.clip((w * v2[ids]).sum(1), 0, AL[ids]); e = np.linalg.norm(w - v2[ids] * s[:, None], axis=1)
    return bool(((e < 16) & (v2[ids] @ u * way > .5) & (abs(mid[ids][:, 1] - x[1]) < 14)).any())
def turn(x, u):
    c = (int(x[0] // 64), int(x[2] // 64))
    for a in (-2, -1, 0, 1, 2):
        for b in (-2, -1, 0, 1, 2):
            for (ax, az, bx, bz) in jx.get((c[0] + a, c[1] + b), ()):
                g = np.array([bx - ax, bz - az]); m = math.hypot(*g)
                if m < 1: continue
                h = np.array([x[0] - ax, x[2] - az]); s = min(max(h @ g / m, 0), m)
                if np.linalg.norm(h - g / m * s) < 24 and g @ u / m > .3: return True
    return False
def street(x):  # on a built street: within its half width, on its level (Dala's town plan: by z)
    if x[2] > 48300 and x[0] < 33200: return None
    return any(math.hypot(built[k, 0] - x[0], built[k, 2] - x[2]) < math.hypot(built[k, 3] + .5, 5) and abs(built[k, 1] - x[1]) < 5 for k in BT.query_ball_point([x[0], x[2]], 46))
def parse(l):
    f = l.split(); span = lambda s: [] if s == "-" else [tuple(map(int, x.split(":"))) for x in s.split(",")]
    return dict(ms=float(f[1]), most=float(f[2]), kb=float(f[3]), long=float(f[4]), small=span(f[5]), against=span(f[6]), p=np.array(list(map(float, f[7:]))).reshape(-1, 3))
stat = collections.defaultdict(list); bad = collections.Counter(); seen = collections.Counter(); show = []
def check(r):
    for i, (p, q) in enumerate(zip(r["p"], r["p"][1:]), 1):
        d = q - p; n = math.hypot(d[0], d[2]); small = any(a <= i < b for a, b in r["small"]); wrong = any(a <= i < b for a, b in r["against"])
        for t in np.arange(10, n, 20):
            x = p + d * t / n; u = np.array([d[0], d[2]]) / n; kind = "small" if small else "against" if wrong else "main"; seen[kind] += 1
            if small: ok = street(x); ok = bool(surf.road([x], 4, 4)[0]) if ok is False else ok; seen["Dala (plan only)"] += ok is None; ok = ok is not False
            elif wrong: ok = lane(x, u, -1) or bool(surf.road([x], 3.5, 3.5)[0]); seen["against, across a junction"] += not lane(x, u, -1)
            else: ok = lane(x, u) or turn(x, u)
            if not ok: bad[kind] += 1; stat["bad " + kind].append(x.round().tolist())
k = 1; same = 0; res = []
def clock(l): return [float(x) for x in l.split()[1:]]
for what, pr in jobs:
    a = L[k]; k += 1
    if what == "old":
        b = L[k]; k += 1; same += a.split()[4:] == b.split()[4:]; r = parse(a); check(r); stat["old ms"].append(r["ms"]); stat["old most"].append(r["most"]); continue
    t0 = clock(L[k])[0]; old = parse(a) if a != "NONE" else None; k += 1; row = dict(what=what, pair=pr, t0=t0, old=old)
    for name in (["new", "fire"] if what == "fire" else ["new"]):
        c, l = clock(L[k]), L[k + 1]; k += 2
        if l == "NONE": bad["no way"] += 1; print("none", what, pr); continue
        r = parse(l); r["t"], r["want"], r["steps"] = c; row[name] = r; check(r)
        for key in ("ms", "most", "kb"): stat[key].append(r[key])
    res.append(row)
P = lambda a, q: float(np.percentile(a, q)) if len(a) else 0
print(f"old way of asking (races): {same} of 200 exactly as before; {P(stat['old ms'], 50):.1f} ms, most {max(stat['old ms']):.1f}, longest stretch {max(stat['old most']):.2f} ms")
st = [r[n]["steps"] for r in res for n in ("new", "fire") if r.get(n)]; print(f"steps of a search: middle {P(st, 50):.0f}, 95% {P(st, 95):.0f}, most {max(st):.0f}; sum of the wanted seconds {sum(r[n]['want'] for r in res for n in ('new', 'fire') if r.get(n)):.0f}")
print("places looked at every 20 studs:", dict(seen), "| wrong:", dict(bad))
for n in ("main", "small", "against"): print("  wrong", n, stat["bad " + n][:8])
print(f"search here: middle {P(stat['ms'], 50):.1f} ms, 95% {P(stat['ms'], 95):.1f}, most {max(stat['ms']):.1f}; longest stretch between two rests: 99% {P(stat['most'], 99):.2f} ms, most {max(stat['most']):.2f}; garbage {P(stat['kb'], 50):.0f} KB, most {max(stat['kb']):.0f}")
def share(r):
    return sum(np.linalg.norm(np.diff(r["p"][a - 1:b][:, [0, 2]], axis=0), axis=1).sum() for a, b in r["small"]) / max(r["long"], 1)
slower = other = 0
def same_ends(r):  # (yesterday's line could begin or end up to 800 studs away from you, in another street: no fair race)
    a, b = np.array(r["old"]["p"]), np.array(r["new"]["p"]); return max(np.linalg.norm(a[0] - b[0]), np.linalg.norm(a[-1] - b[-1])) < 40
for kind, f in (("main road to main road", lambda i: i % 2 == 0), ("a side street at one or both ends", lambda i: i % 2 == 1)):
    rows = [r for i, r in enumerate(x for x in res if x["what"] == "new") if f(i) and "new" in r and r["old"]]
    ch = [r for r in rows if r["new"]["small"]]; gain = [r["t0"] - r["new"]["t"] for r in rows]; slower += sum(r["new"]["want"] > r["t0"] + .6 and same_ends(r) for r in rows); other += sum(not same_ends(r) for r in rows)
    cut = [r["t0"] - r["new"]["t"] for r in ch]; pc = [g / r["t0"] * 100 for g, r in zip(cut, ch)]
    print(f"{kind}: {len(rows)} ways, {len(ch)} use small streets; those save middle {P(cut, 50):.0f} s ({P(pc, 50):.0f}%), least {min(cut, default=0):.0f}, most {max(cut, default=0):.0f} s ({max(pc, default=0):.0f}%); small streets are {np.mean([share(r['new']) for r in rows]) * 100:.0f}% of the way; stretches in small streets a way: {np.mean([len(r['new']['small']) for r in rows]):.1f}, most {max(len(r['new']['small']) for r in rows)}")
print(f"slower than before by the script's own clock: {slower}; ways that begin or end at another spot than yesterday (not counted): {other}")
for name, rows in (("from the fire station", [r for r in res if r["what"] == "fire"][:50]), ("from anywhere", [r for r in res if r["what"] == "fire"][50:])):
    g = [r["new"]["t"] - r["fire"]["t"] for r in rows]; o = [r["t0"] - r["fire"]["t"] for r in rows if r["old"]]; use = [r for r in rows if r["fire"]["against"]]
    print(f"fires {name}: {len(use)} of {len(rows)} ways go against the traffic; against saves middle {P(g, 50):.0f} s, mean {np.mean(g):.0f}, most {max(g):.0f}; with the small streets, next to yesterday's line: middle {P(o, 50):.0f} s, most {max(o):.0f}; slower: {sum(r['fire']['want'] > r['new']['want'] + .5 for r in rows)}")
for r in res:
    for n in ("old", "new", "fire"):
        if r.get(n): r[n]["p"] = r[n]["p"].tolist()
json.dump(res, open(HERE + "/routes.json", "w"))
tot = sum(seen[x] for x in ("main", "small", "against")); share_bad = (bad["main"] + bad["small"] + bad["against"]) / tot
ok = same == 200 and share_bad <= .01 and not bad["no way"] and not slower and max(bad[n] / max(seen[n], 1) for n in ("main", "small", "against")) < .015
print("PASS" if ok else "FAIL"); sys.exit(not ok)
