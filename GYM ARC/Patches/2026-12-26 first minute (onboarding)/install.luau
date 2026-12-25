-- made by gen_install.py. Goes in LAST, after money, bodies, lifting, auras and menus. Everything stays off while FirstMinute_Share is 0
local MODE = "dry" -- "dry" only reads, "apply", "undo"
local EDITS = {
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
}]], [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
	{ id = "ShopBar", waitGrow = true, text = "Buy the POWER BAR at Coach Dex's shop!", onMachineText = "{LEAVE}, then go to Coach Dex's shop.",
		target = "Coach", name = "SHOP", label = "GO TO SHOP", goForge = true, done = { type = "barOwned" }, guides = { "PumpShop" } }, -- (first minute: the shop after Ned)
}
Onboarding.NedFirst = true -- (first minute: money's share counts as 0 without this)]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[	if step.id == "ShopBar" then Onboarding.ShopStep = index end]], [[	if step.id == "ShopBar" and not Onboarding.ShopStep then Onboarding.ShopStep = index end
	if step.id == "BeatNed" then Onboarding.NedStep = index end]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[function Onboarding.NextStep(current: number, spurts: number): number
]], [[function Onboarding.NextStep(current: number, spurts: number, fresh: boolean?): number
	if fresh and current == Onboarding.FirstGrowthStep and spurts >= 1 then return Onboarding.NedStep end
	if not fresh and current == Onboarding.NedStep then return Onboarding.Done end
]] },
	{ "ServerScriptService.Server.PlayerData", [[step == Onboarding.NextStep(current, data.growthSpurts or 0)]], [[step == Onboarding.NextStep(current, data.growthSpurts or 0, require(Config.FirstMinute).Fresh(data))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	-- while the first minute shows its own scene (on a machine, or a scene is changing) the old tutorial draws nothing. Walked off: its arrow is back
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[	if step.waitGrow and growthRunning() then]], [[	local me = game:GetService("Players").LocalPlayer
	if (step.waitGrow and growthRunning()) or (me:GetAttribute("FirstMinute") == true and (onMachine or me:GetAttribute("FirstMinutePause") == true)) then]] },
	-- the old goal pill and the old GROW buttons (a second thing to tap, and the OLD growth scene): away on a machine and in the steps that have their own button
	{ "ReplicatedStorage.Shared.UI.GlowWalk", [[	local o, action, inTutorial = current()
	if STUDIO then]], [[	local first = player:GetAttribute("FirstStep")
	if player:GetAttribute("FirstMinute") == true and (lifting or player:GetAttribute("OnMachine") == true or player:GetAttribute("FirstMinutePause") == true or first == "Ready" or first == "Grow" or first == "Coins" or first == "Shop") then
		gui.Enabled, order, jokeUntil = false, nil, 0
		lead(nil, true)
		return
	end
	local o, action, inTutorial = current()
	if STUDIO then]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[local function growNow()
	needsModal.close()]], [[local function growNow()
	if player:GetAttribute("FirstMinute") == true then return end -- (its own GROW! does it)
	needsModal.close()]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	strip.Visible = started and (not progress.maxed]], [[	strip.Visible = started and player:GetAttribute("FirstMinute") ~= true and (not progress.maxed]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
]], [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() refresh() end)
]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[tile.Activated:Connect(function()
]], [[tile.Activated:Connect(function()
	if player:GetAttribute("FirstMinute") == true then return end
]] },
	-- the start spot must not pull a child off the bench (a phone whose old tutorial starts late)
	{ "ServerScriptService.Server.ActionService", [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot then return end]], [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot or player:GetAttribute("OnMachine") == true then return end]] },
	-- no "+EXP", "x5!" or hype words in it
	{ "StarterPlayer.StarterPlayerScripts.TutorialTapsClient", [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" then return end]], [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return end]] },
	{ "StarterPlayer.StarterPlayerScripts.LiftVibeClient", [[	if type(machine) ~= "table" or type(reps) ~= "number" then return end]], [[	if type(machine) ~= "table" or type(reps) ~= "number" or player:GetAttribute("FirstMinute") == true then return end]] },
	-- daily gift, Favorite window and the rest of the queue wait until it is over
	{ "ReplicatedStorage.Shared.UI.UIBus", [[	if UIBus.InTutorial() then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]], [[	if UIBus.InTutorial() or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]] },
	-- the first growth can't be tapped away before the new body is ready (bodies: about 1.9 s from the gold glow, the figure goes at about 3.2 s).
	-- A child who just hammered GROW! goes on tapping. For everybody's Growth Spurt 1 while bodies' switch is on. After 4 s a tap shortens the look as always
	{ "ReplicatedStorage.Shared.VFX.GrowthFX", [[		tap.Activated:Connect(function() if os.clock() - startedAt >= SKIP_AFTER then skipped = true end end)]], [[		-- (read now: the server's new number can come before the tap)
		local skipAfter = if hooks.first or (GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (ClientData.Get().growthSpurts or 0) == 0) then 4 else SKIP_AFTER
		tap.Activated:Connect(function() if os.clock() - startedAt >= skipAfter then skipped = true end end)]] },
	-- "You grew! Muscle tier 1" at a quarter of the bar: not while the body really stays the same until the first growth (bodies), in both halves of the test
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	if not character then return end
	Audio.Play2D("Grew")]], [[	if not character then return end
	if player:GetAttribute("FirstMinute") == true then return end
	local data = ClientData.Get()
	if GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (data.growthSpurts or 0) == 0 and type(data.onboarding) == "table" and data.onboarding.size0 == true then return end
	Audio.Play2D("Grew")]] },
}
local NEW = {
	{ "ReplicatedStorage.Shared", "FirstMinuteFlow", "ModuleScript", [====[
--!strict
-- THE FIRST MINUTE, ORDER OF THE STEPS (onboarding, 26 Dec; offline, not in the game). Goes to ReplicatedStorage.Shared.FirstMinuteFlow.
-- Only decides: where a player starts or comes back, and what comes next. No screen, no save, no Roblox call.
-- WHO gets it is money's: Config.FirstMinute.Assign / Fresh / Is (one split, one share: FirstMinute_Share).
local Flow = {}
Flow.Steps = { "Bench", "Ready", "Grow", "Ned", "Race", "Walk", "Coins", "Shop", "Done" }
-- a scene goes on by itself after this many seconds (Ned: only counted on the bench). Lifting has no limit. The shop card goes
-- after 30 s: nobody has to buy, the tutorial's own arrow to the shop stays
Flow.Limit = { Grow = 22, Ned = 6, Coins = 7, Shop = 30 } :: { [string]: number }

-- a first minute that isn't one any more ends (reps cost no stamina in it, gifts wait): this many reps or seconds in one visit
Flow.MaxReps, Flow.MaxSeconds = 60, 600

-- isNew = FirstMinute.Is(data): new start, not grown. fresh = FirstMinute.Fresh(data): brand-new player of the new start
export type Save = { isNew: boolean, fresh: boolean, spurts: number, reps: number, needReps: number, ned: boolean, bar: boolean, over: boolean? }

-- where a player starts, new or coming back
function Flow.Start(save: Save): string
	if save.over or (save.fresh and save.reps > Flow.MaxReps) then return "Done" end
	if save.spurts == 0 then
		if not save.isNew then return "Done" end
		return if save.reps >= save.needReps then "Ready" else "Bench"
	end
	-- an old save in the new start only gets the 10-rep bar and the growth. Ned pays them the old 250, so the shop would be too early
	if not save.fresh or save.spurts > 1 or save.bar then return "Done" end
	return if save.ned then "Shop" else "Ned"
end

-- what comes next. An event that doesn't belong to the step changes nothing (a late or double message)
local NEXT: { [string]: { [string]: string } } = {
	Bench = { full = "Ready" },
	Ready = { grow = "Grow" },
	Ned = { shown = "Race", timeout = "Race", won = "Coins" }, -- (won: walked to the real Ned instead)
	-- got off: Ned calls again. No free bench beside: the arrow leads to the real Ned (F, always a win). Never straight to
	-- the shop: without his 1,000 coins a new child has 0 and can't pay the POWER BAR
	Race = { won = "Coins", noBench = "Walk", left = "Ned" },
	Walk = { won = "Coins" },
	Coins = { counted = "Shop", timeout = "Shop" },
	Shop = { bought = "Done", timeout = "Done", lifted = "Done" }, -- (lifted: back on a machine without buying; SHOP stays on the screen)
}
function Flow.Next(step: string, event: string, save: Save): string
	if step == "Grow" and (event == "grown" or event == "timeout") then
		if save.spurts < 1 then return "Ready" end -- the growth never came: GROW is there again
		return if not save.fresh then "Done" elseif save.ned then "Shop" else "Ned" -- (ned: beaten with F before the growth)
	end
	local row = NEXT[step]
	return row and row[event] or step
end

return Flow
]====] },
	{ "ServerScriptService.Server", "FirstMinuteCore", "ModuleScript", [====[
--!strict
-- THE FIRST MINUTE, SERVER RULES (onboarding, 26 Dec; offline). Goes to ServerScriptService.Server.FirstMinuteCore.
-- One tick per player, 5 times a second. The server reads the save and decides; the client's messages only say "my scene is over".
-- Everything outside comes in through `d`, so test_server.luau runs the same code without Roblox:
--   d.save(p) -> Flow.Save or nil     d.bench(p) -> on a flat bench?   d.machine(p) -> on any machine?
--   d.seat(p) -> on a bench now?      d.leave(p)    d.race(p, on) = money's FirstNed.Start / Stop    d.racing(p)    d.buy(p) = the POWER BAR for coins
--   d.show(p, step)  the attributes   d.over(p) = saved: never again
local Flow = require(game:GetService("ReplicatedStorage").Shared.FirstMinuteFlow)
local Core = {}
Core.SeatFor = 5 -- seconds it tries to find a bench, then the child walks

local function enter(p, s, step: string, now: number, d)
	if step == "Ned" and s.step ~= "Race" then s.want, s.wantAt = true, nil end -- (on the bench for Ned; not when they just got off in the race)
	s.step, s.since, s.seen = step, now, false
	local save = d.save(p)
	s.from = if save then save.reps else 0
	if step == "Grow" or step == "Walk" then d.leave(p) end
	if step == "Race" then d.race(p, true) elseif step == "Walk" then d.race(p, false) end -- (before the client sees the step)
	if step == "Done" then
		if save and save.spurts >= 1 then d.over(p) end
	end
	d.show(p, step)
end

function Core.Join(p, now: number, d)
	local save = d.save(p)
	local step = if save then Flow.Start(save) else "Done"
	if step == "Done" then
		if save and save.fresh and save.spurts >= 1 and not save.over then d.over(p) end -- (else the coin counter stays away)
		return nil
	end
	local s = { t0 = now, reps0 = (save :: any).reps, tryAt = 0, step = "", since = now, from = 0, seen = false, ready = false, want = step == "Bench", wantAt = nil }
	enter(p, s, step, now, d)
	return s
end

local function go(p, s, event: string, now: number, d)
	local save = d.save(p)
	if not save then return end
	local to = Flow.Next(s.step, event, save)
	if to == s.step then return end
	enter(p, s, to, now, d)
end

-- what a client may say, and in which step. Growing, winning, the reps and buying are never taken from here
local MAY = { grow = "Ready", grown = "Grow", shown = "Ned", noBench = "Race", counted = "Coins", buy = "Shop" }
function Core.Say(p, s, event: any, now: number, d)
	if event == "ready" then s.ready = true return end
	if type(event) ~= "string" or MAY[event] ~= s.step then return end
	if event == "grown" then s.seen = true return end -- (waits for the real growth, see Tick)
	if event == "buy" then d.buy(p) return end
	if event == "shown" and not d.bench(p) then return end
	go(p, s, event, now, d)
end

function Core.Respawned(s) s.want, s.wantAt = true, nil end

function Core.Tick(p, s, now: number, d)
	local save = d.save(p)
	if not save or s.step == "Done" then return end
	-- over: grown twice, the bar bought elsewhere, too long, or a phone whose client script never came
	local done = save.reps - s.reps0
	if save.spurts > 1 or (save.bar and (s.step == "Ned" or s.step == "Race" or s.step == "Walk"))
		or done > Flow.MaxReps or now - s.t0 > Flow.MaxSeconds or (not s.ready and done >= 5) then
		enter(p, s, "Done", now, d)
		return
	end
	-- the seat: at the start, after the growth, after a respawn. Never again after the child got off by itself
	if s.want and s.ready and (s.step == "Bench" or s.step == "Ned") then
		s.wantAt = s.wantAt or now
		if d.machine(p) or now - s.wantAt > Core.SeatFor then s.want = false
		elseif now >= s.tryAt then s.tryAt = now + 1 s.want = not d.seat(p) end
	end
	local step = s.step
	if step == "Bench" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) -- (grew some other way)
		elseif save.reps >= save.needReps then go(p, s, "full", now, d) end
	elseif step == "Ready" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) end
	elseif step == "Grow" then
		if s.seen and save.spurts >= 1 then go(p, s, "grown", now, d) end
	elseif step == "Ned" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) then s.since = now end
	elseif step == "Race" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) or not d.racing(p) then go(p, s, "left", now, d) end -- (got off, also when they are on again already: money's race is over)
	elseif step == "Walk" then
		if save.ned then go(p, s, "won", now, d) end
	elseif step == "Shop" then
		if save.bar then go(p, s, "bought", now, d) return end
		if save.reps > s.from + 1 then go(p, s, "lifted", now, d) return end
	end
	local limit = Flow.Limit[s.step]
	if s.step == step and limit and now - s.since > limit then go(p, s, "timeout", now, d) end
end

return Core
]====] },
	{ "ServerScriptService", "FirstMinuteServer", "Script", [====[
-- THE FIRST MINUTE, SERVER (onboarding, 26 Dec; offline). Script, goes to ServerScriptService.FirstMinuteServer.
-- Only wires FirstMinuteCore to the game. Off for everybody while money's FirstMinute_Share is 0.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Server = script.Parent:WaitForChild("Server")
local PlayerData = require(Server.PlayerData)
local MachineService = require(Server.MachineService)
local FirstNed = require(Server.FirstNed) -- (money: counts the 8 reps, pays, marks the win)
local Analytics = require(Server.Analytics)
local Core = require(Server.FirstMinuteCore)
local Shared = ReplicatedStorage.Shared
local FirstMinute = require(Shared.Config.FirstMinute) -- (money)
local Onboarding = require(Shared.Config.Onboarding)
local Bars = require(Shared.Config.Bars)
local BUTTONS = { Store = true, Muscles = true, Inventory = true, Menu = true, Bar = true, Boosts = true }

local remote = Instance.new("RemoteEvent")
remote.Name = "FirstMinute"
remote.Parent = ReplicatedStorage:WaitForChild("Remotes")

local function stat(data, key) return type(data.stats) == "table" and tonumber(data.stats[key]) or 0 end
local function machineOf(player)
	local s = MachineService.SessionOf(player)
	return s and s.model
end
local function benches(near: Vector3)
	local all, out = {}, {}
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:IsDescendantOf(workspace) and m:GetAttribute("MachineId") == "FlatBench" then table.insert(all, m) end
	end
	for _, m in ipairs(all) do
		local at, far = m:GetPivot().Position, 1000
		for _, o in ipairs(all) do -- (Ned's: FirstRace.Reach; a gym-goer or another child may lie on it)
			if o ~= m and (o:GetPivot().Position - at).Magnitude < 30 then far = math.min(far, if o:GetAttribute("UserId") == nil and o:FindFirstChild("Occupant") == nil then 0 else 500) end
		end
		table.insert(out, { m = m, d = (at - near).Magnitude + far })
	end
	table.sort(out, function(a, b) return a.d < b.d end)
	return out
end

local d = {}
function d.save(player)
	local data = PlayerData.Get(player)
	if not data or type(data.onboarding) ~= "table" then return nil end
	return { isNew = FirstMinute.Is(data), fresh = FirstMinute.Fresh(data), spurts = tonumber(data.growthSpurts) or 0, reps = stat(data, "totalReps"),
		needReps = FirstMinute.Reps, ned = stat(data, "beatNed") >= 1, bar = Bars.Owned(data) >= 1, over = data.onboarding.firstOver == true }
end
function d.machine(player) return machineOf(player) ~= nil end
function d.bench(player)
	local m = machineOf(player)
	return m ~= nil and m:GetAttribute("MachineId") == "FlatBench"
end
function d.seat(player)
	for i, b in ipairs(benches(Onboarding.StartSpot)) do
		if i > 4 then break end
		local ok, why = MachineService.Seat(player, b.m) -- (lifting)
		if ok then return true end
		if why == "not ready" then return false end
	end
	return false
end
function d.leave(player) MachineService.LeavePlayer(player) end
function d.race(player, on)
	if not on then FirstNed.Stop(player) elseif not FirstNed.Start(player) then warn("[FirstMinuteServer] no race for " .. player.Name) end
end
function d.racing(player) return player:GetAttribute("NedReps") ~= nil end
function d.buy(player)
	local data = PlayerData.Get(player)
	if data and Bars.Owned(data) == 0 then PlayerData.BuyBar(player, Bars.List[1].id) end
end
function d.over(player) PlayerData.SetFlag(player, "firstOver", true) end
function d.show(player, step)
	player:SetAttribute("FirstStep", if step ~= "Done" then step else nil)
	player:SetAttribute("FirstMinute", if step ~= "Done" then true else nil)
	pcall(Analytics.FirstStep, player, step)
end

local states, calls = {}, {}
local function join(player, data)
	if states[player] or not player.Parent then return end
	-- before FirstMinute: the client reads it the moment the switch comes on (FirstReps is money's, set at the join too)
	player:SetAttribute("FirstButtons", if type(data.onboarding.firstButtons) == "string" then data.onboarding.firstButtons else "")
	states[player] = Core.Join(player, os.clock(), d)
	if not states[player] then player:SetAttribute("FirstButtons", nil) return end
	player.CharacterAdded:Connect(function() if states[player] then Core.Respawned(states[player]) end end)
end
-- (money's group is set in PlayerData before Loaded fires)
PlayerData.Loaded:Connect(join)
for _, player in ipairs(Players:GetPlayers()) do
	local data = PlayerData.Get(player)
	if data then task.spawn(join, player, data) end
end
Players.PlayerRemoving:Connect(function(player) states[player], calls[player] = nil, nil end)

remote.OnServerEvent:Connect(function(player, event, id)
	local s, now = states[player], os.clock()
	if not s then return end
	local c = calls[player]
	if not c or now - c.t > 1 then c = { t = now, n = 0 } calls[player] = c end
	c.n += 1
	if c.n > 10 then return end
	if event == "met" then
		local have = player:GetAttribute("FirstButtons") or ""
		if type(id) == "string" and BUTTONS[id] and not string.find("," .. have .. ",", "," .. id .. ",", 1, true) then
			have = if have == "" then id else have .. "," .. id
			player:SetAttribute("FirstButtons", have)
			PlayerData.SetFlag(player, "firstButtons", have)
		end
		return
	end
	Core.Say(player, s, event, now, d)
end)

while true do
	for player, s in pairs(states) do
		if PlayerData.Get(player) then
			local ok, err = pcall(Core.Tick, player, s, os.clock(), d)
			if not ok then -- never keep a child in a broken first minute
				warn("[FirstMinuteServer] " .. tostring(err))
				d.show(player, "Done")
				states[player] = nil
			elseif s.step == "Done" then
				states[player] = nil
			end
		end
	end
	task.wait(0.2)
end
]====] },
	{ "StarterPlayer.StarterPlayerScripts", "FirstMinuteClient", "LocalScript", [====[
-- THE FIRST MINUTE, CLIENT (onboarding, 26 Dec; offline). LocalScript, goes to StarterPlayerScripts.FirstMinuteClient.
-- Shows what the server's FirstStep says, with lifting's FirstLift / FirstRace, menus' First, auras' FirstMinuteFX.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if player:GetAttribute("FirstMinute") ~= true then player:GetAttributeChangedSignal("FirstMinute"):Wait() end -- (all others: nothing is loaded)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FirstMinute")
local First = require(Shared.UI.IconMenus.First)
local FirstLift = require(Shared.FirstLift)
local FirstRace = require(Shared.FirstRace)
local FX = require(Shared.VFX.FirstMinuteFX)
local GrowthFX = require(Shared.VFX.GrowthFX)
local ClientData = require(Shared.ClientData)
local Bars = require(Shared.Config.Bars)
local Config = require(Shared.Config.FirstMinute)
local Machines = require(Shared.Config.Machines)
local UIBus = require(Shared.UI.UIBus)

local win = nil -- what money's server says at the win in the race: { coins = really paid, total }. Nil when Ned was beaten with F: the old card shows then
local turn = 0 -- goes up with every step: a scene that is still waiting sees that it is over
local function step(): string? return player:GetAttribute("FirstStep") end
local function say(event: string, id: string?) remote:FireServer(event, id) end
local function pause(on: boolean) player:SetAttribute("FirstMinutePause", if on then true else nil) end
local function onMachine(): boolean return player:GetAttribute("OnMachine") == true end
local function reps(): number return tonumber(player:GetAttribute("FirstReps")) or 0 end
local function myBench(): Model?
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId and m:GetAttribute("MachineId") == "FlatBench" then return m end
	end
	return nil
end
local function canLift(): boolean -- (on a treadmill the big LIFT would do nothing)
	if not onMachine() then return false end
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId then
			local def = Machines.ById[m:GetAttribute("MachineId")]
			return def ~= nil and def.trains ~= "Stamina"
		end
	end
	return false
end
-- the server counts a rep when it begins; its scene waits until the bar is really up
local function landed()
	if not onMachine() then return end
	local up, t0 = false, os.clock()
	local link = FirstLift.Landed.Event:Connect(function() up = true end)
	while not up and os.clock() - t0 < 0.8 do task.wait() end
	link:Disconnect()
end
local function sleep(seconds: number, mine: number): boolean task.wait(seconds) return turn == mine end

-- Ned beside his bench: points at you and laughs. A copy only you see (the race makes its own afterwards)
local function nedLaughs(bench: Model, mine: number)
	local npcs = workspace:FindFirstChild("NPCs")
	local real = npcs and npcs:FindFirstChild("NoodleNed")
	local at, character = FirstRace.Bench(bench), player.Character
	local head = character and character:FindFirstChild("Head")
	if not (real and at and head) then return end
	local was = real.Archivable
	real.Archivable = true
	local ned = real:Clone()
	real.Archivable = was
	local root, hip = ned:FindFirstChild("HumanoidRootPart"), ned:FindFirstChildOfClass("Humanoid")
	if not (root and hip) then ned:Destroy() return end
	for _, x in ipairs(ned:GetDescendants()) do
		if x:IsA("ProximityPrompt") or x:IsA("BaseScript") or x:IsA("BillboardGui") then x:Destroy()
		elseif x:IsA("BasePart") then x.Anchored, x.CanCollide = false, false end
	end
	root.Anchored = true
	local exit = (at:GetPivot() * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)).Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)
	ned:PivotTo(CFrame.lookAt(exit, Vector3.new(head.Position.X, exit.Y, head.Position.Z)))
	ned.Name, ned.Parent = "FirstMinuteNedLaughs", workspace
	local t0 = os.clock()
	local function turnJoint(part: string, joint: string, cf: CFrame)
		local p = ned:FindFirstChild(part)
		local j = p and p:FindFirstChild(joint)
		if j then j.Transform = cf end
	end
	local link = RunService.Stepped:Connect(function()
		local t = os.clock() - t0
		local up, shake = math.min(t / 0.25, 1), math.sin(t * 22)
		turnJoint("RightUpperArm", "RightShoulder", CFrame.Angles(math.rad(90 * up), 0, 0)) -- the arm points straight at you
		turnJoint("LeftUpperArm", "LeftShoulder", CFrame.Angles(math.rad(35 * up), 0, math.rad(-25 * up))) -- a hand at his belly
		turnJoint("UpperTorso", "Waist", CFrame.Angles(math.rad(-6 + 4 * shake), 0, 0))
		turnJoint("Head", "Neck", CFrame.Angles(math.rad(8 + 5 * shake), 0, 0))
	end)
	task.wait(0.3)
	FirstLift.Say("Laugh")
	local ends = os.clock() + 1.9
	while turn == mine and os.clock() < ends do task.wait() end
	link:Disconnect()
	ned:Destroy()
end

local function liftButton() -- LIFT is there while a child can lift
	local s = step()
	if (s == "Bench" or s == "Race" or (s == "Ned" and not myBench())) and canLift() then First.Lift() elseif s ~= "Ready" then First.LiftAway() end
end

local play = {}
function play.Bench()
	pause(false)
	First.Fill(math.min(reps() / Config.Reps, 1))
	liftButton()
end
function play.Ready(mine)
	pause(true)
	landed()
	if turn ~= mine then return end
	First.Fill(1)
	First.Grow(function() say("grow") end)
end
function play.Grow(mine)
	pause(true)
	First.LiftAway()
	First.Count(nil)
	First.Fill(nil)
	local t0 = os.clock()
	while onMachine() and os.clock() - t0 < 2 do task.wait() end
	if not sleep(0.25, mine) then return end
	GrowthFX.Play({ first = true, onGrow = function() ReplicatedStorage.Remotes.PlayerAction:FireServer("GrowthSpurt") end })
	GrowthFX.WaitDone()
	if turn == mine then say("grown") end
end
function play.Ned(mine)
	pause(true)
	First.LiftAway()
	First.Fill(nil)
	First.Count(nil)
	local bench = myBench()
	while turn == mine and not (bench and onMachine()) do -- walked off: the tutorial's arrow leads to the real Ned, or they lie down again
		pause(false) -- (free meanwhile: other machines work, and the old arrow only shows without the pause)
		liftButton()
		task.wait(0.2)
		bench = myBench()
	end
	pause(true)
	First.LiftAway()
	if turn ~= mine or not sleep(0.4, mine) then return end
	nedLaughs(bench :: Model, mine)
	if turn == mine then say("shown") end
end
function play.Race()
	local bench = myBench()
	if not bench or not FirstRace.Start(bench) then
		pause(false)
		if bench then say("noBench") end -- (not on a bench: the server sees that by itself)
		return
	end
	First.Hold(0.4)
	pause(false)
	liftButton()
end
function play.Walk()
	pause(false)
	First.LiftAway()
	First.Count(nil)
end
function play.Coins(mine)
	pause(true)
	First.LiftAway()
	landed()
	if turn ~= mine then return end
	if player:GetAttribute("OnMachine") == true then First.Shout("YOU WIN!", 1.8) end -- (with F the old win card says it)
	local npcs = workspace:FindFirstChild("NPCs")
	local ned = workspace:FindFirstChild("FirstRaceNed") or (npcs and npcs:FindFirstChild("NoodleNed"))
	task.wait(0.2) -- (the counter comes up at 0 first; the win's message is here by now too)
	if turn ~= mine then return end
	local shown = win ~= nil and FX.NedLoses(player.Character, ned, { coins = win.coins, counter = UIBus.CoinPill, onCoin = UIBus.CoinCount, done = function() if turn == mine then say("counted") end end })
	if not shown and sleep(1.8, mine) then say("counted") end
end
function play.Shop(mine)
	local bar = Bars.List[1]
	pause(onMachine()) -- still tapping from the race: for a moment a tap beside the card is no rep. After it, two reps close the card
	First.Card({ name = "Power Bar", art = "barbell", price = bar.price, buy = function(): boolean
		say("buy")
		local t0 = os.clock()
		while os.clock() - t0 < 4 do
			if Bars.Owned(ClientData.Get()) >= 1 then return true end
			task.wait(0.1)
		end
		return false
	end })
	if sleep(3, mine) then pause(false) end
end
function play.Done()
	pause(false)
	FirstRace.Stop()
	First.Card(nil)
	First.Clear()
	FX.Clear()
end

-- one broken scene must never hold the child: the taps come back, the server's limits go on, and GROW (no limit) is tried again
local show
function show()
	turn += 1
	local mine, name = turn, step() or "Done"
	if name ~= "Shop" then First.Card(nil) end
	task.spawn(function()
		local ok, err = pcall(play[name] or play.Done, mine)
		if not ok then
			warn("[FirstMinuteClient] " .. name .. ": " .. tostring(err))
			if turn == mine then pause(false) end
			if name == "Ready" and sleep(1, mine) then show() end
		end
	end)
end

FirstRace.Watch(First.Race)
ReplicatedStorage.Remotes:WaitForChild("BossBanner").OnClientEvent:Connect(function(kind, info) if kind == "NedRace" then win = info end end)
First.Met.Event:Connect(function(id) say("met", id) end)
player:GetAttributeChangedSignal("FirstMinuteGlow"):Connect(function() First.Good(player:GetAttribute("FirstMinuteGlow") == true) end)
player:GetAttributeChangedSignal("OnMachine"):Connect(liftButton)
player:GetAttributeChangedSignal("FirstReps"):Connect(function()
	if step() == "Bench" then First.Fill(math.min(reps() / Config.Reps, 1)) end
end)
FirstLift.Landed.Event:Connect(function(n, big)
	FX.Rep(player.Character, { n = n, good = big == true })
	if step() == "Bench" or (step() == "Ready" and n <= Config.Reps) then First.Count(n, big == true or n == 1) end
end)
player:GetAttributeChangedSignal("FirstStep"):Connect(show)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() if player:GetAttribute("FirstMinute") ~= true then show() end end)
task.spawn(FX.Warm)
UIBus.WaitForMenu()
task.wait(0.6) -- (the old tutorial's TutorialStart goes first: it moves a new player to the start spot, then comes the bench)
show()
say("ready")
]====] },
}
local function at(path) local x = game for part in path:gmatch("[^.]+") do x = x:FindFirstChild(part) or error("not found: " .. path) end return x end
local sources, order, report, faults = {}, {}, {}, {}
for i, e in EDITS do
	local script = at(e[1])
	if not sources[script] then sources[script] = script.Source table.insert(order, script) end
	local from, to = e[2], e[3]
	if MODE == "undo" then from, to = to, from end
	local a, b = sources[script]:find(from, 1, true)
	if not a then table.insert(faults, "edit " .. i .. " " .. script.Name .. ": text not found")
	elseif sources[script]:find(from, b + 1, true) then table.insert(faults, "edit " .. i .. " " .. script.Name .. ": text found twice")
	else sources[script] = sources[script]:sub(1, a - 1) .. to .. sources[script]:sub(b + 1) end
end
for _, s in order do
	local ok, err = loadstring(sources[s]) if not ok then table.insert(faults, s.Name .. " does not compile: " .. tostring(err)) end
	table.insert(report, s.Name .. " " .. #s.Source .. " -> " .. #sources[s])
end
for _, n in NEW do
	local ok, err = loadstring(n[4]) if not ok then table.insert(faults, n[2] .. " does not compile: " .. tostring(err)) end
	if MODE ~= "undo" and at(n[1]):FindFirstChild(n[2]) then table.insert(faults, n[2] .. " is already there") end
end
if #faults > 0 then return MODE .. ": NOTHING CHANGED. " .. table.concat(faults, " | ") end -- all or nothing
if MODE ~= "dry" then
	for _, s in order do game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return sources[s] end) end
	for _, n in NEW do
		local old = at(n[1]):FindFirstChild(n[2])
		if MODE == "undo" then if old then old:Destroy() end
		else local m = Instance.new(n[3]) m.Name, m.Source = n[2], n[4] m.Parent = at(n[1]) end
	end
end
return MODE .. " ok: " .. table.concat(report, ", ")
