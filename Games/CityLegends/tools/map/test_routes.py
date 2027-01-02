"""test_routes.py (1 Jan 2027): bots for the maps' route line. The real client/RouteFinder (plain Lua 5.4) finds the way between 200 random
pairs of street places; then, against the TRAFFIC'S OWN lanes (build/swarm34/map/lanes.json from dump_lanes.py, not the small graph): does
every stretch lie on a live lane that runs the same way, does every crossing it turns at have that turn, how much longer than the straight
line, how long does the search take.    python tools/map/dump_lanes.py && python tools/map/test_routes.py
That is the races' way of asking; the players' way (small streets, fire crews) is only tried here, 40 times: streets/test_routes.py (over a minute) checks it."""
import json, math, os, random, subprocess, sys, tempfile, collections, shutil
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, ROOT + "/tools/ui_pack"); import luau
N = int(sys.argv[1]) if len(sys.argv) > 1 else 200
SRC = os.environ.get("SRC") or ROOT + "/src"  # (SRC=folder: a copy)
D = json.load(open(ROOT + "/build/swarm34/map/lanes.json", encoding="utf-8"))
A, W = [], []
for a, k in D["live"]:
    l = D["lanes"][a - 1]
    if l["y"] and not l["skip"]:
        p = l["pts"][3 * (k - 1):3 * k + 3]
        if len(p) == 6: A.append(p); W.append((a, k))
A = np.array(A); random.seed(7)
pairs = []
while len(pairs) < N:
    i, j = random.randrange(len(A)), random.randrange(len(A))
    a, b = A[i], A[j]
    if math.hypot(a[0] - b[0], a[2] - b[2]) > 600:
        d = (a[3:] - a[:3]) / max(np.linalg.norm(a[3:] - a[:3]), 1e-6)
        pairs.append([*a[:3], d[0], d[2], *b[:3]])
with tempfile.TemporaryDirectory() as t:
    for n, d in (("RouteFinder", "client"), ("RoadGraph", "shared"), ("RoadStreets1", "shared"), ("RoadStreets2", "shared")):
        open(t + f"/{n}.lua", "w", encoding="utf-8").write(luau.convert(open(f"{SRC}/{d}/{n}.lua", encoding="utf-8").read(), n)[0])
    shutil.copy(HERE + "/buffer.lua", t)
    open(t + "/pairs.txt", "w").write("\n".join(" ".join("%.2f" % v for v in p) for p in pairs))
    open(t + "/go.lua", "w").write('''
local dir = arg[1]
dofile(dir .. "/buffer.lua")
math.atan2 = math.atan
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
function __iter(t, ...) if type(t) == 'function' then return t, ... end return pairs(t) end
game = { GetService = function() local r = {} r.WaitForChild = function(_, n) return n == "Shared" and r or n end return r end }
Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
math.clamp = math.clamp or function(v, a, b) return v < a and a or v > b and b or v end
table.find = table.find or function(t, v) for i, x in ipairs(t) do if x == v then return i end end end
task = { wait = function() end }
local loaded = {} function require(n) loaded[n] = loaded[n] or dofile(dir .. "/" .. n .. ".lua") return loaded[n] end
local R = dofile(dir .. "/RouteFinder.lua")
local c0 = os.clock() local most, last = 0, c0
local function rest() local n = os.clock() most = math.max(most, n - last) last = n end
collectgarbage() local m0 = collectgarbage("count") R.load(rest) collectgarbage() print(string.format("LOAD %.1f %.0f", (os.clock() - c0) * 1000, collectgarbage("count") - m0))
for line in io.lines(dir .. "/pairs.txt") do
	local v = {} for n in line:gmatch("%S+") do v[#v + 1] = tonumber(n) end
	collectgarbage() collectgarbage("stop") local m = collectgarbage("count")
	last = os.clock() local t0 = last most = 0
	local r = R.find(Vector3.new(v[1], v[2], v[3]), Vector3.new(v[4], 0, v[5]), Vector3.new(v[6], v[7], v[8]), rest)
	rest() local ms = (os.clock() - t0) * 1000 local kb = collectgarbage("count") - m collectgarbage("restart")
	if r then local o = { string.format("ROUTE %.2f %.2f %.0f %.1f", ms, most * 1000, kb, r.long) } for i = 1, r.n do o[#o + 1] = string.format("%.0f %.0f %.0f", r.x[i], r.y[i], r.z[i]) end print(table.concat(o, " "))
	else print("NONE") end
end
local n, small, back, wrong = 0, 0, 0, 0 -- the players' way, and a fire crew's: never slower
for line in io.lines(dir .. "/pairs.txt") do
	n = n + 1 if n > 40 then break end
	local v = {} for x in line:gmatch("%S+") do v[#v + 1] = tonumber(x) end
	local function ask(opts) return R.find(Vector3.new(v[1], v[2], v[3]), Vector3.new(v[4], 0, v[5]), Vector3.new(v[6], v[7], v[8]), rest, opts) end
	local a, b = ask({}), ask({ against = true })
	if not (a and b and a.n > 1 and b.n > 1 and b.secs <= a.secs + 0.5 and #a.against == 0) then wrong = wrong + 1 else small = small + (#a.small > 0 and 1 or 0) back = back + (#b.against > 0 and 1 or 0) end
end
print("NEW " .. wrong .. " " .. small .. " " .. back)''')
    out = subprocess.run(["lua", t + "/go.lua", t], capture_output=True, text=True)
    if out.returncode: print(out.stderr); sys.exit(1)
