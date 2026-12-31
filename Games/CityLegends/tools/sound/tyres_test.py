"""tyres_test.py (31 Dec 2026): client/TyreSound without Studio: do grip, wear and road change the sound the right way, and does it repeat?
  python tools/sound/tyres_test.py      (it hears nothing: somebody has to listen)"""
import glob, os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(ROOT, "tools", "ui_pack"))
import luau
TEST = r'''
local R = dofile(arg[2])
local T = assert(load(io.open(arg[1]):read("a"), "@TyreSound"))()
local bad = 0
local function check(ok, what) if not ok then bad = bad + 1 end print((ok and "ok    " or "FAIL  ") .. what) end
local function mix(slip, t, sc) t = t or {} t.wet = t.wet or 0 return T.mix(slip, sc or 0, t) end
local function first(t) for s = 0, 80, 0.5 do if mix(s, t) > 0.02 then return s end end return 99 end
check(mix(0) == 0, "no slip, no cry")
check(first({ sticky = 0.15 }) < first({ sticky = 0.6 }) and first({ sticky = 0.6 }) < first({ sticky = 1 }), "hard rubber cries sooner than sport, sport sooner than slicks: " .. first({ sticky = 0.15 }) .. " " .. first({ sticky = 0.6 }) .. " " .. first({ sticky = 1 }))
check(first({ worn = 0.9 }) < first({ worn = 0 }), "worn tyres cry sooner")
local c1, s1, _, _, h1 = mix(45, { sticky = 0.15 }) local c2, s2, _, _, h2 = mix(45, { sticky = 1 })
check(c1 > c2 and s2 / c2 > s1 / c1 and h1 > h2, string.format("cheap: a high note (%.2f cry, %.2f scrub, %.0f Hz); slicks: low and scrubbing (%.2f, %.2f, %.0f Hz)", c1, s1, h1, c2, s2, h2))
local c3, s3 = mix(45, { worn = 1 }) local c4, s4 = mix(45, { worn = 0.3 })
check(c3 < c4 and s3 > s4, "bald: less note, more scrub than half worn")
local w, ws, _, wh = mix(45, { wet = 1 }) check(w < 0.1 and wh > 0.4, "wet: hardly a cry, water instead")
local g, gs, gl = mix(45, { road = "loose" }) check(g == 0 and gs == 0 and gl > 0.7, "gravel, grass: no cry, stones instead")
local _, _, _, _, ha = mix(45, { road = "asphalt" }) local _, _, _, _, hc = mix(45, { road = "concrete" }) check(hc > ha * 1.2, "concrete sings higher")
local _, _, _, _, k1 = mix(45, { kg = 900 }) local _, _, _, _, k2 = mix(45, { kg = 2600 }) check(k1 > k2, "a heavy car sounds lower")
local cl, sl = mix(45, { spin = 1 }) local cf, sf = mix(45, {}) check(cl < cf and sl > sf, "locked or spinning: more scrub")
check(mix(0, { sticky = 0.9 }, 0.75) < mix(0, { sticky = 0.15 }, 0.75), "pulling away: sticky tyres hardly chirp")
for _, r in ipairs({ "asphalt", "concrete", "rough", "loose" }) do for s = 0, 120, 4 do for q = 0, 1, 0.25 do for v = 0, 1, 0.25 do for wt = 0, 1, 0.5 do
	local a, b, c, d, e = mix(s, { sticky = q, worn = v, wet = wt, road = r, spin = v, press = -1, kg = 1500 }, q)
	for _, x in ipairs({ a, b, c, d }) do if not (x >= 0 and x <= 1.01) then bad = bad + 1 print("FAIL  out of range", r, s, q, v, wt, x) end end
	if not (e >= 480 and e <= 1350) then bad = bad + 1 print("FAIL  note", e) end
end end end end end
math.randomseed(4)
for _, hz in ipairs({ 560, 780, 1150 }) do
	local last, same, seen, own = nil, 0, {}, 0
	for i = 1, 3000 do
		local take, sp = T.pick(T.TAKES.cry, last, hz, i % 4 == 1, math.random())
		if last and take.id == last.id then same = same + 1 end
		seen[take] = (seen[take] or 0) + 1
		if take.own then own = own + 1 end
		if not (sp >= 0.84 and sp <= 1.19) then bad = bad + 1 print("FAIL  speed", sp) end
		last = take
	end
	local n = 0 for _, c in pairs(seen) do if c > 60 then n = n + 1 end end
	check(same == 0 and n >= 3 and own > 300, string.format("%d Hz: never the same recording twice running, %d recordings in turn, the owner's own %d%% of the time", hz, n, own // 30))
end
for name, l in pairs(T.TAKES) do for _, t in ipairs(l) do local g = T.gainOf(t) if not (g > 0.1 and g <= 8 and t.to > t.from + 0.5) then bad = bad + 1 print("FAIL  take", name, t.id, g) end end end
check(math.abs(T.gainOf(T.TAKES.cry[1]) - 0.36) < 0.01, "the owner's screech is as loud as before")
print(bad == 0 and "ALL GOOD" or bad .. " WRONG") os.exit(bad == 0 and 0 or 1)
'''
d = tempfile.mkdtemp()
try:
    open(d + "/T.lua", "w", encoding="utf-8").write(luau.convert(open(ROOT + "/src/client/TyreSound.lua", encoding="utf-8").read(), "TyreSound")[0]); open(d + "/test.lua", "w", encoding="utf-8").write(TEST)
    lua = os.environ.get("LUA") or shutil.which("lua") or glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))[0]
    sys.exit(subprocess.call([lua, d + "/test.lua", d + "/T.lua", ROOT + "/tools/ui_pack/roblox.lua"]))
finally:
    shutil.rmtree(d, True)
