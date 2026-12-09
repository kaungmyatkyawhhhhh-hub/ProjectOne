-- PowerRing = PERFECT REP (10 Dec 2026, owner-approved core-loop feature; worker lift-fx). Replaces the 4 Dec POWER RING
-- (set's last rep, a ring closing onto the REP button), which went dormant when the REP button went (10 Dec). Same API, so
-- MachineClient (at Luau's 200-local limit) keeps its calls: Bind / Lockout (was StartSet) / Tap / Holding / TakeResult /
-- Cancel / SetSoft.
-- Now and then (every PerfectEveryMin..Max reps, random) a soft white glow flashes round your lift (the kit's ReadyGlow
-- 9-slice, centred on your chest, projected each frame) for PerfectWindow s. A tap / click / E / Space / R2 inside it (all go
-- through MachineClient's tryLift: the whole screen is the hit area) starts the next rep as a PERFECT REP: the server pays
-- that rep x Gains.PowerRing.Mult.PERFECT (PowerRingService checks it), white flash, "PERFECT!", crunch + ding, chalk burst.
-- Missing costs nothing (no words, no sound). Off in the tutorial, on the treadmill / Strongman stations, and while Auto Rep /
-- AUTO TRAIN lifts (auto never hits perfects). No bar on every rep, no new screen.
-- (10 Dec, founder: owner "new features ... can overstimulate them") no new HUD piece: the words go through MachineClient's
-- own gain pop (ctx.say, the "BIG REP!" pop); the window never opens over a moment (UIBus.MomentBusy). Anti-spam: it opens
-- only after a READY pause (no tap for PerfectReady s before it), so a masher never sees it; the first tap inside it is judged.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Gains = require(Shared.Config.Gains)
local UIConfig = require(Shared.Config.UI)
local Theme = require(Shared.UI.Theme)
local Audio = require(Shared.Audio)
local UIBus = require(Shared.UI.UIBus)
local New = Theme.New
local CFG = Gains.PowerRing

local PowerRing = {}

local WHITE = Color3.new(1, 1, 1)
local GLOW_SIZE = 230     -- px, the glow round the lift (phone: about a third of the screen height)
local SLICE_EDGE = 84     -- ReadyGlow's soft edge in source px (Config/UI, Kit.ReadyGlow)

local player = Players.LocalPlayer
local ctx = nil       -- MachineClient: { state = fn -> { machine, auto, afford } or nil, anchor = fn -> Vector3?, puff = fn, say = fn(text) }
local ui = nil        -- { gui, holder, glow, glowScale, burst }
local active = nil    -- { t0, done, result }
local pending = nil   -- "PERFECT" / "MISS" for the next rep's Lift
local repsSince = 0   -- reps since the last window
local nextAt = 0      -- this many reps start the next window
local stepConn = nil
local lastTap = 0     -- os.clock() of the last tap outside a window (the READY pause)
local lastPR = -math.huge -- (kid sims, 10 Dec) os.clock() of the last NEW PERSONAL RECORD banner

local function roll()
	nextAt = math.random(CFG.PerfectEveryMin, CFG.PerfectEveryMax)
end
roll()

local function build()
	if ui then return end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local gui = New("ScreenGui", { Name = "PerfectRep", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 12,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true, Parent = playerGui })
	local holder = New("Frame", { Name = "Holder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(GLOW_SIZE, GLOW_SIZE), Visible = false, Parent = gui })
	local function glowImage(name: string, z: number)
		return New("ImageLabel", { Name = name, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1), Image = UIConfig.ReadyGlow, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(110, 110, 146, 146),
			SliceScale = (GLOW_SIZE * 0.42) / SLICE_EDGE, ImageColor3 = WHITE, ImageTransparency = 1, ZIndex = z, Parent = holder })
	end
	ui = { gui = gui, holder = holder }
	ui.glow = glowImage("Glow", 2)
	ui.glowScale = New("UIScale", { Parent = ui.glow })
	ui.burst = glowImage("Burst", 3)
end

-- the glow sits on your chest (screen point of ctx.anchor), every frame while it shows
local function place(): boolean
	if not ui then return false end
	local at = ctx and ctx.anchor and ctx.anchor()
	local cam = Workspace.CurrentCamera
	if not at or not cam then return false end
	local p, onScreen = cam:WorldToViewportPoint(at)
	if not onScreen then return false end
	ui.holder.Position = UDim2.fromOffset(p.X, p.Y)
	return true
end

local function stopStep()
	if stepConn then stepConn:Disconnect() stepConn = nil end
end

local function hide()
	stopStep()
	if ui then ui.holder.Visible = false end
end

local function finish(a, result: string)
	if a.done then return end
	a.done, a.result = true, result
	if active == a then active = nil end
	if not ui then return end
	if result == "PERFECT" then
		-- the white flash: the burst glow blooms out and fades, the words pop, crunch + ding, a chalk burst at the bar
		ui.glow.ImageTransparency = 1
		ui.burst.ImageTransparency = 0
		ui.burst.Size = UDim2.fromScale(1, 1)
		local grow = if Theme.ReducedMotion() then 1 else 1.7
		TweenService:Create(ui.burst, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(grow, grow), ImageTransparency = 1 }):Play()
		if ctx and ctx.say then pcall(ctx.say, "PERFECT!") end -- (the existing gain pop: no new HUD piece)
		Audio.Play2D("Clank", { volume = 0.9 })
		Audio.Play2D("GoodLift")
		if ctx and ctx.puff then pcall(ctx.puff) end
		task.delay(1.1, function() if not active then hide() end end)
	else
		-- a miss: the glow just fades (no words, no sound: missing costs nothing)
		TweenService:Create(ui.glow, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
		task.delay(0.22, function() if not active then hide() end end)
	end
end

-- true when a window may open: on a machine that trains muscles, not in the tutorial, not while Auto Rep / AUTO TRAIN lifts
local function allowed(): (boolean, any)
	if not ctx or not ctx.state then return false end
	local s = ctx.state()
	if not s or not s.machine then return false end
	if s.machine.trains == "Stamina" or s.machine.strongman then return false end
	if s.auto then return false end
	if UIBus.TutorialRunning() then return false end
	-- (kid sims, 10 Dec: the PR is its own moment) never on a PR attempt (a weight over your best on this machine) or in a
	-- RECORD LIFT, nor for PerfectAfterPR s after a NEW PERSONAL RECORD
	if s.prAttempt then return false end
	if os.clock() - lastPR < CFG.PerfectAfterPR then return false end
	local pg = player:FindFirstChildOfClass("PlayerGui")
	for _, name in ipairs({ "MaxOut", "MaxOutRings" }) do
		local g = pg and pg:FindFirstChild(name)
		if g and g:IsA("ScreenGui") and g.Enabled then return false end
	end
	return true, s
end

local function open(): boolean
	build()
	if not ui or active then return false end
	local a = { t0 = os.clock(), done = false }
	-- Studio test hook: Workspace attribute TestPerfectRep = true taps for you halfway through the window
	a.testAt = if RunService:IsStudio() and Workspace:GetAttribute("TestPerfectRep") == true then CFG.PerfectWindow / 2 else nil
	active = a
	ui.burst.ImageTransparency = 1
	ui.glow.ImageTransparency = 1
	ui.glowScale.Scale = 0.85
	ui.holder.Visible = place()
	stopStep()
	stepConn = RunService.RenderStepped:Connect(function()
		ui.holder.Visible = place()
		if a.done then return end
		local t = os.clock() - a.t0
		if a.testAt and t >= a.testAt then
			pending = "PERFECT"
			finish(a, "PERFECT")
			return
		end
		if t > CFG.PerfectWindow then
			pending = "MISS"
			finish(a, "MISS")
			return
		end
		-- a quick soft pulse: in fast, a gentle throb, then it eases out over the last 0.15 s
		local p = t / CFG.PerfectWindow
		local inA = math.clamp(t / 0.08, 0, 1)
		local outA = math.clamp((CFG.PerfectWindow - t) / 0.15, 0, 1)
		ui.glow.ImageTransparency = 1 - 0.85 * inA * outA
		ui.glowScale.Scale = if Theme.ReducedMotion() then 1 else 0.9 + 0.1 * math.sin(math.min(p * 1.6, 1) * math.pi / 2)
	end)
	return true
end

UIBus.PersonalRecord.Event:Connect(function()
	lastPR = os.clock()
	if active and not active.done then finish(active, "MISS") end -- (a window already up gives way to the PR)
end)

------------------------------------------------------------------------ MachineClient's calls
function PowerRing.Bind(context)
	ctx = context
	build()
end

-- at every lockout: counts the rep; every PerfectEveryMin..Max reps a window opens. True when it opened.
function PowerRing.Lockout(): boolean
	local ok, s = allowed()
	if not ok then return false end
	repsSince += 1
	if repsSince < nextAt or not s.afford then return false end
	-- (founder: guard against spam) only after a READY pause, and never over a moment / popup; it tries again next lockout
	if os.clock() - lastTap < CFG.PerfectReady or UIBus.MomentBusy() then return false end
	repsSince = 0
	roll()
	pending = nil
	return open()
end
PowerRing.StartSet = PowerRing.Lockout -- (the old name)

-- a tap (from tryLift). Inside the window: a PERFECT REP, and the tap goes on to start that rep (false = carry on).
function PowerRing.Tap(): boolean
	local a = active
	if not a or a.done then
		lastTap = os.clock()
		return false
	end
	pending = "PERFECT"
	finish(a, "PERFECT")
	return false
end

-- the window is open (the slow automatic pace waits for it)
function PowerRing.Holding(): boolean
	return active ~= nil and not active.done
end

-- a rep starts: the window's result for its Lift ("PERFECT" / "MISS" / nil)
function PowerRing.TakeResult(): string?
	if active then
		finish(active, "MISS")
		pending = pending or "MISS"
	end
	local r = pending
	pending = nil
	return r
end

-- off the machine
function PowerRing.Cancel()
	if active then active.done = true active = nil end
	pending = nil
	repsSince = 0
	hide()
end

-- (the talents' soft ring went with the talents, 9 Dec; kept as a no-op for old callers)
function PowerRing.SetSoft() end
PowerRing.Teal = Color3.fromHex("#3FD6C6")

return PowerRing
