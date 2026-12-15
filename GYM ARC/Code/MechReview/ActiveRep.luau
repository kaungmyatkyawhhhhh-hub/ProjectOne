-- ActiveRep (ReplicatedStorage.Shared.UI.ActiveRep), 15 Dec 2026, mechanics review 2 P1 #1: OPTIONAL ACTIVE REPS.
-- Every rep is a normal rep. If you want more, tap (click / Space / R2 / a screen tap: the same tap that lifts) as the bar
-- locks out: GOOD = +15% EXP and 5% of the rep's stamina back, PERFECT = +35% and 10% back; PERFECT in a row adds +3% each
-- (at most +15%). A miss or no tap costs nothing. The SERVER judges (MachineService activeTiming: the gap between this
-- rep's Lift and the RepTiming tap reaching it, against the lockout time sent with the Lift), so a client claim does nothing.
-- LOADLINE and calm: one slim line low in the middle that shows only for the last half second before each lockout (a chalk
-- tick sliding into an ember notch), and one small word after it ("Perfect", "Perfect x3", "Good"); a crisp tick on
-- PERFECT only. Never in the tutorial, on cardio / Strongman stations, during a PR attempt or another moment.
-- MachineClient (at Luau's 200-local limit) calls Start / Tap / Cost inline.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Intensity = require(Shared.Config.Intensity)
local Stamina = require(Shared.Config.Stamina)
local Gains = require(Shared.Config.Gains)
local Loadline = require(Shared.UI.Loadline)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local ClientData = require(Shared.ClientData)

local T = Intensity.Timing
local C = Loadline.Colors
local player = Players.LocalPlayer

local ActiveRep = {}
local ui = nil   -- { gui, holder, track, zone, sweet, tick, word, scale }
local run = nil  -- { model, seq, t0, lock, tapped }
local lastTap = 0
local wordToken = 0

-- (the server's own tutorial rule: MachineService inTutorial)
local Onboarding = require(Shared.Config.Onboarding)
local function tutorial(): boolean
	if RunService:IsStudio() and workspace:GetAttribute("TestActiveReps") == true then return false end -- (Studio test switch)
	local data = ClientData.Get()
	local ob = data and data.onboarding
	return type(ob) == "table" and (tonumber(ob.tutorialStep) or Onboarding.Done) < Onboarding.Done
end

local function eligible(machine): boolean
	if not machine or machine.trains == "Stamina" or machine.strongman then return false end
	if tutorial() then return false end
	local ok, PRAttempt = pcall(require, Shared.UI.PRAttempt)
	if ok and PRAttempt.Active and PRAttempt.Active() then return false end
	return true
end

local W, H = 190, 8 -- mockup px
local function build()
	if ui then return end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "ActiveRep", false, true, 11
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	local root = Kit.Root(gui, "ActiveRepRoot")
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.AnchorPoint = "Holder", 1, Vector2.new(0.5, 1)
	holder.Position, holder.Size = UDim2.new(0.5, 0, 1, -96), UDim2.fromOffset(W, 34)
	holder.Parent = root
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local function rescale() scale.Scale = Kit.HudScale(1, 11) end
	rescale()
	Kit.OnScale(rescale)
	local track = Instance.new("Frame")
	track.Name, track.AnchorPoint, track.Position, track.Size = "Track", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, 0), UDim2.fromOffset(W, H)
	track.BackgroundColor3, track.BackgroundTransparency, track.BorderSizePixel = C.Carbon, 0.15, 0
	track.Parent = holder
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Transparency = C.Seam, 1, 0
	stroke.Parent = track
	local zone = Instance.new("Frame") -- GOOD
	zone.Name, zone.BorderSizePixel, zone.BackgroundColor3, zone.BackgroundTransparency = "Good", 0, C.Ember, 0.55
	zone.AnchorPoint, zone.Size = Vector2.new(0.5, 0.5), UDim2.new(0, 10, 1, 0)
	zone.Parent = track
	local sweet = Instance.new("Frame") -- PERFECT
	sweet.Name, sweet.BorderSizePixel, sweet.BackgroundColor3, sweet.BackgroundTransparency = "Perfect", 0, C.Ember, 0
	sweet.AnchorPoint, sweet.Size = Vector2.new(0.5, 0.5), UDim2.new(0, 4, 1, 0)
	sweet.Parent = track
	local tick = Instance.new("Frame")
	tick.Name, tick.BorderSizePixel, tick.BackgroundColor3 = "Tick", 0, C.Chalk
	tick.AnchorPoint, tick.Size = Vector2.new(0.5, 0.5), UDim2.new(0, 3, 1, 6)
	tick.Position = UDim2.fromScale(0, 0.5)
	tick.Parent = track
	local word = Instance.new("TextLabel")
	word.Name, word.BackgroundTransparency, word.AnchorPoint = "Word", 1, Vector2.new(0.5, 1)
	word.Position, word.Size = UDim2.new(0.5, 0, 1, -(H + 4)), UDim2.fromOffset(W, 20)
	word.FontFace, word.TextSize, word.TextColor3, word.Text = Loadline.Fonts.Heading, 15, C.Chalk, ""
	word.TextTransparency = 1
	word.Parent = holder
	ui = { gui = gui, holder = holder, track = track, zone = zone, sweet = sweet, tick = tick, word = word, stroke = stroke }
	track.Visible = false
end

local function say(text: string, color: Color3)
	if not ui then return end
	wordToken += 1
	local token = wordToken
	ui.word.Text, ui.word.TextColor3, ui.word.TextTransparency = text, color, 0
	task.delay(0.75, function()
		if token ~= wordToken or not ui then return end
		local t0 = os.clock()
		while token == wordToken and os.clock() - t0 < 0.25 do
			ui.word.TextTransparency = (os.clock() - t0) / 0.25
			RunService.Heartbeat:Wait()
		end
		if token == wordToken then ui.word.TextTransparency = 1 end
	end)
end

-- the track: from the window's start (lockout - Lead) to its end (lockout + Good)
local function draw(now: number)
	if not ui then return end
	if not run or run.tapped then ui.track.Visible = false return end
	local dt = now - run.t0
	local from, to = run.lock - T.Lead, run.lock + T.Good
	if dt < from or dt > to then ui.track.Visible = false return end
	ui.track.Visible = true
	local span = to - from
	local lockX = (run.lock - from) / span
	ui.zone.Position = UDim2.fromScale(lockX, 0.5)
	ui.zone.Size = UDim2.new(T.Good * 2 / span * 0.999, 0, 1, 0)
	ui.sweet.Position = UDim2.fromScale(lockX, 0.5)
	ui.sweet.Size = UDim2.new(T.Perfect * 2 / span, 0, 1, 0)
	ui.tick.Position = UDim2.fromScale(math.clamp((dt - from) / span, 0, 1), 0.5)
end
RunService.RenderStepped:Connect(function() if run then draw(os.clock()) end end)

-- beginRep: this rep's number and its lockout (seconds from now)
function ActiveRep.Start(model, seq: number, lockAt: number, machine)
	if not eligible(machine) then run = nil if ui then ui.track.Visible = false end return end
	build()
	run = { model = model, seq = seq, t0 = os.clock(), lock = math.clamp(lockAt, T.MinLock, T.MaxLock), tapped = false }
end

function ActiveRep.Stop()
	run = nil
	if ui then ui.track.Visible = false end
end

-- tryLift: a tap. The first tap inside the window is the timing tap (sent once per rep); a tap right after another tap
-- (a masher) forfeits this rep's window.
function ActiveRep.Tap(machine)
	local now = os.clock()
	local prev = lastTap
	lastTap = now
	if not run or run.tapped or not eligible(machine) then return end
	local dt = now - run.t0
	if dt < run.lock - T.Lead then return end -- too early: a plain (queued) tap
	run.tapped = true
	if ui then ui.track.Visible = false end
	if now - prev < 0.3 then return end -- mashing: no judgement
	pcall(function() ReplicatedStorage.Remotes.MachineAction:FireServer("RepTiming", run.seq) end)
end

-- canAffordRep: the rep's stamina at this INTENSITY (the server's rule: the working weight's rep x the level)
function ActiveRep.Cost(machine, cost: number, work: number, tierIndex: number, loaded: number?): number
	if not machine or machine.trains == "Stamina" or machine.strongman then return cost end
	if tutorial() then return cost end
	local data = ClientData.Get()
	local workTier = machine.tiers[work]
	if not data or not workTier or (workTier.weight or 0) <= 0 then return cost end
	local weight = loaded or (machine.tiers[tierIndex] and machine.tiers[tierIndex].weight) or workTier.weight
	local pr = player:GetAttribute("PRAttemptArmed") == true -- (MachineService: the chosen PR ATTEMPT)
	local key = Intensity.Of(weight / workTier.weight, pr)
	local base
	if machine.plateKind == "Bar" and not machine.dumbbell then
		base = Stamina.SingleLoad(machine, work, data.growthSpurts, workTier.weight, player:GetAttribute("MaxStamina") or Stamina.Max)
	else
		base = Stamina.RepCost(machine.staminaCost, data.growthSpurts) * Gains.StaminaTempo
	end
	return base * Intensity.Get(key).stamina
end

-- the server's verdict
task.spawn(function()
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RepTiming", 30)
	if not remote then return end
	remote.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then return end
		build()
		if info.grade == "Perfect" then
			local n = tonumber(info.streak) or 1
			say(if n >= 2 then "Perfect x" .. n else "Perfect", C.Chalk)
			pcall(Audio.Play2D, "GoodLift", { volume = 0.45 })
			if ui and not Loadline.Reduced() then
				ui.stroke.Color = C.Chalk
				task.delay(0.18, function() if ui then ui.stroke.Color = C.Seam end end)
			end
		elseif info.grade == "Good" then
			say("Good", C.Ash)
		end
	end)
end)

return ActiveRep
