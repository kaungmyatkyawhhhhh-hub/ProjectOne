-- lune run test.luau <MachineClient> <MachineService> <folder with offline sources> <old|new>
-- Plays a new player's first reps against the real text of MachineClient (cut out of the file) and the real LiftMotion.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local roblox = require("@lune/roblox")
local client, server, S, which = process.args[1], process.args[2], process.args[3], process.args[4]
local HERE = process.args[5] or "."
local OLD = process.args[6] -- (new only) the MachineClient before the patch
local MC, MS = fs.readFile(client):gsub("\r\n", "\n"), fs.readFile(server):gsub("\r\n", "\n")
local failed = 0
local function check(name, ok, got) if not ok then failed += 1 end print((if ok then "PASS " else "FAIL ") .. name .. "  | " .. tostring(got)) end
local function cut(src, from, to)
	local a = assert(string.find(src, from, 1, true), "no text: " .. from)
	local _, b = string.find(src, to, a, true)
	return string.sub(src, a, assert(b, "no end: " .. to))
end

local function signal()
	local s = { list = {} }
	function s:Connect(f) table.insert(s.list, f) return { Disconnect = function() local i = table.find(s.list, f) if i then table.remove(s.list, i) end end } end
	function s:Fire(...) for _, f in table.clone(s.list) do f(...) end end
	return s
end
local function object(props)
	local attrs, changed, sigs = {}, {}, {}
	local o = props or {}
	function o:GetAttribute(k) return attrs[k] end
	function o:SetAttribute(k, v) if attrs[k] ~= v then attrs[k] = v if changed[k] then changed[k]:Fire() end end end
	function o:GetAttributeChangedSignal(k) changed[k] = changed[k] or signal() return changed[k] end
	function o:FindFirstChild(k) return rawget(o, k) end
	function o:FindFirstChildOfClass() return nil end
	function o:WaitForChild(k) return o[k] end
	function o:GetDescendants() return {} end
	function o:GetPropertyChangedSignal() return signal() end
	return o
end

