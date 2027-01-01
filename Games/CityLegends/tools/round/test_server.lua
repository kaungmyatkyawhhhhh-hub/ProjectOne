-- test_server.lua: the start of a visit on a fake clock, see test_round.py. The real Round, Guide, Jobs, Track, FirstDrive and JobRules;
-- stand-ins for the prison (Jail; "real" = the real Jail.lua, only its building is made up), the police, the save and Main.server's spawnFor. arg: 1 = folder of converted files, 2 = roblox.lua
local DIR = arg[1]
local R = dofile(arg[2])
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end return ok end
local warned = {}
warn = function(...) warned[#warned + 1] = table.concat({ ... }, " ") end

local list, logs = {}, {}
local Players -- (a server's own: the loops of the one before see nobody)
R.services.TeleportService = {}
R.services.Teams = {}
BrickColor = BrickColor or { new = function(n) return n end }
local make = Instance.new
Instance.new = function(class) return class == "Team" and {} or make(class) end
local guid = 0
R.services.HttpService = { GenerateGUID = function() guid = guid + 1 return "try" .. guid end }
R.services.RunService.IsServer = function() return true end
R.services.AnalyticsService = {
	LogFunnelStepEvent = function(_, p, funnel, id, n, name, f) table.insert(logs, { p = p, funnel = funnel, id = id, n = n, name = name, f = f }) end,
	LogOnboardingFunnelStepEvent = function(_, p, n, name) table.insert(logs, { p = p, funnel = "Onboarding", n = n, name = name }) end,
	LogCustomEvent = function() end, LogEconomyEvent = function() end,
}
Enum.AnalyticsCustomFieldKeys = { CustomField01 = { Name = "CustomField01" }, CustomField02 = { Name = "CustomField02" }, CustomField03 = { Name = "CustomField03" } }

local function player(name)
	local p = { Name = name, DisplayName = name, UserId = #name * 7 + 1, Parent = Players, attr = {}, sig = {} }
	function p:GetAttribute(k) return self.attr[k] end
	function p:SetAttribute(k, v) if self.attr[k] == v then return end self.attr[k] = v if self.sig[k] then self.sig[k]:Fire() end end
	function p:GetAttributeChangedSignal(k) self.sig[k] = self.sig[k] or R.signal() return self.sig[k] end
	function p:FindFirstChild() return nil end
	function p:GetNetworkPing() return 0.05 end
	function p:RequestStreamAroundAsync() end
	function p:GetJoinData() return {} end
	return p
end
local function body(at) return { FindFirstChild = function(_, n) return n == "HumanoidRootPart" and { Position = at } or nil end } end

-- one server: fresh modules every time. o = { on = the switch, prison = "real" | "new" | "old" (never calls onOut) | "none" | "nocar" }
local function server(o)
	list, logs = {}, {}
	local here = list
	Players = { PlayerAdded = R.signal(), PlayerRemoving = R.signal(), GetPlayers = function() return { table.unpack(here) } end }
	R.services.Players = Players
	local S = { prison = o.prison or "new", saves = {}, cars = {}, remotes = {}, notes = {}, wanted = {}, spawnAt = {}, spawns = {} }
	local mods = {}
	local ctx = { playerCars = { GetChildren = function() return {} end } }
	S.ctx = ctx
	mods.PlayerData = { get = function(p) return S.saves[p] end, addCash = function(p, n) S.saves[p].Cash = S.saves[p].Cash + n end, saveSoon = function() end, save = function() end }
	mods.JobBases = { police = { "the police garage" }, taxi = { "the taxi rank" } }
	mods.ActivityData = { dispatch = {}, dropPoints = { { name = "A", pos = Vector3.new(35546, 36, 26000) }, { name = "B", pos = Vector3.new(33000, 36, 27792) }, { name = "C", pos = Vector3.new(38000, 36, 29000) } } }
	mods.OnFoot = { standUp = function() end }
	mods.Rob = {}
	mods.Store = {}
	local Jail = {}
	mods.Jail = S.prison ~= "real" and Jail or nil
	mods.Doing = { set = function() end, init = function() end }
	mods.Work = { base = function() return nil end, onDuty = function() return false end, init = function() end } -- (1 Jan 2027: tools/jobs tests the real one)
	-- the real Jail.lua: the building in a few lines. S.at = where everybody stands, S.way = the way out he is at the end of
	local flat = { PointToObjectSpace = function(_, v) return v end, PointToWorldSpace = function(_, v) return v end }
	S.at = "cell"
	mods.PrisonData = { On = true, Cells = { 1, 2 }, standAt = function() return Vector3.new(0, 3, 0) end, Exits = { Vector3.new(0, 0, 900) }, CarsBy = {}, Frame = flat, Seconds = 90, StartSeconds = 120, StartDoor = 2, DoorAfter = 6, DoorAgain = 3,
		BailFrac = 0.1, BailMost = 5000, BreakoutStars = 1, SeenSeconds = 0.5, Model = "Prison", Truck = { Out = 10, Gone = 20 }, Cable = { Seconds = 4, Reach = 9, Stand = Vector3.new(0, 3, 0) }, Grate = {},
		zone = function() return S.at end, wayOut = function() return S.way end, blocked = function() return false end, lit = function() return nil end,
		truck = function() return { riding = false, round = S.at == "truck" and 15 or 0, z = 0 } end, inTruck = function() return S.at == "truck" end }
	local names = { [900] = "the street" }
	for i, w in ipairs({ "drain", "gate", "truck", "cable" }) do mods.PrisonData.CarsBy[w] = { Vector3.new(0, 0, i) } names[i] = "outside: " .. w end
	mods.Punch = {}
	mods.OnFoot.standUp = function(p, at)
		task.wait(1)
		if not p.Parent then return end
		p.Character = body(at)
		p.Character.PivotTo = function() p.moved = true end
	end
	function Jail.freeSpot(l) return l[1] end
	function Jail.lock(p, how)
		if S.prison == "none" or p:GetAttribute("Lockup") then return end
		p.how = how
		if how ~= "start" then p:SetAttribute("Bail", 500) end
		p:SetAttribute("Lockup", workspace:GetServerTimeNow() + 90)
		task.wait(how == "start" and 0.5 or 1.5)
		if not p.Parent then return end
		ctx.despawn(p)
		task.wait(1) -- (the cell streams in)
		p.Character = body(Vector3.new(35546, 36, 27792))
	end
	local function letOut(p, way)
		p:SetAttribute("Bail", nil)
		p:SetAttribute("Lockup", nil)
		if S.prison ~= "nocar" then
			ctx.setSpawnAt(p, "outside: " .. way)
			ctx.spawnCar(p, S.saves[p].Selected)
		end
		if S.prison ~= "old" and Jail.onOut then Jail.onOut(p, way) end
	end
	function S.out(p, way)
		if S.prison ~= "real" then task.spawn(letOut, p, way) return end
		if way == "bail" then require("Jail").bail(p) return end
		if way == "time" then R.run(301) return end
		if way == "cable" then
			S.at = "roof"
			check(require("Jail").call(p, "cable").ok, p.Name .. ": the cable's handle")
			R.run(4.2)
		else
			S.at, S.way = way == "truck" and "truck" or "out", way
			R.run(0.3)
		end
		S.at, S.way = "cell", nil
	end
	S.police = {
		setWanted = function(p, n) if p:GetAttribute("Officer") then return end p:SetAttribute("Wanted", n > 0 and n or nil) end,
		getWanted = function(p) return p:GetAttribute("Wanted") or 0 end,
	}
	function require(name)
		if mods[name] ~= nil then return mods[name] end
		local f = assert(io.open(DIR .. "/" .. name .. ".lua"), "no " .. tostring(name))
		local text = f:read("a")
		f:close()
		mods[name] = assert(load(text, "@" .. name .. ".lua"))()
		return mods[name]
	end
	local Config = require("Config")
	Config.activeMap = function() return "Yangon" end
	Config.SideStart = o.on ~= false
	ctx.remote = function(_, name) S.remotes[name] = S.remotes[name] or { OnServerEvent = R.signal(), FireClient = function() end } return S.remotes[name] end
	ctx.getCar = function(p) return S.cars[p] end
	ctx.despawn = function(p) S.cars[p] = nil end
	ctx.setSpawnAt = function(p, at) S.spawnAt[p] = type(at) == "string" and at or names[at.Z] end
	ctx.isBusy = function(p) return p.busy == true end
	ctx.onCarJob = function() return false end
	ctx.note = function(p, what) S.notes[#S.notes + 1] = what end
	-- (Main.server's spawnFor: the same guards in the same order; test_round.py looks that they are there)
	ctx.spawnCar = function(p, id, opts)
		local save = S.saves[p]
		if not save or not (save.Owned[id] or (opts and opts.stolen)) or p:GetAttribute("Lockup") then return end
		if ctx.holdCar and ctx.holdCar(p, opts) then return end
		if not (opts and opts.stolen) then save.Selected = id end
		local at = opts and opts.at or S.spawnAt[p] or "the street"
		S.spawnAt[p] = nil
		ctx.despawn(p)
		if not (opts and opts.wait) then p.Character = nil end
		task.wait(0.4)
		if not p.Parent or p:GetAttribute("Lockup") then return end
		local attr = { CarId = id, JobCar = opts and opts.job }
		S.cars[p] = { at = at, PrimaryPart = { Position = Vector3.new(35546, 36, 27792), AssemblyLinearVelocity = Vector3.new(), FindFirstChild = function() return { FindFirstChild = function() return { Text = "" } end, Destroy = function() end } end }, GetAttribute = function(_, k) return attr[k] end }
		S.spawns[#S.spawns + 1] = id
	end
	ctx.track = require("Track")
	require("Guide").init(ctx)
	ctx.track.init(ctx)
	if S.prison == "real" then
		Config.BigPrison = true
		Config.mapRoot = function() return { FindFirstChild = function() return { FindFirstChild = function() return {} end } end } end
		require("Jail").init(ctx, S.police, { FireClient = function(_, _, e) S.told = e end })
	end
	S.jobs = require("Jobs")
	-- (the kiosk and the prompts are parts in the world: not here)
	local make = Instance.new
	Instance.new = function() return setmetatable({}, { __index = function(t, k) return k == "Triggered" and { Connect = function() end } or function() return t end end }) end
	local keepCF, keepWs = CFrame, rawget(workspace.p, "_loose")
	CFrame = setmetatable({}, { __index = function() return function() return setmetatable({}, { __mul = function(a) return a end, __index = { Position = Vector3.new() } }) end end })
	local okJ, whyJ = pcall(S.jobs.init, ctx)
	Instance.new, CFrame = make, keepCF
	check(okJ, "Jobs starts: " .. tostring(whyJ))
	require("Round").init(ctx, S.police)
	S.Config = Config
	function S.join(name, save)
		local p = player(name)
		save.Loaded, save.Cash, save.Level, save.Activities = true, save.Cash or 5000, save.Level or 1, save.Activities or {}
		S.saves[p] = save
		list[#list + 1] = p
		Players.PlayerAdded:Fire(p)
		R.run(1)
		return p
	end
	function S.leave(p)
		p.Parent = nil
		table.remove(list, table.find(list, p))
		S.cars[p] = nil
		Players.PlayerRemoving:Fire(p)
	end
	function S.side(p, side)
		local r
		task.spawn(function() r = S.remotes.RoundCall.OnServerInvoke(p, side) end)
		local t = 0
		while r == nil and t < 5 do R.run(0.1) t = t + 0.1 end
		return r or {}
	end
	function S.job(p, what, x) R.run(0.3) return S.remotes.JobCall.OnServerInvoke(p, what, x) end
	function S.drive(p) task.spawn(function() local id = S.saves[p].Selected if not S.jobs.firstDrive(p, id) then ctx.spawnCar(p, id) end end) R.run(1) end -- (SpawnCar)
	function S.claim(p, id) local s = S.saves[p] s.Owned, s.Selected, s.Claimed = { [id] = true }, id, true p:SetAttribute("PickCar", nil) S.drive(p) end -- (ClaimStarter, then DRIVE)
	function S.car(p) return S.cars[p] and S.cars[p]:GetAttribute("CarId"), S.cars[p] and S.cars[p].at, S.cars[p] and S.cars[p]:GetAttribute("JobCar") end
	function S.steps(p) R.run(2.5) local o, tries = {}, {} for _, l in ipairs(logs) do if l.p == p and l.funnel == "Round" then o[#o + 1] = l.n tries[l.id] = true end end local n = 0 for _ in pairs(tries) do n = n + 1 end return table.concat(o, " "), n end
	return S
end
local function fresh() return { Claimed = false, Owned = { nisun_350z = true }, Selected = "nisun_350z" } end
local function old(job) return { Claimed = true, Owned = { nisun_gtr = true }, Selected = "nisun_gtr", Cash = 90000, Level = 12, Goals = { Done = { mile1 = true }, Streak = { Day = 4, Last = 77 } }, Rewards = { Gifts = 3 }, Activities = { guide = 99, jobs = { cur = job, xp = { police = 700, taxi = 40 } } } } end
local function rest(p, S) -- arrested, and out again
	task.spawn(require("Jail").lock, p)
	R.run(4)
	check(p.Character and p:GetAttribute("Lockup") and p.Team.Name == "Prisoners", p.Name .. ": arrested, a prisoner on his feet in the cell")
	S.out(p, "truck")
	R.run(2)
	check(S.car(p) == S.saves[p].Selected and not p:GetAttribute("Wanted") and p.Team.Name == (p:GetAttribute("Criminal") and "Criminals" or "Civilians"), p.Name .. ": out again, in his own car")
end

---------------------------------------------------------------------
-- a new civilian robs, is caught and gets out, by every way: civilian, criminal, prisoner, civilian
---------------------------------------------------------------------
for _, kind in ipairs({ "real", "new", "old" }) do
	for _, way in ipairs(kind == "real" and { "drain", "cable", "truck", "gate", "time" } or { "drain", "cable", "truck", "blackout", "time", "bail" }) do
		local S = server({ prison = kind })
		local p = S.join("New " .. way, fresh())
		local who = "new civilian, " .. way .. (kind == "old" and " (a prison that never calls onOut)" or kind == "real" and " (the real Jail.lua)" or "")
		check(p.Team.Name == "Civilians", who .. ": a civilian before he picks")
		local r = S.side(p, "drive")
		check(r.ok and r.go == "drive" and p:GetAttribute("Guide") == 1, who .. ": the first drive starts")
		S.claim(p, "toyoka_ae86")
		R.run(1)
		require("Rob").onOpen(p)
		p:SetAttribute("Wanted", 2)
		p:SetAttribute("Loot", 1500)
		check(p.Team.Name == "Criminals", who .. ": a robbery makes him a criminal")
		check(S.side(p, "police").ok == false, who .. ": no hiding with the police now")
		R.run(2)
		p:SetAttribute("Loot", nil)
		p:SetAttribute("Wanted", nil) -- (Police.bust)
		local t0 = R.now
		task.spawn(require("Jail").lock, p)
		while not p.Character and R.now - t0 < 9 do R.run(0.1) end
		check(R.now - t0 <= 5 and p.Team.Name == "Prisoners", who .. ": a prisoner on his feet " .. string.format("%.1f", R.now - t0) .. " s after the arrest (5 at most)")
		check(not S.car(p), who .. ": his car does not wait inside")
		R.run(10)
		if way == "time" and kind == "real" then R.run(90) else S.out(p, way) end
		R.run(12)
		-- (owner, 1 Jan 2027) who broke out stays a criminal; time served or bail = a civilian
		local still = kind ~= "old" and way ~= "time" and way ~= "bail"
		check(p.Team.Name == (still and "Criminals" or "Civilians") and not p:GetAttribute("Wanted"), who .. ": out = " .. (still and "still a criminal" or "a civilian") .. ", no stars")
		local id, at = S.car(p)
		check(id == "toyoka_ae86" and at == (kind == "real" and (way == "time" or way == "bail") and "the street" or "outside: " .. way), who .. ": his car waits outside that way out, got " .. tostring(at))
		S.ctx.note(p, "heists", 1)
		local steps, tries = S.steps(p)
		check(steps == "1" and tries == 1, who .. ": the funnel only counts his choice, got " .. steps)
		rest(p, S)
		check(select(2, S.steps(p)) == 1, who .. ": an arrest is not a new start")
	end
end

---------------------------------------------------------------------
-- the very first visit: a cell, out, his first car, the first robbery
---------------------------------------------------------------------
for _, kind in ipairs({ "real", "new", "old", "nocar" }) do
	for _, way in ipairs(kind == "real" and { "cable", "drain", "gate", "truck", "time" } or { "cable", "time" }) do
		local S = server({ prison = kind })
		local p = S.join("First " .. way, fresh())
		local who = "first visit, " .. way .. " (" .. kind .. ")"
		local t0 = R.now
		local r = S.side(p, "first")
		check(r.ok and r.go == "cell" and not p:GetAttribute("Guide") and p:GetAttribute("RoundNew"), who .. ": straight to the cell, the first drive waits")
		while not p.Character and R.now - t0 < 9 do R.run(0.1) end
		check(R.now - t0 <= 3 and p.Team.Name == "Prisoners" and p:GetAttribute("Bail") == nil, who .. string.format(": on his feet in the cell %.1f s after the tap, no bail", R.now - t0))
		check(S.side(p, "first").ok == false and S.side(p, "drive").ok == false and S.side(p, "police").ok == false, who .. ": in there no other choice")
		if kind == "real" then check(p:GetAttribute("JailFirst") == true, who .. ": one way is shown") end
		R.run(3)
		if way == "time" and kind == "real" then
			R.run(105) check(p:GetAttribute("Lockup"), who .. ": he has nearly two minutes") R.run(15)
		else
			S.out(p, way)
		end
		R.run(12)
		check(not p:GetAttribute("Lockup") and not p:GetAttribute("Wanted") and p.Team.Name == "Civilians" and not p:GetAttribute("JailFirst"), who .. ": free, nobody hunts him")
		check(p:GetAttribute("PickCar") and not S.car(p), who .. ": outside he picks his first car")
		S.claim(p, "toyoka_ae86")
		R.run(3)
		check(S.car(p) == "toyoka_ae86", who .. ": and sits in it")
		require("Rob").onOpen(p)
		S.ctx.note(p, "heists", 1)
		check(not p:GetAttribute("RoundNew"), who .. ": paid = no longer new")
		local steps, tries = S.steps(p)
		check(steps == "1 2 3 4 5 6" and tries == 1, who .. ": the funnel counts 1 to 6, got " .. steps)
		R.run(1)
		check(S.side(p, "first").ok == false, who .. ": the first visit is only once")
	end
end
do
	local S = server({ prison = "none" })
	local p = S.join("First, no prison", fresh())
	local n = #warned
	local r = S.side(p, "first")
	check(r.ok and r.go == "drive" and p:GetAttribute("Guide") == 1 and #warned == n + 1, "first visit without a prison: the old start, and a line in the log")
	table.remove(warned)
	p = S.join("Old, asks for the first visit", old(nil))
	check(S.side(p, "first").ok == false and not p:GetAttribute("Lockup"), "a returning player can't ask for the first visit")
	-- with police players on, who breaks out is looked for; not on a first visit
	S = server({ prison = "real" })
	local cop = S.join("Cop", old(nil))
	S.side(cop, "police")
	R.run(2)
	p = S.join("Hunted", old(nil))
	S.side(p, "drive")
	S.drive(p)
	task.spawn(require("Jail").lock, p)
	R.run(12)
	S.out(p, "cable")
	R.run(3)
	check(p:GetAttribute("Wanted") == 1 and p.Team.Name == "Criminals", "police on: who breaks out has a star, got " .. tostring(p:GetAttribute("Wanted")))
	p = S.join("First, police on", fresh())
	S.side(p, "first")
	R.run(6)
	S.out(p, "cable")
	R.run(3)
	check(not p:GetAttribute("Lockup") and not p:GetAttribute("Wanted") and p.Team.Name == "Civilians", "police on: a first visit is free at once all the same")
end

---------------------------------------------------------------------
-- a police player does something bad (the real Police.lua)
---------------------------------------------------------------------
do
	local S = server({})
	local P = require("Police")
	local said = {}
	local remote = S.ctx.remote
	S.ctx.remote = function(kind, name) if name == "PoliceEvent" then return { FireClient = function(_, _, m) said[#said + 1] = m.kind end, FireAllClients = function() end } end return remote(kind, name) end
	S.ctx.jobs = S.jobs
	P.init(S.ctx)
	local p = S.join("Bad cop", old("police"))
	S.side(p, "police")
	R.run(3)
	check(p.Team.Name == "Police", "on duty: the police")
	P.setWanted(p, 2, "atm")
	check(not p:GetAttribute("Wanted"), "police: no stars while he does his job")
	check(P.mayRob(p) == false and P.mayRob(p) == false and said[1] == "norob" and #said == 1 and p:GetAttribute("Officer"), "police: the first try only warns him, once")
	R.run(30)
	check(P.mayRob(p) == false and #said == 2 and p:GetAttribute("Officer"), "police: half a minute later it is a first try again")
	R.run(3)
	check(P.mayRob(p) == true and said[3] == "turned" and not p:GetAttribute("Officer") and p.Team.Name == "Civilians", "police: he does it again = the job is gone")
	P.setWanted(p, 2, "atm")
	check(p.Team.Name == "Criminals" and P.mayRob(p), "...and he is a criminal like everybody")
	check(S.side(p, "police").ok == false, "...with no way back while they look for him")
	check(S.saves[p].Activities.jobs.xp.police >= 700, "...his police rank stays saved, got " .. tostring(S.saves[p].Activities.jobs.xp.police))
	local locked
	P.lock = function(x) locked = x end
	P.bust(p, nil, "shutter")
	R.run(0.2)
	check(locked == p and P.getWanted(p) == 0 and said[#said] == "busted", "the shutter: off to the prison without a police player")
end

---------------------------------------------------------------------
-- the other sides, new and returning
---------------------------------------------------------------------
do
	local S = server({})
	local p = S.join("New police", fresh())
	local r = S.side(p, "police")
	R.run(3)
	local id, at, job = S.car(p)
	check(r.ok and r.go == "car" and at == "the police garage" and job == "police" and p:GetAttribute("Officer"), "new police: in the patrol car at the base")
	check(p:GetAttribute("Guide") == nil and not p:GetAttribute("PickCar") and p:GetAttribute("RoundNew"), "new police: no first drive, no car pick on top")
	local st = S.job(p, "state")
	check(st.task and st.task.kind == "patrol", "new police: a patrol point at once, alone on the server")
	S.cars[p].PrimaryPart.Position = st.task.pos
	R.run(120)
	local cash = S.saves[p].Cash
	local a = S.job(p, "arrive")
	check(a.ok and a.cash > 0 and S.saves[p].Cash > cash and not p:GetAttribute("RoundNew"), "new police: the patrol check pays")
	check(S.job(p, "quit").ok and p:GetAttribute("PickCar"), "new police quits: now he picks his first car")
	S.claim(p, "toyoka_ae86")
	check(S.car(p) == "toyoka_ae86" and not p:GetAttribute("Officer"), "new police quits: in his own car")
	check(S.steps(p) == "1", "police: his choice is counted")

	p = S.join("New drive", fresh())
	r = S.side(p, "drive")
	check(r.ok and r.go == "drive" and p:GetAttribute("Guide") == 1 and require("FirstDrive").running(p), "new, just drive: the first drive as before")
	S.claim(p, "nisun_350z")
	check(S.car(p) == "nisun_350z" and not p:GetAttribute("PickCar") and not p:GetAttribute("RoundNew"), "new, just drive: picks, then drives")

	p = S.join("Old civilian", old("police"))
	check(p:GetAttribute("Officer"), "returning police: on the job from the save")
	r = S.side(p, "drive")
	R.run(1)
	S.drive(p)
	local s = S.saves[p]
	check(s.Goals.Done.mile1 and s.Goals.Streak.Day == 4 and s.Goals.Streak.Last == 77 and s.Rewards.Gifts == 3 and s.Activities.guide == 99 and s.Cash == 90000, "returning: goals, streak, gifts and cash untouched")
	check(not p:GetAttribute("RoundNew"), "returning: not new")

	p = S.join("Old police", old(nil))
	r = S.side(p, "police")
	R.run(2)
	check(r.go == "car" and select(3, S.car(p)) == "police" and p:GetAttribute("Officer") >= 2, "returning, police: his rank is back")

	-- in the game: police -> prison -> police -> civilian
	check(S.side(p, "out").ok == false, "nobody picks criminal")
	R.run(1)
	S.jobs.leave(p)
	task.spawn(require("Jail").lock, p)
	R.run(4)
	check(S.side(p, "police").ok == false, "in the cell nobody changes side")
	S.out(p, "drain")
	R.run(3)
	p:SetAttribute("Wanted", 2)
	check(S.side(p, "police").ok == false, "with stars nobody changes side")
	p:SetAttribute("Wanted", nil)
	p:SetAttribute("Loot", 900)
	check(S.side(p, "police").ok == false, "with a bag nobody changes side")
	p:SetAttribute("Loot", nil)
	p.busy = true
	check(S.side(p, "drive").ok == false, "in the middle of a race nobody changes side")
	p.busy = nil
	R.run(1)
	r = S.side(p, "police")
	R.run(2)
	check(r.ok and select(3, S.car(p)) == "police", "in the game: civilian to police")
	r = S.side(p, "drive")
	R.run(2)
	check(r.ok and not p:GetAttribute("Officer") and S.car(p) == "nisun_gtr", "in the game: just drive ends the police job, own car")
	R.run(1)
	check(S.side(p, 5).ok == false and S.side(p, "king").ok == false, "nonsense is refused")
	R.run(1)
	S.side(p, "drive")
	check(S.remotes.RoundCall.OnServerInvoke(p, "drive").ok == false, "two calls in a moment: the second waits")

	p = S.join("Old taxi", old("taxi"))
	r = S.side(p, "drive")
	S.drive(p)
	check(r.go == "drive" and select(2, S.car(p)) == "the taxi rank", "returning, just drive: the saved job starts at its base, as before")
end

---------------------------------------------------------------------
-- leaving in the middle, a prison that forgets the car, the switch off
---------------------------------------------------------------------
do
	local S = server({})
	for _, when in ipairs({ 0.2, 2, 5 }) do
		local p = S.join("Leaver " .. when, old(nil))
		task.spawn(function() require("Jail").lock(p) end)
		R.run(when)
		if when == 5 then S.out(p, "drain") R.run(0.2) end
		S.leave(p)
		R.run(20)
		check(not S.cars[p], "leaves " .. when .. " s after the arrest: nothing comes after him")
	end
	S = server({ prison = "nocar" })
	local p = S.join("Forgotten", old(nil))
	S.side(p, "drive")
	S.drive(p)
	task.spawn(require("Jail").lock, p)
	R.run(3)
	S.out(p, "drain")
	R.run(12)
	check(S.car(p) == "nisun_gtr" and not p:GetAttribute("Wanted"), "a prison that brings no car: it comes anyway")

	S = server({ on = false })
	p = S.join("Switch off", fresh())
	check(S.remotes.RoundCall == nil and S.ctx.holdCar == nil and require("Rob").onOpen == nil and require("Jail").onOut == nil, "switch off: nothing of it is there")
	check(p:GetAttribute("Guide") == 1, "switch off: the first drive as before")
	S.claim(p, "nisun_350z")
	check(S.car(p) == "nisun_350z", "switch off: pick, then drive")
	p = S.join("Switch off, police", old("police"))
	S.drive(p)
	check(select(2, S.car(p)) == "the police garage", "switch off: the saved job starts at its base")
	task.spawn(require("Jail").lock, p)
	R.run(3)
	S.out(p, "truck")
	R.run(2)
	check(S.car(p) == "nisun_gtr", "switch off: out of the prison as before")
end
for _, w in ipairs(warned) do check(false, "a warning: " .. w) end
print(string.format("server: %d checks, %d wrong", checks, bad))
os.exit(bad == 0 and 0 or 1)
