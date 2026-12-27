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
	-- the real Jail.lua: the building in a few lines. S.at = where everybody stands, S.way = the way out he is at the end of
	local flat = { PointToObjectSpace = function(_, v) return v end, PointToWorldSpace = function(_, v) return v end }
	S.at = "cell"
	mods.PrisonData = { On = true, Cells = { 1, 2 }, standAt = function() return Vector3.new(0, 3, 0) end, Exits = { Vector3.new(0, 0, 900) }, CarsBy = {}, Frame = flat, Seconds = 90, StartSeconds = 300, StartDoor = 2, DoorAfter = 6, DoorAgain = 3,
		BailFrac = 0.1, BailMost = 5000, BreakoutStars = 2, SeenSeconds = 0.5, Model = "Prison", Truck = { Out = 10, Back = 20 }, Cable = { Seconds = 4, Reach = 9, Stand = Vector3.new(0, 3, 0) }, Grate = {},
		zone = function() return S.at end, wayOut = function() return S.way end, blocked = function() return false end, lit = function() return nil end,
		truck = function() return { riding = false, round = S.at == "truck" and 15 or 0, z = 0 } end, inTruck = function() return S.at == "truck" end }
	local names = { [900] = "the street" }
	for i, w in ipairs({ "drain", "gate", "truck", "cable" }) do mods.PrisonData.CarsBy[w] = { Vector3.new(0, 0, i) } names[i] = "outside: " .. w end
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
		if way ~= "time" and way ~= "bail" and S.prison ~= "nocar" then S.police.setWanted(p, 2, "breakout") end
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
		p.Character = nil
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
	check(p.Character and p:GetAttribute("Lockup"), p.Name .. ": arrested, on his feet in the cell")
	S.out(p, "truck")
	R.run(2)
	check(S.car(p) == S.saves[p].Selected and p:GetAttribute("Wanted") == 2, p.Name .. ": out again, in his own car with 2 stars")
end

