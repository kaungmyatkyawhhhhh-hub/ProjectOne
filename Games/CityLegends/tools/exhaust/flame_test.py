"""flame_test.py (28 Dec 2026): when does a tuned car spit flames? Runs src/shared/FlameRule.lua without Studio.
  python tools/exhaust/flame_test.py      (needs lua 5.4: LUA=path or ~/OneDrive/Documents/lua-5.4*)"""
import glob, os, shutil, subprocess, sys, tempfile
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, "tools", "ui_pack"))
import luau
lua = os.environ.get("LUA") or shutil.which("lua") or glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))[0]
d = tempfile.mkdtemp()
open(d + "/rule.lua", "w", encoding="utf-8").write(luau.convert(open(ROOT + "/src/shared/FlameRule.lua", encoding="utf-8").read(), "FlameRule")[0])
open(d + "/t.lua", "w").write(r'''
if not math.clamp then math.clamp = function(x, a, b) return math.max(a, math.min(b, x)) end end
local F, bad = dofile(arg[1]), 0
local function check(ok, what) if not ok then bad = bad + 1 end print((ok and "ok    " or "FAIL  ") .. what) end
local RED = { nisun_gtr = 7000, audy_r8 = 8250, lambrini_lp560 = 8500, ronin_cp9a_champ = 7000, bnw_m4_f82 = 7300 }
local function pull(st, red, secs, rpm, thr) for _ = 1, math.floor(secs * 60 + 0.5) do F.step(st, 1 / 60, rpm, red, thr) end end
local function lift(st, red, rpm, gear) local n, z = 0, 0 local l = F.step(st, 1 / 60, rpm, red, 0) if l then n, z = F.lift(st, rpm, gear, l) end return n, z end
local function hot(id, level, al) local st = F.new(F.row(id, nil, RED[id] or 7000), level, al or false) pull(st, RED[id] or 7000, st.row.heat + 1, (RED[id] or 7000) * 0.9, 1) return st end
for id, red in pairs(RED) do
	local r = F.CARS[id]
	local st = F.new(r, 2, false)
	pull(st, red, 2, red * 0.95, 1)
	check(lift(st, red, red * 0.95, 3) == 0, id .. ": a cold exhaust gives no flame")
	st = hot(id, 2)
	local n, z = lift(st, red, r.lift + 200, r.gears[1])
	check((r.kind == "one" and n == 1) or (r.kind == "few" and n >= 2 and n <= 3) or (r.kind == "chain" and n >= 3), id .. ": hot, lifted at " .. r.lift + 200 .. " rpm: " .. n .. " flame(s), size " .. z)
	pull(st, red, 1, red * 0.95, 1)
	check(lift(st, red, red * 0.95, 3) == 0, id .. ": none again one second later")
	pull(st, red, r.wait, red * 0.95, 1)
	check(lift(st, red, r.lift - 300, 3) == 0, id .. ": none under " .. r.lift .. " rpm")
end
local st = hot("nisun_gtr", 2)
check(lift(st, 7000, 5500, 6) == 0, "GT-R: none in 6th gear")
st = hot("nisun_gtr", 2) st.rpm = 6700 local n = F.shift(st, 3) check(n == 1, "GT-R: one flame on a full-throttle change at 6,700")
st = hot("nisun_gtr", 0) check(lift(st, 7000, 6800, 3) == 0, "a stock car never")
st = hot("nisun_gtr", 1) check(lift(st, 7000, 5000, 3) == 0, "a catless pipe only: not at 5,000") pull(st, 7000, 2, 6800, 1) n = lift(st, 7000, 6500, 3) check(n == 1, "...one small one at 6,500")
st = hot("ronin_cp9a_champ", 1, true) n = lift(st, 7000, 4000, 2) check(n >= 3, "anti-lag: a chain (" .. n .. ")")
-- the Flame Tune in town: 5 minutes of hard pulls, 4 s on the throttle and 2 s off, gears 2 to 4
local total, lifts = 0, 0
st = F.new(F.CARS.nisun_gtr, 2, false)
for i = 1, 50 do pull(st, 7000, 4, 6500, 1) lifts = lifts + 1 total = total + lift(st, 7000, 6500, 2 + i % 3) pull(st, 7000, 2, 3000, 0) end
print(("      5 minutes of hard driving: %d lift-offs, %d flames (before: 6 to 9 on every one)"):format(lifts, total))
check(total <= 50 and total >= 20, "flames stay a rare, single thing")
local cars, can = 0, 0
for id, r in pairs(F.CARS) do cars = cars + 1 if r.can then can = can + 1 end if r.lift < 3400 or r.gears[1] > r.gears[2] or (r.shift and r.shift < r.lift) then check(false, id .. " row") end end
check(cars == 65 and can == 59, cars .. " cars, " .. can .. " can have a Flame Tune")
check(not F.can("bentz_gls") and F.can("toyoka_ae86") and F.can("audy_r8_sport", "audy_r8"), "who can")
print(bad == 0 and "ALL GOOD" or bad .. " WRONG") os.exit(bad == 0 and 0 or 1)
''')
r = subprocess.call([lua, d + "/t.lua", d + "/rule.lua"]); shutil.rmtree(d, True); sys.exit(r)
