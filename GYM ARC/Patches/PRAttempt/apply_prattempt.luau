-- apply PR ATTEMPT (batch 3 #7, with the batch-3 kid-sim fixes). DRY = true: checks anchors + compiles, changes nothing.
local DRY = true -- set false to apply
local SES = game:GetService("ScriptEditorService")
local RS, SSS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("ServerStorage")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local out = {}
local function compile(name, code) local f, e = loadstring(code) table.insert(out, name .. (if f then " compiles" else " COMPILE ERROR " .. tostring(e))) return f ~= nil end
local function once(s, a, label) local i = string.find(s, a, 1, true) assert(i and not string.find(s, a, i + 1, true), label .. ": anchor missing or not unique") return i end
local MOD = [==[-- PRAttempt (ReplicatedStorage.Shared.UI.PRAttempt), 10 Dec 2026, owner-approved feature, batch 3 #7.
-- The PR ATTEMPT moment: the first MANUAL lift of a weight in a plate tier this player has never attempted (a newly owned
-- plate) on ANY machine. The camera eases in, then a 5 s "LOCK IT OUT!": every tap (the same tap that lifts) pushes the
-- bar up; full = it locks out, the camera eases back and the real rep goes to the server (its NEW PR banner, sound and
-- sparkle are the existing showPersonalRecord). Not full = the TOO HEAVY drop, then a plain lift: nothing is lost.
-- Owner rule (10 Dec: "new features = not always good"): at most once per plate tier per PLAYER (data.prAttemptTiers,
-- tiers 2..8, so <= 7 in the whole game), never under Auto Train / Auto Rep, never in the tutorial or the first 3 min,
-- only through the shared moment gate (UIBus.MomentFree), and NO new HUD piece: the words go in the card's own Reps line
-- and the fill is the bar in the lifter's hands. Sim: Calc/pr_attempt_sim.py (+0.2 a tap, -0.02/s, 5 s from the first
-- tap: 98.6% of normal tappers, 76% of lazy ones; a miss is just a normal lift).
-- MachineClient is at Luau's 200-local limit: it calls PRAttempt.Hook(...) inline from beginRep (one line, no local).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Machines = require(Shared.Config.Machines)
local PlateTiers = require(Shared.Config.PlateTiers)
local ClientData = require(Shared.ClientData)
local UIBus = require(Shared.UI.UIBus)
local Theme = require(Shared.UI.Theme)
local Audio = require(Shared.Audio)

local player = Players.LocalPlayer

local PRAttempt = {}
PRAttempt.PerTap = 0.2       -- fill per tap (about 5 taps)
PRAttempt.Drain = 0.02       -- fill lost per second
PRAttempt.Window = 5         -- seconds, counted from the first tap (reading time never counts)
PRAttempt.NoTapGiveUp = 6    -- no tap at all in this long: a quiet miss
PRAttempt.SessionStart = 180 -- nothing in the first 3 min of a session
PRAttempt.ZoomFov = 0.84     -- the camera eases in to this share of its FOV

local active = nil           -- the running attempt
local lastAttemptAt = -math.huge -- (kid sims V5) at most one per 3 min
PRAttempt.Gap = 180
local doneLocal = {}         -- tiers fired this session (the server saves them; ClientData may lag a moment)

local function tierKey(k: number): string return tostring(k) end

local function alreadyDone(k: number): boolean
	if doneLocal[k] then return true end
	local saved = (ClientData.Get() or {}).prAttemptTiers
	return type(saved) == "table" and (saved[tierKey(k)] == true or saved[k] == true)
end

-- the plate tier this lift would make a NEW record in, or nil
local function attemptTier(cur, tierIndex: number): number?
	local machine = cur and cur.machine
	if not machine or machine.trains == "Stamina" or not machine.plateBase then return nil end
	local tier = machine.tiers[tierIndex]
	local k = tier and tonumber(tier.plateTier)
	if not k or k < 2 then return nil end
	local data = ClientData.Get()
	if type(data) ~= "table" or PlateTiers.Owned(data) < k then return nil end
	local progress = data.machines and data.machines[machine.id]
	if tierIndex <= ((progress and progress.best) or 1) then return nil end -- not a record
	local level = data.muscles and data.muscles[machine.muscles[1].id] and data.muscles[machine.muscles[1].id].level or 1
	if tierIndex > Machines.UsableTier(machine, progress, level, PlateTiers.Access(data)) then return nil end -- over the working max: no record
	if alreadyDone(k) then return nil end
	return k
end

local function readoutLine(): TextLabel?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local readout = gui and gui:FindFirstChild("LiftReadout", true)
	local line = readout and readout:FindFirstChild("Reps")
	return if line and line:IsA("TextLabel") then line else nil
end

local function zoom(on: boolean, base: number?)
	local cam = workspace.CurrentCamera
	if not cam or (Theme.ReducedMotion and Theme.ReducedMotion()) then return end
	local goal = if on then (base or cam.FieldOfView) * PRAttempt.ZoomFov else base
	if not goal then return end
	TweenService:Create(cam, TweenInfo.new(if on then 0.6 else 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { FieldOfView = goal }):Play()
end

-- the bar follows the fill while the attempt runs (FEEL.MaxOutDepth: 1 = down at the chest, 0 = locked out)
local function wrapDepth(FEEL)
	if FEEL.PRAttemptWrapped then return end
	FEEL.PRAttemptWrapped = true
	local base = FEEL.MaxOutDepth
	FEEL.MaxOutDepth = function(state, now)
		if state.prAttempt and not state.result then
			local down = FEEL.MaxOutSmooth(math.clamp((now - state.start) / 0.7, 0, 1)) -- take it down first
			local target = 1 - state.fill * 0.85 + 0.04 * math.sin(now * 9) * (1 - state.fill)
			state.shown = (state.shown or 1) + (math.min(down, target) - (state.shown or 1)) * 0.25
			return math.clamp(state.shown, 0, 1), "press", 0.5
		end
		return base(state, now)
	end
end

local function finish(run, ok: boolean)
	if active ~= run then return end
	active = nil
	local state = run.state
	if run.repState[run.model] == state then
		state.from = state.shown or 0.5
		state.result, state.resAt = (if ok then "ok" else "fail"), os.clock()
		if not ok then state.tooHeavy = true end -- the existing drop + back to the rack
	end
	local line = readoutLine()
	if line then line.Text = if ok then "LOCKED OUT!" else "So close!" end
	if not ok then pcall(Audio.PlayUI, "Denied") end
	-- the gate stays held through the result: the camera back on a miss; on a lift, the real rep's NEW PR banner (~2.6 s)
	UIBus.OwnMomentUntil = os.clock() + (if ok then 0.55 + 0.9 + 3.2 else 1.4 + 0.8)
	task.delay(if ok then 0.55 else 1.4, function()
		zoom(false, run.fov)
		if line and run.lineText then line.Text = run.lineText end
		if ok and run.again then
			task.delay(0.9, function() -- after the lockout's "done" (1.3 s) clears the bar state
				-- the real rep: the server's record -> the existing NEW PERSONAL RECORD banner, sound, sparkle
				local okRun, err = pcall(run.again)
				if not okRun then warn("[PRAttempt] rep:", err) end
			end)
		end
	end)
end

-- MachineClient.beginRep calls this before a manual rep. true = PRAttempt took this tap (the rep waits).
function PRAttempt.Hook(cur, tierIndex: number, FEEL, repState, again, autoOn: boolean?): boolean
	if active then
		if cur and active.model == cur.model then
			if not active.firstTap then active.firstTap = os.clock() end
			active.state.fill = math.min(1, active.state.fill + PRAttempt.PerTap)
			if active.state.fill >= 1 then finish(active, true) end
			return true
		end
		finish(active, false)
		return false
	end
	if autoOn or player:GetAttribute("AutoLiftOn") == true then return false end
	if time() < PRAttempt.SessionStart then return false end
	if (UIBus.TutorialRunning and UIBus.TutorialRunning()) or (UIBus.InTutorial and UIBus.InTutorial()) then return false end
	if os.clock() - lastAttemptAt < PRAttempt.Gap then return false end
	if not cur or not cur.model or repState[cur.model] then return false end
	local k = attemptTier(cur, tierIndex)
	if not k then return false end
	if not UIBus.MomentFree("PRAttempt", true) then return false end -- another moment holds the screen: a plain lift, stays armed
	UIBus.TakeMoment("PRAttempt")
	-- (batch 3 kid sims: "it isn't a moment") an own-action MOMENT: UIBus.MomentOn / MomentBusy are true until its result
	-- has shown, so RANK UP, the perfect window, toasts and cards wait (UIBus.OwnMomentUntil, patched into MomentOn)
	UIBus.OwnMomentUntil = os.clock() + 15
	lastAttemptAt = os.clock()
	for i = 2, k do doneLocal[i] = true end -- (the server marks the lower tiers too: a veteran gets one, not a flurry)
	pcall(function() ReplicatedStorage.Remotes.MachineAction:FireServer("PRAttempt", k) end) -- saves it; tells people nearby (tier 4+)

	wrapDepth(FEEL)
	local state = { maxOut = true, prAttempt = true, fill = 0, start = os.clock(), model = cur.model, shake = true, lockedOut = true, family = "None" }
	repState[cur.model] = state
	local cam = workspace.CurrentCamera
	local run = { model = cur.model, state = state, repState = repState, again = again, startedAt = os.clock(), fov = cam and cam.FieldOfView }
	active = run
	zoom(true, run.fov)
	local line = readoutLine()
	if line then run.lineText = line.Text end
	pcall(Audio.PlayUI, "Click")

	task.spawn(function()
		local last = os.clock()
		while active == run do
			local now = os.clock()
			local dt = now - last
			last = now
			if run.firstTap then state.fill = math.max(0, state.fill - PRAttempt.Drain * dt) end
			if line then line.Text = "LOCK IT OUT! " .. math.floor(state.fill * 100 + 0.5) .. "%" end
			UIBus.TakeMoment("PRAttempt") -- hold the gate while it runs
			if repState[run.model] ~= state then finish(run, false) break end -- left the machine / something else took the bar
			if (run.firstTap and now - run.firstTap > PRAttempt.Window) or (not run.firstTap and now - run.startedAt > PRAttempt.NoTapGiveUp) then
				finish(run, false)
				break
			end
			RunService.Heartbeat:Wait()
		end
	end)
	return true
end

function PRAttempt.Active(): boolean return active ~= nil end

return PRAttempt
]==]
local ALERT = [==[-- PRAttemptAlertClient (10 Dec 2026, batch 3 #7): "Name is attempting 875 LB!" for people near a PR ATTEMPT
-- (Shared.UI.PRAttempt; the server sets the lifter's "PRAttempt" attribute = "875 LB|time", plate tier 4+ only).
-- Owner rule (10 Dec: no overstimulation): small and rare: a normal queued toast (Notify waits for moments and the top
-- banner), only within 40 studs, at most one every 5 min for the viewer, never in the tutorial or the first 3 min.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Notify = require(Shared.UI:WaitForChild("Notify"))
local UIBus = require(Shared.UI:WaitForChild("UIBus"))
local Theme = require(Shared.UI:WaitForChild("Theme"))

local player = Players.LocalPlayer
local RANGE, GAP, SESSION_START = 40, 300, 180
local lastShown = -math.huge

local function root(p: Player): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function watch(other: Player)
	if other == player then return end
	other:GetAttributeChangedSignal("PRAttempt"):Connect(function()
		local value = other:GetAttribute("PRAttempt")
		if type(value) ~= "string" then return end
		local weight = string.split(value, "|")[1]
		if weight == "" or os.clock() - lastShown < GAP or time() < SESSION_START then return end
		if (UIBus.TutorialRunning and UIBus.TutorialRunning()) or (UIBus.InTutorial and UIBus.InTutorial()) then return end
		local a, b = root(player), root(other)
		if not a or not b or (a.Position - b.Position).Magnitude > RANGE then return end
		lastShown = os.clock()
		Notify.Toast(other.DisplayName .. " is attempting " .. weight .. "!", nil, "dumbbell", Theme.Colors.Gold, "prattempt")
	end)
end

for _, other in ipairs(Players:GetPlayers()) do watch(other) end
Players.PlayerAdded:Connect(watch)
]==]
local ACT = [==[	-- (10 Dec, batch 3 #7, owner-approved PR ATTEMPT: Shared.UI.PRAttempt) once per plate tier per PLAYER: saved in
	-- data.prAttemptTiers["k"] (and every lower tier, so a veteran gets one, not a flurry); plate tier 4+ also tells the
	-- people nearby through the lifter's "PRAttempt" attribute (PRAttemptAlertClient: small, rare toast)
	PRAttempt = function(player, k)
		local session = sessions[player]
		local data = PlayerData.Get(player)
		if not session or not data or type(k) ~= "number" or k ~= k or k ~= math.floor(k) or k < 2 or k > #PlateTiersConfig.TotalGate then return end
		if PlateTiersConfig.Owned(data) < k then return end
		if type(data.prAttemptTiers) ~= "table" then data.prAttemptTiers = {} end
		if data.prAttemptTiers[tostring(k)] then return end
		for i = 2, k do data.prAttemptTiers[tostring(i)] = true end
		local machine = session.machine
		local progress = PlayerData.GetMachine(player, machine.id)
		local tierIndex = Machines.LiftTier(machine, progress, data.muscles[machine.muscles[1].id].level, PlateTiersConfig.Access(data))
		local tier = machine.tiers[tierIndex]
		if k >= 4 and tier and tonumber(tier.plateTier) == k then
			player:SetAttribute("PRAttempt", Machines.WeightText(tier) .. "|" .. math.floor(workspace:GetServerTimeNow()))
		end
	end,
]==]
local HOOK = [==[	if not auto and require(Shared.UI.PRAttempt).Hook(current, liftTier(current.machine), FEEL, repState, beginRep, autoTrialOn() or (player:GetAttribute("Pass_AutoLift") == true and player:GetAttribute("AutoLiftOn") == true)) then return end -- (10 Dec, batch 3 #7) PR ATTEMPT: once per plate tier per player
]==]
local UIB = [==[	if (UIBus.OwnMomentUntil or 0) > os.clock() then return true end -- (10 Dec, batch 3 #7) an own-action moment (PR ATTEMPT) holds the gate until its result has shown
]==]
local FOLD = [==[-- (10 Dec, batch 3 #7 + kid sims V8: "RANK UP alone is missed by 88% of kids 7 and under") a rank up that comes with a
-- NEW PR lift folds into the PR banner's line ("135 LB · RANK GOLD III"): no separate RANK UP card on that lift. The
-- first rank ("YOUR RANK") and rank ups without a fresh PR banner keep the card.
local lastPRAt = -math.huge
UIBus.PersonalRecord.Event:Connect(function() lastPRAt = os.clock() end)
local function foldIntoPR(): boolean
	local t0 = os.clock()
	while os.clock() - t0 < 1.2 and os.clock() - lastPRAt > 3 do task.wait(0.1) end
	if not waitingUp or waitingUp.first or os.clock() - lastPRAt > 3 then return false end
	local banner = playerGui:FindFirstChild("PersonalRecord", true)
	local info = banner and banner:IsA("GuiObject") and banner.Visible and banner:FindFirstChild("Info")
	if not (info and info:IsA("TextLabel")) then return false end
	local rank = LiftRanks.Get(waitingUp.to)
	local weight = string.match(info.Text, "^(.-)%s*·") or info.Text
	info.Text = weight .. " · RANK " .. string.upper(tostring(rank.name))
	waitingUp = nil
	return true
end

]==]
local mc, ms, dt = SPS.MachineClient, SSS.Server.MachineService, SSS.Server.DataTemplate
local ub, lr = RS.Shared.UI.UIBus, SPS.LiftRankClient
local new = {}
-- MachineClient: one line after the stamina check in beginRep
do local s = SES:GetEditorSource(mc) assert(not string.find(s, "PRAttempt", 1, true), "MachineClient already patched")
	local head = "\t\tif not auto then outOfStamina() end\n\t\treturn\n\tend\n"
	local i = once(s, head .. "\tlocal now = os.clock()\n\tif current.lastLockout", "MachineClient")
	local cut = i + #head - 1
	new[mc] = string.sub(s, 1, cut) .. HOOK .. string.sub(s, cut + 1) end
-- MachineService: the action, before Loadout
do local s = SES:GetEditorSource(ms) assert(not string.find(s, "PRAttempt", 1, true), "MachineService already patched")
	local i = once(s, "\t-- (owner, 6 Dec: \"completely remove that old system\") the lifter's own plates", "MachineService")
	new[ms] = string.sub(s, 1, i - 1) .. ACT .. string.sub(s, i) end
-- DataTemplate
do local s = SES:GetEditorSource(dt) assert(not string.find(s, "prAttemptTiers", 1, true), "DataTemplate already patched")
	local i = once(s, "\t\tmachines = {}, -- machineId", "DataTemplate")
	new[dt] = string.sub(s, 1, i - 1) .. "\t\tprAttemptTiers = {}, -- (10 Dec, batch 3 #7) plate tier (\"2\"..\"8\") -> true: its PR ATTEMPT moment has run (Shared.UI.PRAttempt)\n" .. string.sub(s, i) end
-- UIBus.MomentOn: the own-action moment
do local s = SES:GetEditorSource(ub) assert(not string.find(s, "OwnMomentUntil", 1, true), "UIBus already patched")
	local a = "function UIBus.MomentOn(): boolean\n\tif UIBus.MenuOpen then return true end\n"
	local i = once(s, a, "UIBus")
	new[ub] = string.sub(s, 1, i + #a - 1) .. UIB .. string.sub(s, i + #a) end
-- LiftRankClient: fold RANK UP into the NEW PR line
do local s = SES:GetEditorSource(lr) assert(not string.find(s, "foldIntoPR", 1, true), "LiftRankClient already patched")
	local a = "Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)\n\tif kind == \"LiftRankUp\""
	local i = once(s, a, "LiftRankClient")
	s = string.sub(s, 1, i - 1) .. FOLD .. string.sub(s, i)
	local b = "\t\t\twaitingUp = { to = tonumber(info.to) or 1, first = (waitingUp and waitingUp.first) or info.first == true }\n\t\tend\n\t\ttask.spawn(showRankUp)\n"
	local j = once(s, b, "LiftRankClient spawn")
	local nb = string.gsub(b, "\t\ttask%.spawn%(showRankUp%)\n$", "\t\ttask.spawn(function() if not foldIntoPR() then showRankUp() end end) -- (10 Dec, kid sims V8)\n")
	new[lr] = string.sub(s, 1, j - 1) .. nb .. string.sub(s, j + #b) end
local ok = true
for inst, code in pairs(new) do ok = compile(inst.Name, code) and ok end
ok = compile("PRAttempt", MOD) and ok
ok = compile("PRAttemptAlertClient", ALERT) and ok
if DRY or not ok then table.insert(out, if ok then "DRY RUN OK" else "NOT APPLIED") return table.concat(out, "\n") end
local backup = Instance.new("Folder") backup.Name = "PRAttempt_Before10Dec" backup.Parent = SS
for inst in pairs(new) do inst:Clone().Parent = backup end
for inst, code in pairs(new) do SES:UpdateSourceAsync(inst, function() return code end) end
local m = RS.Shared.UI:FindFirstChild("PRAttempt") or Instance.new("ModuleScript")
m.Name = "PRAttempt" m.Parent = RS.Shared.UI
SES:UpdateSourceAsync(m, function() return MOD end)
local l = SPS:FindFirstChild("PRAttemptAlertClient") or Instance.new("LocalScript")
l.Name = "PRAttemptAlertClient" l.Parent = SPS
SES:UpdateSourceAsync(l, function() return ALERT end)
table.insert(out, "APPLIED")
return table.concat(out, "\n")