---------------------------------------------------------------------
-- a new player breaks out, by every way
---------------------------------------------------------------------
for _, kind in ipairs({ "real", "new", "old" }) do
	for _, way in ipairs(kind == "real" and { "drain", "cable", "truck", "gate", "time" } or { "drain", "cable", "truck", "blackout", "time", "bail" }) do
		local S = server({ prison = kind })
		local p = S.join("New " .. way, fresh())
		local who = "new player, " .. way .. (kind == "old" and " (a prison that never calls onOut)" or kind == "real" and " (the real Jail.lua)" or "")
		check(p:GetAttribute("Guide") == 1, who .. ": the first drive would start")
		local t0 = R.now
		local r = S.side(p, "out")
		check(r.ok and r.go == "cell" and (p.how == "start" or kind == "real"), who .. ": goes to a cell, how = start")
		while not p.Character and R.now - t0 < 9 do R.run(0.1) end
		check(R.now - t0 <= 5, who .. ": on his feet " .. string.format("%.1f", R.now - t0) .. " s after the tap (5 at most)")
		check(p:GetAttribute("Guide") == nil and S.saves[p].Activities.guide == 1, who .. ": the first drive waits and stays saved")
		check(p:GetAttribute("RoundNew") and p:GetAttribute("Side") == "out" and not p:GetAttribute("Bail"), who .. ": no shop cards, no bail")
		R.run(5)
		S.out(p, way)
		R.run(12)
		local free = way == "time" or way == "bail"
		check(p:GetAttribute("PickCar") and not S.car(p) and p.Character, who .. ": outside on foot, he picks a car now")
		check(kind ~= "real" or way ~= "time" or p.moved, who .. ": the prison put him outside its walls")
		check((p:GetAttribute("Wanted") or 0) == (free and 0 or 2), who .. ": " .. (free and "no stars" or "2 stars"))
		S.claim(p, "toyoka_ae86")
		local id, at = S.car(p)
		check(id == "toyoka_ae86" and at == (kind == "real" and way == "time" and "the street" or "outside: " .. way) and not p:GetAttribute("PickCar"), who .. ": in the car he picked, outside that way out")
		R.run(2)
		require("Rob").onOpen(p)
		p:SetAttribute("Loot", 1500)
		p:SetAttribute("Loot", nil)
		S.ctx.note(p, "heists", 1)
		local steps, tries = S.steps(p)
		check(steps == "1 2 3 4 5 6" and tries == 1, who .. ": the funnel counts 1 to 6, got " .. steps)
		check(not p:GetAttribute("RoundNew"), who .. ": paid, no longer new")
		p:SetAttribute("Wanted", nil)
		rest(p, S)
		check(select(2, S.steps(p)) == 1, who .. ": an arrest is not a new start")
		check(S.saves[p].Activities.guide == 1, who .. ": the first drive is still saved")
	end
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
	check(S.steps(p) == "1", "police: one funnel step")

	p = S.join("New drive", fresh())
	r = S.side(p, "drive")
	check(r.ok and r.go == "drive" and p:GetAttribute("Guide") == 1 and require("FirstDrive").running(p), "new, just drive: the first drive as before")
	S.claim(p, "nisun_350z")
	check(S.car(p) == "nisun_350z" and not p:GetAttribute("PickCar") and not p:GetAttribute("RoundNew"), "new, just drive: picks, then drives")

	p = S.join("Old out", old("police"))
	check(p:GetAttribute("Officer"), "returning police: on the job from the save")
	r = S.side(p, "out")
	R.run(3)
	check(r.go == "cell" and not p:GetAttribute("Officer") and S.saves[p].Activities.jobs.xp.police == 700, "returning, break out: off the police job, the rank stays")
	S.out(p, "cable")
	R.run(3)
	check(S.car(p) == "nisun_gtr" and p:GetAttribute("Wanted") == 2 and not p:GetAttribute("PickCar"), "returning, break out: his own car, 2 stars, no pick")
	check(S.jobs.firstDrive(p, "nisun_gtr") == false, "returning, break out: the next car is not sent to a job's base")
	check(not p:GetAttribute("RoundNew"), "returning: not new")
	local s = S.saves[p]
	check(s.Goals.Done.mile1 and s.Goals.Streak.Day == 4 and s.Goals.Streak.Last == 77 and s.Rewards.Gifts == 3 and s.Activities.guide == 99 and s.Cash == 90000, "returning: goals, streak, gifts and cash untouched")
	p:SetAttribute("Wanted", nil)
	rest(p, S)

	p = S.join("Old police", old(nil))
	r = S.side(p, "police")
	R.run(2)
	check(r.go == "car" and select(3, S.car(p)) == "police" and p:GetAttribute("Officer") >= 2, "returning, police: his rank is back")

	-- in the game: police -> break out -> just drive, police -> just drive
	r = S.side(p, "out")
	R.run(3)
	check(r.go == "cell" and not S.car(p) and p.Character, "in the game: police to the prison")
	check(S.side(p, "police").ok == false, "in the cell nobody changes side")
	S.out(p, "drain")
	R.run(3)
	check(S.side(p, "police").ok == false, "with stars nobody changes side")
	p:SetAttribute("Wanted", nil)
	p:SetAttribute("Loot", 900)
	check(S.side(p, "police").ok == false, "with a bag nobody changes side")
	p:SetAttribute("Loot", nil)
	p.busy = true
	check(S.side(p, "out").ok == false, "in the middle of a race nobody changes side")
	p.busy = nil
	R.run(1)
	r = S.side(p, "police")
	R.run(2)
	check(r.ok and select(3, S.car(p)) == "police", "in the game: robber to police")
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
-- leaving in the middle, a prison that isn't there or forgets things, the switch off
---------------------------------------------------------------------
do
	local S = server({})
	for _, when in ipairs({ 0.2, 2, 5 }) do
		local p = S.join("Leaver " .. when, fresh())
		task.spawn(function() S.remotes.RoundCall.OnServerInvoke(p, "out") end)
		R.run(when)
		if when == 5 then S.out(p, "drain") R.run(0.2) end
		S.leave(p)
		R.run(20)
		check(not S.cars[p] and S.saves[p].Claimed == false and S.saves[p].Activities.guide == 1, "leaves " .. when .. " s after the tap: the save starts fresh next time")
	end
	S = server({ prison = "none" })
	local p = S.join("No prison", fresh())
	local r = S.side(p, "out")
	check(r.ok and r.go == "drive" and p:GetAttribute("Guide") == 1 and p:GetAttribute("Side") == "drive", "no prison in the place: the old start")
	S = server({ prison = "nocar" })
	p = S.join("Forgotten", old(nil))
	S.side(p, "out")
	R.run(3)
	S.out(p, "drain")
	R.run(12)
	check(S.car(p) == "nisun_gtr" and p:GetAttribute("Wanted") == 2, "a prison that brings no car and no stars: they come anyway")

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
for i, w in ipairs(warned) do if not w:find("no cell for No prison") then check(false, "a warning: " .. w) end end
print(string.format("server: %d checks, %d wrong", checks, bad))
os.exit(bad == 0 and 0 or 1)