local function world(opts)
	local w = { voices = {}, binds = {}, now = 100, sounds = {}, sent = {}, left = 0, big = 0 }
	local player = object({ UserId = 1, Character = object({ Head = object({ Parent = true }) }) })
	w.player = player
	local UIS = { InputBegan = signal(), InputEnded = signal(), JumpRequest = signal() }
	local binds = w.binds
	local CAS = {}
	function CAS:BindActionAtPriority(name, f, _, priority, ...) binds[name] = { f = f, p = priority, keys = { ... } } end
	function CAS:UnbindAction(name) binds[name] = nil end
	local Hb, Rs = signal(), signal()
	w.beats = Hb
	local held = {}
	w.camera = object({ FieldOfView = 70, GetChildren = function() return table.clone(held) end })
	rawset(w.camera, "add", function(k) table.insert(held, k) end)
	rawset(w.camera, "drop", function(k) local i = table.find(held, k) if i then table.remove(held, i) end end)
	local TS = {}
	function TS:GetValue(a, style, dir) return if tostring(dir):find("InOut") then (1 - math.cos(math.pi * a)) / 2 else math.sin(math.pi / 2 * a) end
	function TS:Create() return { Cancel = function() end, Play = function() end, Completed = signal() } end
	local Remotes = object({ MachineAction = { FireServer = function(_, a, ...) table.insert(w.sent, { a, ... }) if a == "Leave" then w.left += 1 end end } })
	local Shared, services = nil, nil
	local Audio = {}
	function Audio.PlayAt(n, _, o) table.insert(w.sounds, { n = n, o = o or {}, t = w.now }) end
	function Audio.Play2D(n, o) return Audio.PlayAt(n, nil, o) end
	local cache = {}
	local env
	local function load(path, name, script)
		local e = table.clone(env)
		e.script = script
		return luau.load(luau.compile(fs.readFile(path)), { debugName = name, environment = e, injectGlobals = true })()
	end
	local modules = {}
	local function mod(name, value) modules[name] = value return name end
	Shared = object({ LiftMotion = "LiftMotion", FirstLift = "FirstLift", Audio = "Audio", LiftView = "LiftView",
		Config = { Poses = "Poses", Machines = "Machines" }, VFX = { LiftIron = "LiftIron", LiftFX = "LiftFX" },
		PlateLook = "PlateLook", UI = { Theme = "Theme", PowerRing = "PowerRing", ActiveRep = "ActiveRep", RepFeel = "RepFeel", PRAttempt = "PRAttempt" } })
	local RS = object({ Shared = Shared, Remotes = Remotes })
	services = { SoundService = object({}), Debris = { AddItem = function() end }, Players = { LocalPlayer = player }, RunService = { Heartbeat = Hb, RenderStepped = Rs, IsStudio = function() return false end }, TweenService = TS,
		ContextActionService = CAS, ReplicatedStorage = RS, UserInputService = UIS }
	mod("Audio", Audio)
	mod("PlateLook", { Best = function() return { { lb = 45 }, { lb = 5 } } end })
	mod("LiftIron", { Slam = function() w.big += 1 end })
	mod("Theme", { ReducedMotion = function() return opts.calm == true end })
	mod("PowerRing", { Tap = function() return false end, TakeResult = function() end, Lockout = function() end })
	mod("ActiveRep", { Tap = function() end, Start = function() end })
	mod("RepFeel", { Tap = function() end, Rep = function() end })
	mod("PRAttempt", { Hook = function() return false end })
	env = table.clone(getfenv and {} or {})
	for k, v in { game = { GetService = function(_, n) return services[n] end }, Enum = roblox.Enum, Vector3 = roblox.Vector3, CFrame = roblox.CFrame,
		Color3 = roblox.Color3, workspace = object({ CurrentCamera = w.camera }), warn = print, print = print,
		TweenInfo = { new = function() return {} end }, math = math, table = table, string = string, pairs = pairs, ipairs = ipairs, type = type, tostring = tostring,
		tonumber = tonumber, assert = assert, error = error, pcall = pcall, setmetatable = setmetatable, select = select, next = next, rawget = rawget,
		os = { clock = function() return w.now end },
		task = { delay = function(t, f) table.insert(w.later, { w.now + t, f }) end, spawn = function(f) f() end },
		Instance = { new = function(c) local o = object({ ClassName = c }) o.Event = signal() o.Fire = function(_, ...) o.Event:Fire(...) end o.Destroy = function() end o.Play = function() table.insert(w.voices, o) end return o end }, NumberRange = roblox.NumberRange,
	} do env[k] = v end
	w.later = {}
	env.require = function(m)
		if modules[m] ~= nil then return modules[m] end
		if m == "LiftMotion" then
			modules[m] = load(S .. "/LiftMotion~241.luau", m, { Parent = { WaitForChild = function(_, _) return { WaitForChild = function() return "Poses" end } end } })
		elseif m == "FirstLift" then modules[m] = load(HERE .. "/FirstLift.luau", m)
		else error("require " .. tostring(m)) end
		return modules[m]
	end
	mod("Poses", { BenchPress = {}, BicepCurl = { contract = true }, Squat = {} })
	if opts.switch then player:SetAttribute("FirstMinute", true) end

	-- the machine and the game's own code round it
	local model = object({ Parent = true })
	model.Bar = object({ Parent = model })
	model:SetAttribute("MachineId", "M")
	if not opts.bare then model:SetAttribute("Loadout", "s:45") end
	local machine = { id = "M", pose = opts.pose or "BenchPress", trains = opts.trains, plateKind = "Bar", tiers = { { weight = 45 } }, staminaCost = 5 }
	w.model = model
	mod("Machines", { ById = { M = machine } })
	local feel = cut(MC, "local FEEL = {", "local STAMINA_SEGMENTS")
	feel = feel:gsub("local STAMINA_SEGMENTS$", "")
	local code = table.concat({
		"local env = ... local Shared, player, UserInputService, ContextActionService, TweenService, RunService, Remotes, UIBus, Players = env.Shared, env.player, env.UIS, env.CAS, env.TS, env.RunService, env.Remotes, env.UIBus, env.Players",
		"local ReplicatedStorage, Workspace = env.RS, workspace",
		"local Machines, Poses, Audio, Gains = require('Machines'), require('Poses'), require('Audio'), { Zones = { Slow = {} }, Pump = { Speed = 0.8 }, AutoRepGap = 1 }",
		"local Colors, POPUP, hud, bars = { Gold = 1 }, { tapStarts = {} }, { tapPop = function() end }, { metal = function() return true end, rep = {} }",
		"local MuscleRig, barShake, MuscleFlash = { Flash = function() end }, {}, nil",
		"local current, lastHandTap, handReps, lastTapPop, OnboardingCfg = nil, 0, 0, 0, {}",
		"local repState = {}",
		"local function setNote() end local function noteSituation() end local function isPumped() return false end local function setCritical() end local function staminaRatio() return 1 end",
		"local function registerTap() end local function refreshReps() end local function pump() end local function barOf(m) return m.Bar end local function liftTier() return 1 end",
		"local function refreshPump() end local function autoTrialOn() return false end local function outOfStamina() env.w.refused = (env.w.refused or 0) + 1 end",
		"local function gainPopup(_, text) env.w.popup = text end",
		"local function canAffordRep() return not env.opts.tired end local function pumpReady() return env.opts.pumpFull == true end local pumpAskedAt = -9",
		"local function requestLeave() Remotes.MachineAction:FireServer('Leave') end",
		feel,
		"FEEL.LoadTooHeavy = function() return env.opts.heavy == true end FEEL.TooHeavyShake = function() env.w.refused = (env.w.refused or 0) + 1 end FEEL.LoadRatio = function() return 0.5 end FEEL.StartGrind = function() return 0 end",
		cut(MC, "local function repDurations", "\nend\n"), cut(MC, "local function startRep(", "\nend\n"),
		cut(MC, "local repDepth\ndo\n", "\nend\nend\n"),
		cut(MC, "local function tryPump()", "\nend\n"),
		"local tryLift",
		cut(MC, "local function beginRep(auto)", "\nend\n"), cut(MC, "function tryLift()", "\nend\n"),
		"local function localLockout(state) current.reps += 1 current.lastLockout = os.clock() local t = Audio.Play2D('RepTick') end",
		cut(MC, "local function onLockout(", "\nend\n"),
		cut(MC, "UserInputService.InputBegan:Connect", "\nend)\n"), cut(MC, "UserInputService.InputEnded:Connect", "\nend)\n"),
		cut(MC, "local lastJumpRequest, jumpPressAt", "\nend)\n"),
		-- getting on and off, and the loop: the few lines that matter here
		"local function open(model, machine) current = { model = model, machine = machine, reps = 0, setsSinceNote = 0, nextBig = false, repEnd = os.clock(), openedAt = os.clock() }",
		"repState[model] = { setup = true, start = os.clock(), pose = machine.pose } if FEEL.First then FEEL.First.Enter(current, tryLift) end end",
		"local function step() local now, model = os.clock(), current.model local state = repState[model] if not state then return 0, 'idle' end",
		"local depth, phase = repDepth(state, now)",
		"if (phase == 'hold' or phase == 'done') and not state.lockedOut and not state.setup then state.lockedOut = true onLockout(model, player.Character, state) end",
		"if phase == 'done' then repState[model] = nil if current.queued then current.queued = false beginRep() end end return depth, phase end",
		"return { open = open, step = step, current = function() return current end, state = function() return repState[current.model] end, first = FEEL.First }",
	}, "\n")
	local ok, bytes = pcall(luau.compile, code)
	assert(ok, bytes)
	local e = { Shared = Shared, player = player, UIS = UIS, CAS = CAS, TS = TS, RunService = services.RunService, Remotes = Remotes, RS = RS, w = w, opts = opts,
		UIBus = { TutorialRunning = function() return true end, TutorialRep = signal() }, Players = services.Players }
	w.game = luau.load(bytes, { debugName = "MachineClient", environment = env, injectGlobals = true })(e)
	-- LiftFramingClient's own bind (its real text)
	local LF = fs.readFile(S .. "/LiftFramingClient~157.luau"):gsub("\r\n", "\n")
	env.leaveBound = false
	local lf = "local player, ContextActionService, leaveBound = ..., nil, false\n" -- (upvalues it reads)
	lf = "local player, ContextActionService = ... local leaveBound = false\n" .. cut(LF, "local function leaveAction(", "\nend\n") .. cut(LF, "local function bindLeave()", "\nend\n") .. "bindLeave()"
	player:SetAttribute("OnMachine", true)
	w.game.open(model, machine)
	luau.load(luau.compile(lf), { debugName = "LiftFraming", environment = env, injectGlobals = true })(player, CAS)
	w.first = w.game.first
	function w.tick(dt)
		w.now += dt or 1 / 60
		for i = #w.later, 1, -1 do if w.later[i][1] <= w.now then table.remove(w.later, i)[2]() end end
		Hb:Fire(dt) Rs:Fire(dt)
		return w.game.step()
	end
	function w.wait(t) local d, p for _ = 1, math.floor(t * 60 + 0.5) do d, p = w.tick() end return d, p end
	function w.key(code)
		local best = nil
		for _, b in binds do if table.find(b.keys, code) and (not best or b.p > best.p) then best = b end end
		if best then best.f("", roblox.Enum.UserInputState.Begin) end
		if code == roblox.Enum.KeyCode.Space then UIS.JumpRequest:Fire() end -- (worst case: the engine still sends it)
	end
	function w.click() UIS.InputBegan:Fire({ UserInputType = roblox.Enum.UserInputType.MouseButton1 }, false) end
	function w.touch() w.finger = { UserInputType = roblox.Enum.UserInputType.Touch, Position = roblox.Vector3.new() } UIS.InputBegan:Fire(w.finger, false) end
	function w.lift() UIS.InputEnded:Fire(w.finger) end
	function w.reps() local n = 0 for _, m in w.sent do if m[1] == "Lift" then n += 1 end end return n end
	return w
