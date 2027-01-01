"""test_jobtravel.py (1 Jan 2027): server/JobTravel (taking a job takes you there) in plain Lua: who may go, the 20 s, your own car for the jobs
on foot only on a free, level kerb; and server/Main.server's FastTravel: nothing but home, a robbery's NEXT and a job.
    python tools/map/test_jobtravel.py"""
import os, re, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, ROOT + "/tools/ui_pack"); import luau
read = lambda p: open(ROOT + "/" + p, encoding="utf-8").read()
bad = 0
main = read("src/server/Main.server.lua"); tr = main[main.index("local function travel("):main.index("FastTravel.OnServerInvoke")]
for what, ok in (("travel refuses every place but home", 'spotId ~= "home" and not (game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TravelAnywhere")' in tr),
                 ("travel refuses while robbing and on a job", all(x in tr for x in ('"Rope"', '"InBlackout"', '"InTrolley"', '"WorkJob"', '"Officer"', '"Loot"', '"Lockup"', '"Wanted"'))),
                 ("no other way into it", len(re.findall(r"= travel\(player", main)) == 1)):
    print("ok   " if ok else "FAIL ", what); bad += not ok
with tempfile.TemporaryDirectory() as t:
    open(t + "/JobTravel.lua", "w", encoding="utf-8").write(luau.convert(read("src/server/JobTravel.lua"), "JobTravel")[0])
    open(t + "/go.lua", "w", encoding="utf-8").write(r'''
arg[0] = arg[2] .. "/tools/ui_pack/preview.lua"
local R = dofile(arg[2] .. "/tools/ui_pack/roblox.lua")
dofile(arg[2] .. "/tools/jobs/cframe.lua")
local bad = 0
local function check(ok, what) print((ok and "ok    " or "FAIL  ") .. what) if not ok then bad = bad + 1 end end
local now = 1000
os.clock = function() return now end
local V = Vector3.new
local started, spawned, kerbY, walls, cars = {}, {}, 0, function() return false end, {}
local mods = {
	Config = { Jobs = {} }, JobRules = { byId = function(_, id) return ({ cafe = 1, police = 1 })[id] and { id = id } end }, RobData = { Jump = { atm3 = { V(100, 10, 300), V(0, 0, -1) } } },
	TravelSpots = { list = function() return { { look = true, cf = CFrame.new(1, 10, 1) }, { cf = CFrame.new(5000, 10, 0) } } end },
	PlayerData = { get = function() return { Selected = "ae86", Owned = { ae86 = true } } end },
	Jobs = { start = function(p, id) started[#started + 1] = id return { ok = true, base = true } end },
	Work = { base = function(id) return id == "cafe" and CFrame.new(0, 14, 0) or nil end },
}
require = function(x) return mods[x.Name] or mods[x] end
local node = setmetatable({}, { __index = function(s, k) if k == "WaitForChild" then return function(_, n) return n == "Shared" and s or { Name = n } end end end })
script = { Parent = node }
local gone = R.signal()
game = { GetService = function(_, n) return n == "Players" and { PlayerRemoving = gone } or node end }
OverlapParams = { new = function() return {} end } RaycastParams = { new = function() return {} end }
workspace = { FindFirstChild = function() return { GetChildren = function() return cars end } end,
	Raycast = function(_, from) local x = from.X return { Position = V(x, x > 106 and 10.6 or 10, from.Z), Normal = V(0, 1, 0) } end, -- (the kerb stands at x = 106)
	GetPartBoundsInBox = function(_, cf) return walls(cf.Position) and { 1 } or {} end }
warn = function(...) print("WARN", ...) end
task = { spawn = function(f, ...) f(...) end, wait = function() now = now + 0.2 end }
local J = dofile(arg[1] .. "/JobTravel.lua")
local attr = {}
local p = { Parent = true, Character = { PrimaryPart = { Position = V(0, 0, 0) } }, GetAttribute = function(_, k) return attr[k] end }
local mine
J.init({ isBusy = function() return attr.busy end, onCarJob = function() return false end, getCar = function() return mine end, track = { once = function() end }, spawnCar = function(_, id, o) spawned[#spawned + 1] = o.at end })
for _, k in ipairs({ "Lockup", "Loot", "Rope", "InBlackout", "InTrolley", "busy" }) do attr = { [k] = true } check(not J.take(p, "cafe").ok and #started == 0, "refused: " .. k) end
attr = { Wanted = 2 } check(not J.take(p, "cafe").ok, "refused: wanted")
attr = {} check(not J.take(p, "nothing").ok, "refused: no such job")
local r = J.take(p, "cafe")
check(r.ok and r.foot and r.base and started[1] == "cafe", "the cafe: he goes, on foot")
local at = spawned[1]
check(at and at.Position.X > 100 and at.Position.X < 103, "his car at the kerb, all of it on the road: x " .. tostring(at and at.Position.X))
check(not J.take(p, "police").ok, "again at once: refused")
now = now + 21
check(J.take(p, "police").ok and #spawned == 1, "after 20 s: the next one; a job with its own car brings no second car")
now = now + 21 cars = { { IsA = function() return true end, GetPivot = function() return CFrame.new(100, 10, 300) end } }
J.take(p, "cafe")
check(spawned[2] and math.abs(spawned[2].Position.Z - 300) >= 24, "a car stands there: a piece further")
now = now + 21 walls = function() return true end
J.take(p, "cafe")
check(#spawned == 2, "walls everywhere: no car at all")
os.exit(bad == 0 and 0 or 1)
''')
    r = subprocess.run(["lua", t + "/go.lua", t, ROOT], capture_output=True, text=True, encoding="utf-8", errors="replace")
    print(r.stdout, r.stderr[-1500:]); bad += r.returncode != 0
print("ALL GOOD" if not bad else "FAILED"); sys.exit(bad)