lines = out.stdout.split("\n"); print(lines[0], "(ms, KB kept)")
new = [int(x) for x in next(l for l in lines if l.startswith("NEW")).split()[1:]]; print(f"players' way, 40 asked: {new[0]} wrong, {new[1]} use small streets, {new[2]} go against the traffic in a fire car")
# the check: a point every 20 studs of the way, a live piece within 20 studs (wide roads: the whole carriageway) that runs the same way
mid = (A[:, :3] + A[:, 3:]) / 2; v = A[:, 3:] - A[:, :3]; L = np.maximum(np.linalg.norm(v[:, [0, 2]], axis=1), 1e-6); v2 = v[:, [0, 2]] / L[:, None]
cell = collections.defaultdict(list)
for i, m in enumerate(mid): cell[(int(m[0] // 64), int(m[2] // 64))].append(i)
jx = collections.defaultdict(list)  # the turns: short jumps between lanes
for a, k, b, m in D["links"]:
    la, lb = D["lanes"][a - 1], D["lanes"][b - 1]
    if la["y"] and lb["y"]:
        p = la["pts"][3 * k:3 * k + 3] or la["pts"][-3:]; q = lb["pts"][3 * (m - 1):3 * m]
        jx[(int(p[0] // 64), int(p[2] // 64))].append((p[0], p[2], q[0], q[2]))
bad, found, ratio, ms, most, kb, pts, wrong = 0, 0, [], [], [], [], [], []
for pr, l in zip(pairs, lines[1:]):
    if not l.startswith("ROUTE"): bad += 1; print("none", pr); continue
    f = [float(x) for x in l.split()[1:]]; found += 1; ms.append(f[0]); most.append(f[1]); kb.append(f[2])
    r = np.array(f[4:]).reshape(-1, 3); pts.append(len(r))
    ratio.append(f[3] / math.hypot(pr[0] - pr[5], pr[2] - pr[7]))
    for p, q in zip(r, r[1:]):
        d = q - p; n = math.hypot(d[0], d[2])
        for t in np.arange(10, n, 20):
            x = p + d * t / n; u = np.array([d[0], d[2]]) / n
            c = (int(x[0] // 64), int(x[2] // 64))
            ids = np.array([i for a in (-1, 0, 1) for b in (-1, 0, 1) for i in cell.get((c[0] + a, c[1] + b), ())], int)
            ok = False
            if len(ids):
                w = x[[0, 2]] - A[ids][:, [0, 2]]; s = np.clip((w * v2[ids]).sum(1), 0, L[ids])
                e = np.linalg.norm(w - v2[ids] * s[:, None], axis=1)
                ok = bool(((e < 16) & (v2[ids] @ u > 0.5) & (abs(mid[ids][:, 1] - x[1]) < 14)).any())
            if not ok:  # ... or it is one of the traffic's own turns
                for a in (-2, -1, 0, 1, 2):
                    for b in (-2, -1, 0, 1, 2):
                        for (ax, az, bx, bz) in jx.get((c[0] + a, c[1] + b), ()):
                            g = np.array([bx - ax, bz - az]); m = math.hypot(*g)
                            if m < 1: continue
                            h = np.array([x[0] - ax, x[2] - az]); s = min(max(h @ g / m, 0), m)
                            if np.linalg.norm(h - g / m * s) < 24 and g @ u / m > 0.3: ok = True
            wrong.append((not ok, x, u))
n = sum(1 for w in wrong if w[0]); share = n / len(wrong)
P = lambda a, q: float(np.percentile(a, q))
print(f"{found} of {N} found; {len(wrong)} places looked at every 20 studs, {n} not on a live lane or turn of that direction ({share * 100:.2f}%)")
print(f"length / straight line: middle {P(ratio, 50):.2f}, 95% {P(ratio, 95):.2f}, most {max(ratio):.2f}; points {P(pts, 50):.0f}, most {max(pts)}")
print(f"search here: middle {P(ms, 50):.1f} ms, 95% {P(ms, 95):.1f}, most {max(ms):.1f}; longest stretch between two rests {max(most):.2f} ms; garbage {P(kb, 50):.0f} KB, most {max(kb):.0f}")
for w in [w for w in wrong if w[0]][:12]: print("   ", w[1].round().tolist(), w[2].round(2).tolist())
sys.exit(1 if bad or new[0] or not new[1] or share > 0.01 else 0)
