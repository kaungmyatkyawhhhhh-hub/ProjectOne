"""server_start_test.py (31 Dec 2026): the whole src/server/Main.server.lua on a fake clock, its systems are stand-ins: does a save load when
the market or the map breaks at the start, is a refused NEXT given back once, do cut-ups go through ctx.note; and shared/Who, GGFest.
  python tools/server_start_test.py [--server DIR]      (DIR = an older copy of src/server: its bugs should FAIL)"""
import glob, os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(HERE, "ui_pack"))
import luau
SERVER = sys.argv[sys.argv.index("--server") + 1] if "--server" in sys.argv else ROOT + "/src/server"
TEST = r'''
local DIR = arg[1]
local R = dofile(arg[2])
local bad, say = 0, print
game.BindToClose = function() end
local function check(ok, what) if not ok then bad = bad + 1 end say((ok and "ok    " or "FAIL  ") .. what) end
local function read(name) local f = assert(io.open(DIR .. "/" .. name .. ".lua"), "no " .. name) local t = f:read("a") f:close() return t end
local REAL = { Config = 1, ConfigFeel = 1, ConfigSounds = 1, ExhaustRB26 = 1, Cars = 1, CarMeta = 1, HourCap = 1, Who = 1, Money = 1 }
local make = Instance.new
Instance.new = function(c, p) local o = make(c, p) if c:find("Remote") then o.p._loose = true o.p.OnServerEvent = R.signal() o.p.FireClient = function() end o.p.FireAllClients = function() end end return o end
R.services.RunService.IsServer = function() return true end

-- one start of the server. broken = the system whose start is an error. Gives back what the test looks at
local function start(broken)
	local S = { loads = {}, notes = {}, warned = {}, printed = "", rob = { jumps = 0, back = 0 } }
	script = { Parent = setmetatable({ WaitForChild = function(_, n) return n end, FindFirstChild = function(_, n) return n end }, { __index = function(_, n) return n end }) }
	local list = {}
	S.players = list
	R.services.Players = setmetatable({ GetPlayers = function() return { table.unpack(list) } end }, { __index = function(t, k) t[k] = R.signal() return t[k] end })
	local world = make("Folder")
	R.services.ReplicatedStorage = { WaitForChild = function(_, n) return n == "Shared" and setmetatable({ WaitForChild = function(_, m) return m end }, { __index = function(_, m) return m end }) or nil end, p = world.p }
	setmetatable(R.services.ReplicatedStorage, { __index = world })
	local mods = {}
	local function stub(name)
		return setmetatable({}, { __index = function(t, k)
			local f = function()
				if name == "CityBuilder" and k == "build" then local city = make("Folder") city.Name = "City" city.Parent = workspace S.city = city end
				if name == broken and (k == "start" or k == "build") then error(name .. " is broken") end
				return nil
			end
			rawset(t, k, f)
			return f
		end })
	end
	require = function(name)
		if mods[name] == nil then
			mods[name] = REAL[name] and assert(load(read(name), "@" .. name))() or stub(name)
		end
		return mods[name]
	end
	local C = require("Config")
	C.activeMap = function() return "Yangon" end
	C.Market.Enabled = true
	require("PlayerData").load = function(p) S.loads[p] = true end
	S.save = { Owned = {}, Loaded = true, Cash = 0 }
	require("PlayerData").get = function(p) return S.loads[p] and S.save or nil end
	require("PlayerData").addCash = function(_, _, n) S.cash = n end
	require("CityLayout").buildGraph = function() return { lanes = {} } end
	require("CarStats").tunedSpec = function() return { TopSpeed = 200 } end
	require("Store").earnMult = function() return 1 end
	require("Goals").note = function(_, what) S.notes[#S.notes + 1] = what end
	require("Goals").init = function(ctx) S.ctx = ctx end
	-- (a listener in the chain, as Guide, Offers and Round are)
	require("Guide").init = function(ctx) local note = ctx.note ctx.note = function(p, what, n) note(p, what, n) S.heard = S.heard or {} S.heard[what] = true end end
	local rob = require("Rob") -- (Rob.jump's own rules: money_holes t11)
	rob.jump = function() if S.rob.taken then return nil end S.rob.jumps = S.rob.jumps + 1 S.rob.taken = true return { Vector3.new(5, 0, 5), Vector3.new(0, 0, 1) } end
	rob.jumpBack = function() S.rob.back = S.rob.back + 1 S.rob.taken = nil end
	warn = function(...) S.warned[#S.warned + 1] = table.concat({ ... }, " ") end
	print = function(...) S.printed = S.printed .. table.concat({ ... }, " ") .. "\n" end
	local main = assert(load(read("Main.server"), "@Main.server"))
	local ok, why = true, nil
	local co = coroutine.create(function() local a, b = xpcall(main, debug.traceback) ok, why = a, b end)
	coroutine.resume(co)
	S.ok, S.why = ok, why
	function S.join(name)
		local attr, sig = {}, {}
		local p = { UserId = 5, DisplayName = name, Name = name, Parent = world }
		function p:GetAttribute(k) return attr[k] end
		function p:SetAttribute(k, v) attr[k] = v if sig[k] then sig[k]:Fire() end end
		function p:GetAttributeChangedSignal(k) sig[k] = sig[k] or R.signal() return sig[k] end
		p.RequestStreamAroundAsync = function() if S.stream then S.stream(p) end end
		list[#list + 1] = p
		R.services.Players.PlayerAdded:Fire(p)
		return p
	end
	S.remotes = world:FindFirstChild("Remotes")
	return S
end

for _, broken in ipairs({ "nothing", "Market", "CityBuilder" }) do
	local S = start(broken)
	local p = S.join("Kid")
	check(S.ok and S.loads[p] == true, broken .. " broken: a player's save loads" .. (S.ok and "" or "  [" .. tostring(S.why):sub(1, 90) .. "]"))
	local said = 0
	for _, w in ipairs(S.warned) do if w:find("failed") then said = said + 1 end end
	check(said == (broken == "nothing" and 0 or 1), broken .. " broken: " .. (broken == "nothing" and "no system reports an error  " or "it says so once  ") .. table.concat(S.warned, " | "):sub(1, 120))
	if broken == "CityBuilder" then check(S.city and S.city:GetAttribute("Ready") == true, "the map broke half way: the players' games don't wait for the rest of it") end
	if S.city then S.city.Parent = nil end
	if S.ok then check(S.printed:find("server start: .-Market .-City .-StreamAhead .-Goals .-Bank .-Guns") ~= nil, broken .. " broken: every system after it started, in the old order") end
end

-- NEXT on the pay card, through the real FastTravel
local S = start("nothing")
if S.ok then
	local p = S.join("Kid")
	local go = S.remotes:FindFirstChild("FastTravel").OnServerInvoke
	local r = go(p, "rob:bank")
	check(not r.ok and r.message == "Get in your car first" and S.rob.back == 1, "NEXT without a car: refused, and given back")
	local car = make("Model")
	car.p.PrimaryPart = { Position = Vector3.new(0, 0, 0), AssemblyLinearVelocity = Vector3.new(200, 0, 0) }
	car.p.GetPivot = function() return { Position = Vector3.new(900, 0, 0) } end
	car:SetAttribute("CarId", "kio_ev6")
	car.Parent = workspace:FindFirstChild("PlayerCars")
	-- (the session's car: Main.server gives it out through ctx.getCar only, so it is put in where the spawner puts it)
	local i, n, sessions = 1, nil, nil
	repeat n, sessions = debug.getupvalue(S.ctx.getCar, i) i = i + 1 until not n or n == "getSession"
	sessions(p).car = car
	local again
	S.stream = function() S.stream = nil again = go(p, "rob:atm1") end -- (a second tap while the streets of the first come)
	r = go(p, "rob:bank")
	check(r.ok and r.inCar and S.rob.back == 1, "NEXT in the car: he goes, nothing is given back")
	check(again and not again.ok and S.rob.jumps == 2 and S.rob.taken == true, "a second tap meanwhile: refused, and it doesn't free the first one's trip")
	S.rob.taken = nil
	S.stream = function() p.Character = make("Model") end
	r = go(p, "rob:bank")
	check(not r.ok and S.rob.back == 2, "he got out while the streets came: refused, and given back")
	p.Character = nil
	-- cut-ups: the same three notes, through the chain
	S.notes = {}
	R.now = R.now + 100
	S.remotes:FindFirstChild("CutUp").OnServerEvent:Fire(p, { closeness = 1 })
	check(table.concat(S.notes, " ") == "cuts combo", "a cut-up notes cuts and combo once each: " .. table.concat(S.notes, " "))
	check(S.heard and S.heard.cuts and S.heard.combo, "and a listener in the chain hears them")
	R.run(3)
	check(S.heard and S.heard.miles, "miles too")
end

---------------- Who: against the bodies it replaced
local Who = assert(load(read("Who"), "@Who"))()
local function oldFoot(player, seat)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 or (seat and hum.SeatPart) then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end
local wrong, n = 0, 0
for _, body in ipairs({ "none", "nohum", "noroot", "whole" }) do for _, health in ipairs({ 0, 100 }) do for _, seat in ipairs({ false, true }) do for _, car in ipairs({ "none", "noroot", "whole" }) do
	local root = { Position = "body" }
	local ch = body ~= "none" and { FindFirstChildOfClass = function() return body ~= "nohum" and { Health = health, SeatPart = seat or nil } or nil end, FindFirstChild = function() return body ~= "noroot" and root or nil end } or nil
	local p = { Character = ch }
	local c = car ~= "none" and { PrimaryPart = car == "whole" and { Position = "car" } or nil } or nil
	local at = (ch and body ~= "noroot") and "body" or (car == "whole" and "car" or nil)
	n = n + 1
	if Who.foot(p) ~= oldFoot(p) or Who.walking(p) ~= oldFoot(p, true) or Who.at(p, function() return c end) ~= at then wrong = wrong + 1 end
end end end end
check(wrong == 0, "Who: " .. n .. " bodies, seats and cars, the same answers as the code before")

---------------- GG Fest: the man, not his parked car
local C = require("Config")
C.ggLive = function() return true end
local GG, notes = C.GGFest, {}
local function person(at, carAt)
	local p = make("Player")
	p.p.Name = "G" .. n n = n + 1
	local still = Vector3.new(0, 0, 0)
	p.p.Character = at and { FindFirstChild = function() return { Position = at, AssemblyLinearVelocity = still } end } or false
	return p, carAt and { PrimaryPart = { Position = carAt, AssemblyLinearVelocity = still } } or nil
end
local far = Vector3.new(GG.Hall.X + 50000, GG.Hall.Y, GG.Hall.Z)
local function visit(at, carAt)
	local p, car = person(at, carAt)
	notes = {}
	R.services.Players = setmetatable({ GetPlayers = function() return { p } end }, { __index = function(t, k) t[k] = R.signal() return t[k] end })
	local G = assert(load(read("GGFest"), "@GGFest"))()
	G.init({ playerCars = { FindFirstChild = function() return car end }, note = function(_, what) notes[what] = true end })
	return notes.ggarrive == true
end
check(visit(GG.Hall, far), "GG Fest: on foot in the hall, the car parked far away: he has arrived")
check(not visit(far, GG.Hall), "GG Fest: only his car stands there: he hasn't")
check(visit(nil, GG.Hall), "GG Fest: there in his car: he has arrived")
say(bad == 0 and "ALL GOOD" or bad .. " WRONG") os.exit(bad == 0 and 0 or 1)
'''
d = tempfile.mkdtemp()
try:
    for f in [ROOT + "/src/shared/" + n + ".lua" for n in "Config ConfigFeel ConfigSounds ExhaustRB26 Cars CarMeta HourCap Who Money".split()] + [SERVER + "/Main.server.lua", SERVER + "/GGFest.lua"]:
        n = os.path.basename(f)[:-4]
        open(d + "/" + n + ".lua", "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
    open(d + "/test.lua", "w", encoding="utf-8").write(TEST)
    lua = os.environ.get("LUA") or shutil.which("lua") or glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))[0]
    sys.exit(subprocess.call([lua, d + "/test.lua", d, ROOT + "/tools/ui_pack/roblox.lua"]))
finally:
    shutil.rmtree(d, True)