end
-- one rep from a click to ready; returns seconds and the depth 1 frame and 3 frames after the click
local function rep(w)
	w.click()
	local t, d1, d3 = w.now, nil, nil
	for i = 1, 400 do
		local d, p = w.tick()
		if i == 1 then d1 = d elseif i == 3 then d3 = d end
		if p == "done" or p == "idle" then return w.now - t, d1, d3 end
	end
	return 99, d1, d3
end

print("== " .. which)
-- 1. the first rep
local w = world({ switch = true })
w.wait(2)
local len, d1, d3 = rep(w)
check("1a body moves on the first frame, a third of the way in 0.1 s", (d1 or 0) > 0.03 and select(2, (function() local x = world({ switch = true }) x.wait(2) x.click() return 0, x.wait(0.1) end)()) > 0.3, string.format("%.3f after 1 frame", d1 or 0))
check("1b the first rep takes about 1.2 s", len > 1.1 and len < 1.3, string.format("%.2f s", len))
local lens = { len }
for i = 2, 12 do lens[i] = rep(w) end
local falling = true
for i = 2, 10 do falling = falling and lens[i] <= lens[i - 1] + 1 / 50 end
check("1c every rep faster, down to about 0.6 s", falling and lens[10] > 0.55 and lens[10] < 0.68 and lens[4] < lens[1] - 0.2, string.format("rep 4 %.2f, rep 10 %.2f", lens[4], lens[10]))
local notes = {}
for _, s in w.sounds do if s.n == "GoodLift" or (which == "old" and s.n == "Clank") then table.insert(notes, s.o) end end
local rising = #notes >= 10
for i = 2, math.min(#notes, 10) do rising = rising and notes[i].pitch / notes[i - 1].pitch > 1.05 and (notes[i].volume or 1) > (notes[i - 1].volume or 1) and notes[i].spread == 0 end
check("1d every rep a step higher and louder", rising, #notes .. " notes, last " .. string.format("%.2f", notes[math.min(10, #notes)] and notes[math.min(10, #notes)].pitch or 0))
w = world({ switch = true, tired = true, heavy = true, pumpFull = true })
w.wait(2) w.click() w.wait(1.4)
check("1e can't fail: tired, too heavy and a full PUMP bar still lift", w.reps() == 1 and not w.refused and #w.sent == 1, w.reps() .. " reps")
w = world({ switch = true })
w.wait(2) w.click() w.wait(0.2) w.click() w.wait(0.1) w.click() w.click() w.wait(4)
check("1f one tap is kept, not more", w.reps() == 2, w.reps() .. " reps from 4 taps")
w = world({ switch = true })
w.wait(0.3) local before = w.game.step() w.click() local after = w.tick()
check("1g a tap during the lift-off doesn't make the bar jump", after >= before - 0.02 and after - before < 0.15, string.format("%.2f -> %.2f", before, after))
-- 2. plates
w = world({ switch = true })
w.wait(2)
local at = {}
for i = 1, 9 do rep(w) at[i] = w.model:GetAttribute("Loadout") end
check("2a plates come on by themselves at rep 4 and 7", at[3] == "s:45" and at[4] == "s:45,s:10" and at[6] == "s:45,s:10" and at[7] == "s:45,s:10,s:25" and at[9] == at[7], tostring(at[4]) .. " / " .. tostring(at[7]))
w.model:SetAttribute("Loadout", "s:45,s:5")
check("2b they stay when the rack writes its own list again", w.model:GetAttribute("Loadout") == "s:45,s:5,s:10,s:25", w.model:GetAttribute("Loadout"))
check("2c no client weight message to the server", (function() for _, m in w.sent do if m[1] == "Loadout" then return false end end return true end)(), "")
if which == "new" then
	w = world({ switch = true, bare = true }) w.wait(2)
	for _ = 1, 4 do rep(w) end
	local on = w.model:GetAttribute("Loadout")
	w.first.Leave()
	check("2d no list from the rack: the bar keeps what it shows, and is given back", on == "s:45,s:5,s:10" and w.model:GetAttribute("Loadout") == nil, on)
end
-- 3. green glow
local function glowRun(tapIn)
	local g = world({ switch = true })
	g.wait(2) rep(g)
	local early = g.player:GetAttribute("FirstMinuteGlow") == true
	g.click()
	local seen, big = false, false
	if g.first then g.first.Landed.Event:Connect(function(n, b) if n == 3 then big = b end end) end
	for _ = 1, 200 do
		g.tick()
		local on = g.player:GetAttribute("FirstMinuteGlow") == true
		if on then seen = true end
		if on == tapIn and (tapIn or g.game.state() == nil and seen) then g.click() break end
	end
	g.wait(1.5)
	return early, seen, big, g.reps()
end
local early, seen, big, n1 = glowRun(true)
local _, _, big2, n2 = glowRun(false)
check("3a glows before rep 3, not before rep 2", seen and not early, tostring(seen))
check("3b a tap in the green = a bigger hit", big == true and n1 == 3, tostring(big))
check("3c a tap outside it = a plain rep, nothing lost", seen and big2 == false and n2 == 3, tostring(big2) .. ", " .. n2 .. " reps")
-- 4. inputs
for _, key in { "Space", "E", "ButtonA" } do
	w = world({ switch = true })
	w.wait(2) w.key(roblox.Enum.KeyCode[key]) w.wait(0.5)
	check("4 " .. key .. " lifts and doesn't leave", w.reps() == 1 and w.left == 0, w.reps() .. " reps, " .. w.left .. " leaves")
end
w = world({ switch = true })
w.wait(2) w.touch() local touchReps = w.reps() w.wait(0.1) w.lift() w.wait(0.1)
check("4 a finger lifts on touch, once", touchReps == 1 and w.reps() == 1, touchReps .. " on touch, " .. w.reps() .. " after")
w = world({ switch = true }) w.wait(2) w.click() w.wait(0.1)
check("4 a click lifts", w.reps() == 1, w.reps())
w.player:SetAttribute("FirstMinutePause", true) w.wait(2) local n = w.reps() w.click() w.key(roblox.Enum.KeyCode.Space) w.wait(1)
if which == "new" then check("4 taps are ignored while a scene changes", w.reps() == n and w.left == 0, w.reps()) end
-- 5. the race
local ok5, race = pcall(function()
	local e = { game = { GetService = function(_, x) return if x == "ReplicatedStorage" then { WaitForChild = function() return { WaitForChild = function() return "FirstLift" end } end } else {} end },
		require = function() return {} end, Instance = { new = function() return {} end }, math = math, ipairs = ipairs }
	assert(which == "new", "Ned only answers F, he never lifts")
	return luau.load(luau.compile(fs.readFile(HERE .. "/FirstRace.luau")), { environment = e, injectGlobals = true })()
end)
local won, lead = ok5, 0
for _, gap in if ok5 then { 0.6, 1, 2, 5, 20 } else {} do
	local yours, t = 0, 0
	while yours < race.Goal do
		t += 0.05
		local his = race.NedReps(t, yours)
		lead = math.max(lead, his - yours)
		if his >= race.Goal then won = false break end
		if t >= (yours + 1) * gap then yours += 1 end
	end
end
check("5a you always win by lifting, at any speed; he leads by one at most, once", won and lead == 1, if ok5 then "lead " .. lead else race)
if which == "new" then
	-- small stand-ins for real objects: parts, folders, people
	local function inst(class, name, props, kids)
		local o = object(props or {})
		o.ClassName, o.Name = class, name
		local list = {}
		function o:IsA(c) return c == class or (c == "BasePart" and class == "Part") end
		function o:GetChildren() local out = {} for _, k in list do table.insert(out, k) end return out end
		function o:GetDescendants() local out = {} for _, k in list do table.insert(out, k) for _, d in k:GetDescendants() do table.insert(out, d) end end return out end
		function o:FindFirstChild(n) for _, k in list do if k.Name == n then return k end end return nil end
		function o:FindFirstChildOfClass(n) for _, k in list do if k.ClassName == n then return k end end return nil end
		function o:IsDescendantOf() return o.Parent ~= nil end
		function o:Destroy() o.Parent = nil o.gone = true end
		function o:GetPivot() return o.pivot end
		function o:PivotTo(cf) o.pivot = cf end
		function o:Clone() local copy = inst(class, name, table.clone(props or {})) for _, k in list do k:Clone().Parent = copy end return copy end
		local real = { Parent = nil }
		setmetatable(o, { __index = function(_, k) if k == "Parent" then return real.Parent end return (function() for _, c in list do if c.Name == k then return c end end return nil end)() end,
			__newindex = function(t, k, v)
				if k ~= "Parent" then rawset(t, k, v) return end
				if real.Parent and real.Parent.drop then real.Parent.drop(o) end
				real.Parent = v
				if type(v) == "table" and rawget(v, "add") then v.add(o) end
			end })
		rawset(o, "add", function(k) table.insert(list, k) end)
		rawset(o, "drop", function(k) local i = table.find(list, k) if i then table.remove(list, i) end end)
		for _, k in kids or {} do k.Parent = o end
		return o
	end
	local CF, V3 = roblox.CFrame, roblox.Vector3
	-- getting off gives everything back
	w = world({ switch = true }) w.wait(2)
	for _ = 1, 5 do rep(w) end
	w.first.Leave()
	local beats = #w.beats.list
	w.key(roblox.Enum.KeyCode.Space)
	check("10a off the machine: Space free again, own plates back, no loop left, no glow", w.binds.FirstMinuteLift == nil and w.model:GetAttribute("Loadout") == "s:45" and beats == 0 and w.player:GetAttribute("FirstMinuteGlow") == nil and w.left > 0, beats .. " loops")
	check("10b closing the machine calls it", cut(MC, "local function close()", "\n\tcurrent = nil\n"):find("FEEL.First.Leave()", 1, true) ~= nil, "")
	-- the switch comes on while you're already on the bench, and goes off in the middle of a rep
	w = world({}) w.wait(2)
	w.player:SetAttribute("FirstMinute", true)
	w.key(roblox.Enum.KeyCode.Space) w.wait(0.3)
	local on = w.reps() == 1 and w.left == 0
	w.player:SetAttribute("FirstMinute", nil) w.wait(2)
	w.key(roblox.Enum.KeyCode.Space)
	check("10c switch on and off while seated", on and w.game.state() == nil and w.left > 0, tostring(on) .. ", " .. w.left .. " leaves")
	w = world({ switch = true }) w.wait(2) w.click()
	local m = w.sent[1]
	check("10d the server gets the rep number and its lockout time", m[1] == "Lift" and m[2] == 1 and m[4] == false and math.abs((m[5] or 0) - 0.984) < 0.01, tostring(m[2]) .. ", " .. tostring(m[5]))
	w = world({ switch = true }) w.wait(2) rep(w) rep(w)
	local crowd = 0
	for _, x in w.sounds do if x.n == "CrowdOoh" then crowd += 1 end end
	check("1h the first rep: the crowd and one 'One!', never again", crowd == 1 and #w.voices == 1 and w.voices[1].SoundId == "rbxassetid://100872413525355" and w.voices[1].PlaybackRegion.Min > 0.39, crowd .. ", " .. #w.voices)
	for _, both in { "click", "touch" } do
		w = world({ switch = true }) w.wait(2)
		w.first.Lift() w[both]() w.wait(3) -- (the button and the finger-anywhere, from one press)
		local one = w.reps()
		w.first.Lift() w.wait(0.2) w.first.Lift() w.wait(3)
		check("4 one press on LIFT that also arrives as a " .. both .. " = one rep; two presses = two", one == 1 and w.reps() == 3, one .. ", then " .. w.reps() - one)
	end
	-- the server puts a player on a bench
	do
		local sessions, occupants, log, saved = {}, {}, {}, true
		local function model(id) return { Parent = {}, GetAttribute = function() return id end } end
		local a, b, c = model("FlatBench"), model("FlatBench"), model("Dumbbell")
		local human = { Health = 100, Sit = false }
		local p = { Character = { FindFirstChildOfClass = function() return human end, FindFirstChild = function() return {} end } }
		local locked = false
		local service = luau.load(luau.compile("local MachineService = {}\n" .. cut(MS, "function MachineService.Seat(", "\nend\n") .. "return MachineService"), { injectGlobals = true, environment = {
			sessions = sessions, occupants = occupants, Machines = { ById = { FlatBench = {}, Dumbbell = { dumbbell = true } } }, PlayerData = { Get = function() return saved or nil end }, task = { wait = function() end },
			isNpc = function(o) return o ~= nil and o.npc == true end,
			leave = function(who) if sessions[who] then occupants[sessions[who].model] = nil sessions[who] = nil table.insert(log, "off") end end,
			enter = function(who, m) if locked then return end occupants[m] = who sessions[who] = { model = m } table.insert(log, "on") end } })()
		local got = {}
		local function seat(m) local ok, why = service.Seat(p, m) table.insert(got, if ok then "on" else why) end
		saved = false seat(a) saved = true
		human.Sit = true seat(a) seat(a) -- twice the same: nothing happens
		occupants[b] = {} seat(b) local kept = sessions[p].model == a
		occupants[b] = { npc = true } seat(b)
		seat(c) human.Health = 0 seat(a) human.Health = 100 locked = true seat(a)
		local all = table.concat(got, ", ")
		check("12 server seat: every answer, and a taken bench never costs you yours", all == "not ready, on, on, taken, on, no machine, not ready, refused" and kept and table.concat(log, " ") == "on off on off" and not human.Sit, all)
	end
	-- the flying plates
	w = world({ switch = true }) w.wait(2)
	local bar = inst("Part", "Bar", { CFrame = CF.new(), Size = V3.new(7, 0.2, 0.2) })
	local function plate(x) return inst("Part", "Plate", { CFrame = CF.new(x, 0, 0), Position = V3.new(x, 0, 0), Size = V3.new(0.2, 2, 2), LocalTransparencyModifier = 0 }) end
	local folder = inst("Folder", "Plates", {}, { plate(2), plate(-2) })
	bar.Parent = w.model
	w.model.Bar, w.model.Plates = bar, folder
	for _ = 1, 3 do rep(w) end
	w.click() for _ = 1, 48 do w.tick() end
	local new = { plate(2.3), plate(-2.3) }
	for _, p in new do p.Parent = folder end
	local unseen, far = false, 0
	for _ = 1, 40 do
		w.tick()
		if new[1].LocalTransparencyModifier == 1 then unseen = true end
		for _, g in w.camera:GetChildren() do far = math.max(far, math.abs(g.CFrame.Position.X)) end
	end
	check("10e new plates fly in from outside, then the real ones show", unseen and far > 4 and new[1].LocalTransparencyModifier == 0 and new[2].LocalTransparencyModifier == 0 and #w.camera:GetChildren() == 0, string.format("from %.1f studs, %d left over", far, #w.camera:GetChildren()))
	-- Ned's race with benches and people
	local function raceWorld(benches)
		local r = { now = 10, later = {} }
		local me = object({ UserId = 7 })
		local step, landed = signal(), signal()
		local function bench(x) local b = inst("Model", "Bench", { pivot = CF.new(x, 0, 0) }) b:SetAttribute("MachineId", "FlatBench") b.Parent = {} return b end
		r.mine = bench(0) r.mine:SetAttribute("UserId", 7)
		r.benches, r.all = {}, { r.mine }
		for i = 1, benches do r.benches[i] = bench(i * 8) table.insert(r.all, r.benches[i]) end
		local function person() return inst("Model", "NoodleNed", { pivot = CF.new(50, 0, 0) }, { inst("Part", "HumanoidRootPart", { Size = V3.new(2, 2, 1), Anchored = true }), inst("Humanoid", "Humanoid", { HipHeight = 2 }),
			inst("Part", "Head", { Anchored = true }), inst("BillboardGui", "NameTag", { Enabled = true }), inst("ProximityPrompt", "LiftOffPrompt", { Enabled = true }) }) end
		r.real = person()
		local ws = inst("Workspace", "Workspace", {}, { inst("Folder", "NPCs", {}, { r.real }) })
		r.ws, r.on = ws, true
		local mods = { FirstLift = { On = function() return r.on end, Landed = { Event = landed } }, Audio = { Play2D = function() end },
			Machines = { ById = { FlatBench = { pose = "BenchPress" } } }, Poses = { BenchPress = { body = CF.new(0, 2.35, 0), exit = V3.new(3, 0, 0.5) } } }
		local Sh = { WaitForChild = function(s, k) return s[k] end, FirstLift = "FirstLift", Audio = "Audio", Config = { Machines = "Machines", Poses = "Poses" } }
		local sv = { Players = { LocalPlayer = me }, RunService = { Stepped = step }, CollectionService = { GetTagged = function() return r.all end }, ReplicatedStorage = { WaitForChild = function() return Sh end } }
		local e = { game = { GetService = function(_, n) return sv[n] end }, require = function(k) return assert(mods[k], k) end, workspace = ws, CFrame = CF, Vector3 = V3,
			math = math, table = table, ipairs = ipairs, os = { clock = function() return r.now end }, task = { delay = function(t, f) table.insert(r.later, { r.now + t, f }) end },
			Instance = { new = function(c) if c == "BindableEvent" then local b = { Event = signal() } b.Fire = function(_, ...) b.Event:Fire(...) end return b end return inst(c, c, {}) end } }
		r.race = luau.load(luau.compile(fs.readFile(HERE .. "/FirstRace.luau")), { environment = e, injectGlobals = true })()
		r.race.Finished.Event:Connect(function() r.won = (r.won or 0) + 1 end)
		function r.lift() landed:Fire(1, false) end
		function r.wait(t) for _ = 1, t * 20 do r.now += 0.05 for i = #r.later, 1, -1 do if r.later[i] and r.later[i][1] <= r.now then table.remove(r.later, i)[2]() end end step:Fire() end end
		function r.clean() local left = ws:FindFirstChild("FirstRaceNed") ~= nil for _, b in r.all do left = left or b:FindFirstChild("Occupant") ~= nil or b:GetAttribute("RepFailed") ~= nil end
			return not left and #step.list == 0 and #landed.list == 0 and r.real.Head.LocalTransparencyModifier == 0 and r.real.NameTag.Enabled and r.real.LiftOffPrompt.Enabled end
		return r
	end
	local r = raceWorld(1)
	local seen = {}
	r.race.Watch(function(yours, his, goal) table.insert(seen, if yours then yours .. ":" .. his .. "/" .. goal else "none") end)
	local started = r.race.Start(r.mine)
	local ned = r.ws:FindFirstChild("FirstRaceNed")
	check("5b he lies on the next bench, only his root is fixed, the real one is hidden", started and r.benches[1]:FindFirstChild("Occupant") ~= nil and r.benches[1].Occupant.Value == ned and ned.HumanoidRootPart.Anchored and not ned.Head.Anchored
		and r.real.Head.LocalTransparencyModifier == 1 and not r.real.NameTag.Enabled and not r.real.LiftOffPrompt.Enabled, tostring(started))
	r.wait(60)
	check("5c you do nothing: he does one rep and waits, no winner", r.benches[1]:GetAttribute("Reps") == 1 and not r.won, r.benches[1]:GetAttribute("Reps"))
	for _ = 1, 8 do r.lift() r.wait(1) end
	r.wait(1)
	check("5d 8 reps win, once, and he gets off", r.won == 1 and r.benches[1]:FindFirstChild("Occupant") == nil and r.benches[1]:GetAttribute("RepFailed") == nil, tostring(r.won))
	r.wait(13)
	check("5e then he is gone and the real one is back", r.clean(), "")
	check("5i the fight bar gets it all from one call", seen[1] == "none" and seen[2] == "0:0/8" and seen[3] == "0:1/8" and seen[#seen - 1] == "8:6/8" and seen[#seen] == "none", table.concat(seen, ", "))
	for name, act in { ["get off"] = function(x) x.mine:SetAttribute("UserId", nil) end, ["switch off"] = function(x) x.on = false end, stop = function(x) x.race.Stop() end } do
		r = raceWorld(1) r.race.Start(r.mine) r.lift() r.wait(1) act(r) r.wait(1)
		check("5f nothing left behind: " .. name, r.clean() and not r.won, "")
	end
	local function win(benches)
		local x = raceWorld(benches) x.race.Start(x.mine)
		for _ = 1, 8 do x.lift() x.wait(0.5) end
		return x
	end
	r = win(1) r.benches[1]:SetAttribute("UserId", 9) r.wait(0.1)
	check("5j bench taken right after the win: that player gets nothing of Ned's", r.won == 1 and r.benches[1]:GetAttribute("RepFailed") == nil and r.benches[1]:FindFirstChild("Occupant") == nil, "")
	r.wait(13) check("5j and he leaves as always", r.clean(), "")
	r = win(1) r.mine:SetAttribute("UserId", nil) r.wait(3)
	local stays = r.ws:FindFirstChild("FirstRaceNed") ~= nil
	r.wait(10) local left = r.clean()
	r = win(1) r.on = false r.wait(0.1)
	check("5k after the win: he stays while you get up, goes in 12 s, or at once with the switch", stays and left and r.clean(), "")
	r = raceWorld(1) r.real.NameTag.Enabled = false r.race.Start(r.mine) r.real.NameTag.Enabled = true r.race.Stop()
	check("5l what the game switched on meanwhile stays on", r.real.NameTag.Enabled, "")
	for name, act in { player = function(b) b:SetAttribute("UserId", 9) end, ["gym's own"] = function(b) inst("ObjectValue", "Occupant").Parent = b end } do
		r = raceWorld(1) r.race.Start(r.mine) r.wait(1) act(r.benches[1]) r.wait(0.2)
		local reps = r.benches[1]:GetAttribute("Reps")
		for _ = 1, 8 do r.lift() r.wait(1) end
		check("5g bench taken (" .. name .. "), none free: that lifter is left alone and you still win", r.won == 1 and r.benches[1]:GetAttribute("Reps") == reps and r.benches[1]:GetAttribute("RepFailed") == nil, tostring(r.won))
		r = raceWorld(2) r.race.Start(r.mine) r.wait(1) act(r.benches[1]) r.wait(1) r.lift() r.wait(2)
		check("5h another bench is free: he moves there", r.benches[2]:FindFirstChild("Occupant") ~= nil and r.benches[2]:GetAttribute("Reps") ~= nil, tostring(r.benches[2]:GetAttribute("Reps")))
	end
end
-- what stands on the bench screen: the real refresh() and beat() of LiftSoul
do
	local SOUL = fs.readFile(process.args[7]):gsub("\r\n", "\n")
	local function screen(switch)
		local me = object({ PlayerGui = object({}) })
		me:SetAttribute("FirstMinute", switch)
		local function box(t) t = t or {} t.Visible = true t.Text = "" return object(t) end
		local n = { LeftSide = box() }
		local ui = { root = box({ LeftSide = n.LeftSide }), me = { place = function() end, set = function() end }, faces = {}, H = 800, k = 1, shelf = { frame = box() }, paintSmall = function() end, paintBeat = function() end, liftWord = box(), autoRim = {} }
		for _, k in { "pick", "go", "top", "weight", "unit", "hard", "max", "undo", "steps", "auto", "autoWord", "autoLock", "reps", "repsWord", "repsBox", "change", "changeWord", "small", "shout", "stop", "cash", "cashWord", "beat", "beatBar", "tick", "caption", "sweet" } do ui[k] = box() end
		ui.zone = box({ Parent = box() })
		local First = luau.load(luau.compile(fs.readFile(HERE .. "/FirstLift.luau")), { injectGlobals = true, environment = {
			game = { GetService = function(_, k) return if k == "Players" then { LocalPlayer = me } else { WaitForChild = function() return {} end } end }, math = math, ipairs = ipairs,
			Instance = { new = function() return {} end }, Color3 = roblox.Color3, RBXScriptConnection = nil } })()
		local rack = { IsOpen = function() return false end }
		local parent = { PlateRack = rack, ActiveRep = { Owns = function() return true end }, Kit = {}, PRAttempt = { Active = function() return nil end } }
		local text = "local shown, pump, pumped, autoMode, builtFor, rhythm = true, 0.5, false, 'off', '', nil\n" .. "local function build() end\n" .. "local function rack() return RACK end\n" .. cut(SOUL, "local function attemptLine", "\nlocal function refresh()") .. cut(SOUL, "local function refresh()", "\nend\n"):gsub("^local function refresh%(%)", "") .. cut(SOUL, "local function beat()", "if not bar then return end\n") .. "end\nreturn refresh, beat"
		local soul = { state = function() return { per = 1, machine = { trains = "MidChest" } } end, plates = function() return {} end, order = function() return {} end }
		local refresh, beat = luau.load(luau.compile(text), { injectGlobals = true, environment = { RACK = rack, S = soul, ui = ui, gui = {}, player = me, workspace = {}, RED = 1, WHITE = 1, GREEN = 1, INK = 1, HARD = {}, pcall = pcall, ipairs = ipairs, pairs = pairs, math = math, string = string, table = table, os = os, type = type,
			script = { Parent = parent }, Shared = { ClientData = { Get = function() return { stamina = 5, coins = 3 } end }, FirstLift = First }, require = function(m) return m end, pop = function() end, hex = function() end,
			LiftSoul = { SafeSides = function() return 0, 0, 0 end, Press = function() return "Tap" end, Shout = function() end }, Glow = { Screen = function() return { size = { X = 844, Y = 390 }, scale = 1 } end },
			hud = { gui = { Enabled = true }, weightNumber = box(), weightUnit = box(), repsLabel = box(), rackOpen = { Visible = true }, changeButton = { Visible = false } } } })()
		return { ui = ui, me = me, left = n.LeftSide, draw = function() refresh() beat() end }
	end
	local s = screen(true)
	s.draw()
	local seen = {}
	for name, part in { weight = s.ui.top, ["stamina, Auto, fire %"] = s.left, change = s.ui.change, plates = s.ui.small, timing = s.ui.beat, shout = s.ui.shout, ["old rep number"] = s.ui.repsBox } do if part.Visible then table.insert(seen, name) end end
	table.sort(seen)
	check("11a new player's bench: no weight, stamina, Auto, fire %, CHANGE, timing bar or second rep number", #seen == 0, table.concat(seen, ", "))
	check("11b Stop stays, on PC and phone", s.ui.stop.Visible and s.ui.root.Visible and not SOUL:find("stop.Visible", 1, true) and SOUL:find("tap(ui.stop, function() if hud.doStop then hud.doStop() end end)", 1, true) ~= nil, "")
	if which == "new" then
		s.me:SetAttribute("FirstMinute", nil) s.draw()
		check("11c switch off: everything is back", s.ui.top.Visible and s.left.Visible and s.ui.change.Visible and s.ui.small.Visible and s.ui.beat.Visible and s.ui.repsBox.Visible, "")
	end
end
-- everybody else
if which == "new" then
	-- the same taps, keys and touches on the text before and after the patch: every frame, sound and message must be equal
	local function trace(o, source)
		local keep = MC
		MC = source
		local x, out = world(o), {}
		MC = keep
		for i = 1, 900 do
			if i % 37 == 0 then x.click() elseif i == 200 then x.touch() elseif i == 206 then x.lift() elseif i == 500 then x.key(roblox.Enum.KeyCode.E) elseif i == 860 then x.key(roblox.Enum.KeyCode.Space) end
			local d, p = x.tick()
			table.insert(out, string.format("%.5f%s", d, tostring(p)))
		end
		for _, m in x.sent do table.insert(out, table.concat({ tostring(m[1]), tostring(m[2]), tostring(m[5]) }, ",")) end
		for _, m in x.sounds do table.insert(out, m.n .. tostring(m.o.pitch) .. string.format("%.3f", m.t)) end
		table.insert(out, tostring(x.model:GetAttribute("Loadout")) .. x.left)
		return table.concat(out, ";"), x
	end
	local before = fs.readFile(OLD):gsub("\r\n", "\n")
	for name, o in { bench = { pose = "BenchPress" }, curl = { pose = "BicepCurl" }, squat = { pose = "Squat" }, tired = { tired = true }, heavy = { heavy = true }, pump = { pumpFull = true },
		["treadmill, switch on"] = { trains = "Stamina", switch = true } } do
		local a, xa = trace(o, before)
		local b, xb = trace(o, MC)
		check("6 switch off, everybody else: " .. name, a == b and xb.left > 0, #a .. " and " .. #b .. " characters, " .. xb.reps() .. " reps")
	end
	w = world({ switch = true, pose = "BicepCurl" }) w.wait(2)
	w.click() local top, last = 0, 0 for _ = 1, 72 do last = w.tick() top = math.max(top, last) end
	check("7 a curl goes up and comes back", top > 0.97 and last < 0.05, string.format("top %.2f end %.2f", top, last))
	check("8 server: no failed rep, no random BIG, own choice of plates counted right (text only)", MS:find('player:GetAttribute("FirstMinute") ~= true and math.random() < Zones.FailChance', 1, true)
		and MS:find('local big = session.nextBig and player:GetAttribute("FirstMinute") ~= true', 1, true) and MS:find('session.nextBig = player:GetAttribute("FirstMinute") ~= true and', 1, true) and MS:find('if load ~= nil and load == session.firstText then load = session.firstOwn end', 1, true), "")
	check("8 server: first reps cost nothing and are never too heavy (text only)", MS:find('noZones = inTutorial(data) or player:GetAttribute("FirstMinute") == true', 1, true) and MS:find('if player:GetAttribute("FirstMinute") == true then baseCost = 0 end', 1, true), "")
	local jump = 0
	w = world({ switch = true }) w.wait(2)
	for _ = 1, 10 do w.click() local prev = 0 for _ = 1, 80 do local d, p = w.tick() if p == "idle" then break end jump = math.max(jump, math.abs(d - prev)) prev = d end end
	check("9 the bar never teleports (depth per frame)", jump < 0.25, string.format("%.2f", jump))
end
print(if failed == 0 then "ALL OK" else failed .. " FAILED")
