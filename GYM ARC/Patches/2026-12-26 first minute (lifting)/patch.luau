-- First minute, lifting part (26 Dec 2026). Made by gen_patch.py, change it there. Run in Edit, AFTER the publish.
-- MODE = "dry" (writes nothing), "apply" or "undo" (undo removes the edits and the two new modules).
local MODE = MODE or "dry"
local EDITS = {}
EDITS.MachineClient = {
{ [=[

local STAMINA_SEGMENTS = 10]=], [=[

FEEL.First = require(Shared:WaitForChild("FirstLift")) -- (26 Dec) a new player's first reps; does nothing unless the server set FirstMinute on you

local STAMINA_SEGMENTS = 10]=] },
{ [=[
repDepth = function(state, now)
]=], [=[
repDepth = function(state, now)
	if state.first then return FEEL.First.Depth(state, now) end
]=] },
{ [=[
	if not current or current.racking then return end
	-- (owner, 6 Dec: "if they try to lift]=], [=[
	if not current or current.racking then return end
	if FEEL.First.Active(current) then FEEL.First.Begin(current, repState, liftTier(current.machine)) return end
	-- (owner, 6 Dec: "if they try to lift]=] },
{ [=[
function tryLift()
	if not current then return end
]=], [=[
function tryLift()
	if not current then return end
	if FEEL.First.Active(current) then FEEL.First.Tap(current, beginRep) return end
]=] },
{ [=[
	if not current or not pumpReady() then return false end
]=], [=[
	if not current or FEEL.First.On() or not pumpReady() then return false end
]=] },
{ [=[
local function onLockout(model, character, state)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
]=], [=[
local function onLockout(model, character, state)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	if state.first and current and model == current.model then
		current.lockedSeq, current.lockedBig, current.lastLockout = state.seq, true, os.clock()
		current.reps += 1
		refreshReps()
		pump(character, machine)
		FEEL.First.Land(state, model, character, barOf(model), bars.metal(machine, state.tier))
		UIBus.TutorialRep:Fire(machine, current.reps)
		return
	end
]=] },
{ [=[
	elseif input.UserInputType == Enum.UserInputType.Touch then
		POPUP.tapStarts[input]]=], [=[
	elseif input.UserInputType == Enum.UserInputType.Touch and FEEL.First.Active(current) then
		tryLift()
	elseif input.UserInputType == Enum.UserInputType.Touch then
		POPUP.tapStarts[input]]=] },
{ [=[
	lastJumpRequest = now
	if current and now]=], [=[
	lastJumpRequest = now
	if FEEL.First.Active(current) then return end
	if current and now]=] },
{ [=[
	current.openedAt = os.clock()

	-- chalk up]=], [=[
	current.openedAt = os.clock()
	FEEL.First.Enter(current, tryLift)

	-- chalk up]=] },
{ [=[
	current = nil
	require(Shared.LiftView).Leave()]=], [=[
	FEEL.First.Leave()
	current = nil
	require(Shared.LiftView).Leave()]=] },
}
EDITS.MachineService = {
{ [=[
		local noZones = inTutorial(data)
		local work = Machines.UsableTier(machine, p0, lv0, pl0)
		local baseline]=], [=[
		local noZones = inTutorial(data) or player:GetAttribute("FirstMinute") == true -- (26 Dec) a first rep can't fail
		local work = Machines.UsableTier(machine, p0, lv0, pl0)
		local baseline]=] },
{ [=[
	local exactCost = baseCost + (session.staminaCarry or 0)
]=], [=[
	if player:GetAttribute("FirstMinute") == true then baseCost = 0 end -- (26 Dec) and never runs out
	local exactCost = baseCost + (session.staminaCarry or 0)
]=] },
{ [=[
	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
]=], [=[
	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
	if player:GetAttribute("FirstMinute") == true and machine.plateKind == "Bar" and not machine.dumbbell then -- (26 Dec) the others see the plates of rep 4 and 7 (a look only)
		local first = require(game:GetService("ReplicatedStorage").Shared.FirstLift)
		if not session.firstText or session.model:GetAttribute("PlateLoad") ~= session.firstText then
			session.firstOwn, session.firstBase = session.model:GetAttribute("PlateLoad"), first.BarText(session.model, machine)
		end
		session.firstText = first.AddPlates(session.firstBase, tonumber(player:GetAttribute("FirstReps")) or (session.reps or 0) + 1)
		session.model:SetAttribute("PlateLoad", session.firstText)
	end
]=] },
{ [=[
		local load = session.model:GetAttribute("PlateLoad")
		if type(load)]=], [=[
		local load = session.model:GetAttribute("PlateLoad")
		if load ~= nil and load == session.firstText then load = session.firstOwn end -- (26 Dec) plates that came by themselves aren't the player's own choice
		if type(load)]=] },
{ [=[
	local failed = loadedCost == nil and zone == "Red" and]=], [=[
	local failed = loadedCost == nil and zone == "Red" and player:GetAttribute("FirstMinute") ~= true and]=] },
{ [=[
	local big = session.nextBig
]=], [=[
	local big = session.nextBig and player:GetAttribute("FirstMinute") ~= true
]=] },
{ [=[
	session.nextBig = math.random() < Gains.BigRep.Chance
]=], [=[
	session.nextBig = player:GetAttribute("FirstMinute") ~= true and math.random() < Gains.BigRep.Chance
]=] },
{ [=[
	enter(player, model)
	return sessions[player] ~= nil
end
]=], [=[
	enter(player, model)
	return sessions[player] ~= nil
end
-- (26 Dec, the first minute) puts a player on this machine, off their old one first. -> true, or false and why: "taken" (a player is on
-- it; a gym-goer steps off by itself), "not ready" (no living body or no save yet: ask again), "no machine", "refused" (locked).
-- They keep their old machine unless this one is free. Off again: MachineService.LeavePlayer(player)
function MachineService.Seat(player, model): (boolean, string?)
	if sessions[player] and sessions[player].model == model then return true end
	local machine = model and model.Parent and Machines.ById[model:GetAttribute("MachineId")]
	if not machine or machine.dumbbell then return false, "no machine" end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") or not PlayerData.Get(player) then return false, "not ready" end
	if humanoid.Sit then -- (on a stool or the skateboard)
		humanoid.Sit = false
		task.wait(0.1)
	end
	local occupant = occupants[model]
	if occupant and not isNpc(occupant) then return false, "taken" end
	leave(player)
	enter(player, model)
	if sessions[player] then return true end
	return false, "refused"
end
]=] },
}
EDITS.LiftSoul = {
{ [=[
	ui.cash.Visible = not picking and os.clock() - last.cash < 0.9
end
]=], [=[
	ui.cash.Visible = not picking and os.clock() - last.cash < 0.9
	require(Shared.FirstLift).Calm(ui) -- (26 Dec) a new player's first minute: only Stop stays
end
]=] },
{ [=[
	ui.beat.Visible = bar or attempt ~= nil
]=], [=[
	ui.beat.Visible = (bar or attempt ~= nil) and player:GetAttribute("FirstMinute") ~= true
]=] },
}
local MODULES = {}
MODULES.FirstLift = [=[
-- FirstLift (ReplicatedStorage.Shared.FirstLift), 26 Dec 2026, lifting: a new player's first reps.
-- Does something only while the server has set the player attribute FirstMinute = true (onboarding's one switch). Without it
-- every hook in MachineClient falls through and lifting is as before.
--   FirstMinute       (server, onboarding) the switch       FirstReps (server, money) reps that count, kept over a rejoin
--   FirstMinutePause  (client, onboarding) true = a scene is changing: taps do nothing
--   FirstMinuteGlow   (client, set here) true = the green moment
-- FirstLift.Landed (n, big, barPart) fires at every lockout: auras (coins, burst), menus (button pop), FirstRace.
-- FirstLift.Say("Laugh"): Ned laughs (onboarding's scene).
-- FirstLift.BindButton(button): the green glow on menus' LIFT button. FirstLift.Lift(): what the button's press calls.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local player = Players.LocalPlayer -- (nil on the server, which only uses AddPlates)

local FirstLift = {}
FirstLift.Seconds = { 1.2, 1.05, 0.93, 0.84, 0.77, 0.71, 0.67, 0.64, 0.62, 0.6 } -- tap to ready, rep 1..10, then the last
FirstLift.Notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16 } -- semitones: every rep one step up a major scale
FirstLift.Plates = { { rep = 4, plate = "s:10" }, { rep = 7, plate = "s:25" } } -- a pair each
FirstLift.GlowFrom = 3     -- the first rep that can be a bigger hit
FirstLift.GlowOpens = 0.7  -- share of the rep before it
FirstLift.GlowAfter = 0.35 -- seconds after that rep
FirstLift.Landed = Instance.new("BindableEvent")
-- our own computer voices from the trainer rolls, already uploaded (Marcus "Number one!", heard from "one" on; Gus "Ha ha!")
FirstLift.Voices = { One = { id = "rbxassetid://100872413525355", from = 0.4 }, Laugh = { id = "rbxassetid://117900411257967", pitch = 1.25 } }

local GREEN = Color3.fromRGB(92, 230, 110)
local session, lift, stroke, watch = nil, nil, nil, nil

local function pick(list, n) return list[math.clamp(n, 1, #list)] end
function FirstLift.On(): boolean return player ~= nil and player:GetAttribute("FirstMinute") == true end
-- a voice is extra: nothing waits for it, and if it doesn't load you just don't hear it
function FirstLift.Say(name: string)
	local voice, SoundService = FirstLift.Voices[name], game:GetService("SoundService")
	local sound = Instance.new("Sound")
	sound.Name, sound.SoundId, sound.Volume, sound.PlaybackSpeed = "First" .. name, voice.id, 1.2, voice.pitch or 1
	sound.SoundGroup = SoundService:FindFirstChild("Gameplay")
	if voice.from then sound.PlaybackRegionsEnabled, sound.PlaybackRegion = true, NumberRange.new(voice.from, 60) end
	sound.Parent = SoundService
	sound:Play()
	game:GetService("Debris"):AddItem(sound, 4)
end
-- LiftSoul calls this after it drew: a new player sees no weight, stamina, fire %, Auto, plates or CHANGE. Only Stop stays (the rep number is menus' First.Count)
function FirstLift.Calm(ui)
	local on = FirstLift.On()
	ui.root.LeftSide.Visible = not on -- (stamina, fire %, Auto, coins of the rep)
	ui.repsBox.Visible = not on
	if on then
		for _, part in ipairs({ ui.top, ui.shout, ui.small, ui.change }) do part.Visible = false end
	end
end
function FirstLift.Active(current): boolean
	return FirstLift.On() and current ~= nil and current.machine.trains ~= "Stamina"
		and require(Shared.LiftMotion).Family(current.machine.pose) ~= "None"
end
function FirstLift.Paused(): boolean return player:GetAttribute("FirstMinutePause") == true end
function FirstLift.Pitch(n: number): number return 2 ^ (pick(FirstLift.Notes, n) / 12) end
function FirstLift.Volume(n: number): number return 0.5 + 0.05 * math.clamp(n - 1, 0, 9) end
-- reps so far: the server's number after a rejoin, else what this screen has counted
local counted = 0
function FirstLift.Count(): number
	counted = math.max(counted, tonumber(player:GetAttribute("FirstReps")) or 0)
	return counted
end

-- the bar text with the plates that rep n has earned on top of the player's own
function FirstLift.AddPlates(base: string, n: number): string
	for _, p in ipairs(FirstLift.Plates) do
		if n >= p.rep then base = if base == "" then p.plate else base .. "," .. p.plate end
	end
	return base
end

-- what the bar shows when nobody has published a list for it yet (PlateClient draws the same)
function FirstLift.BarText(model, machine): string
	local text = model:GetAttribute("Loadout")
	if type(text) ~= "string" then text = model:GetAttribute("PlateLoad") end
	if type(text) == "string" then return text end
	local step = machine.tiers[model:GetAttribute("Tier") or 1] or machine.tiers[1]
	local side = require(Shared.PlateLook).Best(machine.tiers[1].weight, step.weight, step.plateTier or 0)
	local out = {}
	for _, p in ipairs(side) do table.insert(out, (if p.tier then "f" .. p.tier .. ":" else "s:") .. p.lb) end
	return table.concat(out, ",")
end

------------------------------------------------------------------------
-- One rep: moves on the very first frame, sinks, shakes halfway up, shoots up. The shake is gone by rep 4.
------------------------------------------------------------------------
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local LOCK = 0.82 -- share of the rep where the bar locks out
function FirstLift.Depth(state, now: number)
	local u = (now - state.start) / state.first.seconds
	local fx = state.fx or {}
	state.fx = fx
	fx.head, fx.chest, fx.strain, fx.brace = 0, 0, 0, nil
	if u >= 1 then fx.phase = "done" return 0, "done", 1, fx end
	if u >= LOCK then fx.phase = "hold" return 0, "hold", (u - LOCK) / (1 - LOCK), fx end
	local shake = state.first.shake
	local bottom, half = 0.36 - shake * 0.2, 0.48 - shake * 0.2 -- (a longer shake takes its time from the sink)
	local stick = half + shake
	local from = state.first.from
	-- a curl goes up first: the same beats, turned round, then the way down
	if state.contract then
		local top = stick + 0.1
		if u < stick then
			fx.phase = "lower"
			fx.strain = if u > half then 1 else 0
			return math.max(from, 0.5 * math.sin(math.pi / 2 * math.min(u / half, 1))), "lower", u / top, fx
		elseif u < top then
			fx.phase, fx.chest = "lower", 6
			return 0.5 + 0.5 * smooth((u - stick) / (top - stick)), "lower", u / top, fx
		end
		fx.phase = "press"
		return 1 - smooth((u - top) / (LOCK - top)), "press", (u - top) / (LOCK - top), fx
	end
	if u < bottom then
		fx.phase, fx.head = "lower", -5 * u / bottom
		return from + (1 - from) * math.sin(math.pi / 2 * u / bottom), "lower", u / bottom, fx
	end
	fx.phase = "press"
	local p = (u - bottom) / (LOCK - bottom)
	if u < half then return 1 - 0.5 * smooth((u - bottom) / (half - bottom)), "press", p, fx end
	if u < stick then
		fx.strain, fx.head = 1, 10
		return 0.5 + (if state.first.calm then 0 else 0.02 * math.sin((now - state.start) * 70)), "press", p, fx
	end
	local v = (u - stick) / (LOCK - stick)
	fx.chest = 6 * v
	return 0.5 * (1 - v) ^ 3, "press", p, fx
end

------------------------------------------------------------------------
-- Tap, glow, begin (MachineClient's tryLift / beginRep hand over to these)
------------------------------------------------------------------------
function FirstLift.Glowing(current, now: number): boolean
	local g = current.firstGlow
	return g ~= nil and now >= g.from and now <= g.to
end
function FirstLift.Tap(current, begin)
	if FirstLift.Paused() or current.racking then return end
	local now = os.clock()
	if now - (current.firstTap or -1) < 0.05 then return end -- (one press that arrives twice: LIFT and finger-anywhere)
	current.firstTap = now
	if FirstLift.Glowing(current, now) then current.firstBig = true end -- (a bonus; a tap at any other time is a plain rep)
	if current.repEnd and now < current.repEnd then current.queued = true return end
	begin()
end
function FirstLift.Begin(current, repState, tier: number)
	if FirstLift.Paused() then current.queued, current.firstBig = false, nil return end
	local LiftMotion = require(Shared.LiftMotion)
	local machine, model, now = current.machine, current.model, os.clock()
	local poses = require(Shared.Config.Poses)
	local n = FirstLift.Count() + 1
	local seconds = pick(FirstLift.Seconds, n)
	local old, from = repState[model], 0
	if old and old.setup then from = math.clamp((LiftMotion.Setup(old.pose, now - old.start)), 0, 1) end -- (no jump out of the lift-off)
	current.seq = (current.seq or 0) + 1
	local lockAt = seconds * LOCK
	repState[model] = {
		pose = machine.pose, family = LiftMotion.Family(machine.pose), contract = (poses[machine.pose] or {}).contract == true,
		start = now, lower = seconds * 0.36, press = seconds * (LOCK - 0.36), peak = 0, hold = seconds * (1 - LOCK), brace = 0,
		tier = tier or 1, shake = false, grind = false, crit = false, seq = current.seq, lockAt = lockAt,
		first = { n = n, seconds = seconds, from = from, big = current.firstBig == true, shake = math.max(0, 0.24 - 0.08 * (n - 1)),
			calm = require(Shared.UI.Theme).ReducedMotion() },
	}
	current.queued, current.firstBig, current.nextBig = false, nil, false
	current.repEnd = now + seconds
	current.firstGlow = if n + 1 >= FirstLift.GlowFrom
		then { from = now + seconds * FirstLift.GlowOpens, to = now + seconds + FirstLift.GlowAfter } else nil
	ReplicatedStorage.Remotes.MachineAction:FireServer("Lift", current.seq, nil, false, lockAt)
	if n == 1 then
		local head = player.Character and player.Character:FindFirstChild("Head")
		task.delay(seconds * 0.3, function() if head and head.Parent then require(Shared.Audio).PlayAt("Breath", head) end end)
	end
end

------------------------------------------------------------------------
-- Plates by themselves (on this screen; the server copies them for the others)
------------------------------------------------------------------------
local function takesPlates(machine): boolean return machine.plateKind == "Bar" and not machine.dumbbell end
local function plateParts(model, bar)
	local list = {}
	local folder = model:FindFirstChild("Plates")
	for _, part in ipairs(folder and folder:GetDescendants() or {}) do
		if part:IsA("BasePart") then
			local size = bar.CFrame:VectorToObjectSpace(part.CFrame:VectorToWorldSpace(part.Size))
			local x = bar.CFrame:PointToObjectSpace(part.Position).X
			if math.max(math.abs(size.Y), math.abs(size.Z)) >= 0.8 and math.abs(x) > 0.8 then table.insert(list, { part = part, x = x }) end
		end
	end
	return list
end
local function outerX(model, bar): number
	local out = 0
	for _, p in ipairs(plateParts(model, bar)) do out = math.max(out, math.abs(p.x)) end
	return out
end
local function bang(model, character)
	local Audio = require(Shared.Audio)
	local bar = model:FindFirstChild("Bar") or model.PrimaryPart
	Audio.PlayAt("GeneticsClank", bar, { volume = 1.6, spread = 0 })
	Audio.PlayAt("FloorThud", bar, { spread = 0 })
	require(Shared.VFX.LiftIron).Slam(model, character, true)
end
-- the new pair flies in from outside while the real one waits unseen, then lands with a bang
local SLIDE = 0.16
local function slam(model, character, before: number)
	local bar = model:FindFirstChild("Bar")
	if not bar or require(Shared.UI.Theme).ReducedMotion() then bang(model, character) return end
	local started, ghosts, conn = os.clock(), nil, nil
	local function finish()
		conn:Disconnect()
		for _, g in ipairs(ghosts or {}) do
			g.part.LocalTransparencyModifier = 0 -- (always given back: PlateClient keeps these parts and uses them again)
			g.ghost:Destroy()
		end
		bang(model, character)
	end
	conn = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		if not bar.Parent or not session or session.model ~= model then finish() return end
		if not ghosts then
			local fresh = {}
			for _, p in ipairs(plateParts(model, bar)) do if math.abs(p.x) > before + 0.04 then table.insert(fresh, p) end end
			if #fresh == 0 then if now - started > 0.6 then finish() end return end
			ghosts, started = {}, now
			for _, p in ipairs(fresh) do
				local ghost = p.part:Clone()
				ghost.Anchored, ghost.CanCollide, ghost.CanQuery, ghost.CanTouch = true, false, false, false
				ghost.Parent = workspace.CurrentCamera
				p.part.LocalTransparencyModifier = 1
				table.insert(ghosts, { part = p.part, ghost = ghost, side = if p.x < 0 then -1 else 1 })
			end
		end
		local k = (now - started) / SLIDE
		if k >= 1 then finish() return end
		for _, g in ipairs(ghosts) do
			g.ghost.CFrame = g.part.CFrame + bar.CFrame.RightVector * (g.side * 3 * (1 - k * k))
		end
	end)
end
local function keepPlates(show: boolean)
	local s = session
	if not s or s.setting or not takesPlates(s.machine) then return end
	local text = s.model:GetAttribute("Loadout")
	if text == nil then
		if s.text then return end -- (the rack let go of the bar)
		s.own = true -- (the rack never published here: taken off again when you leave)
		text = s.shown -- (as it was when you got on: the server's PlateLoad may wear our plates by now)
	end
	if text ~= s.text then s.base = text end -- (the rack wrote its own list again: ours go back on top)
	local want = FirstLift.AddPlates(s.base, FirstLift.Count())
	if want == text then return end
	local bar = s.model:FindFirstChild("Bar")
	local before = if show and bar then outerX(s.model, bar) else 0
	s.setting, s.text = true, want
	s.model:SetAttribute("Loadout", want)
	player:SetAttribute("PlateRackLoad", want) -- (PlateClient draws at once)
	s.setting = false
	if show then slam(s.model, player.Character, before) end
end

------------------------------------------------------------------------
-- The lockout
------------------------------------------------------------------------
local push = nil
local function cameraPush(amount: number)
	local camera = workspace.CurrentCamera
	if require(Shared.UI.Theme).ReducedMotion() or not camera then return end
	if not push then push = { camera = camera, fov = camera.FieldOfView } end
	if push.tween then push.tween:Cancel() end
	local mine = push
	camera.FieldOfView = mine.fov - amount
	mine.tween = TweenService:Create(camera, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = mine.fov })
	mine.tween.Completed:Connect(function(how) if how == Enum.PlaybackState.Completed and push == mine then push = nil end end)
	mine.tween:Play()
end
function FirstLift.Land(state, model, character, bar, metal: boolean)
	local n, big = state.first.n, state.first.big
	counted = math.max(counted, n)
	local Audio = require(Shared.Audio)
	local volume = FirstLift.Volume(n)
	if metal then Audio.PlayAt("Clank", bar, { pitch = 1 + 0.03 * math.min(n - 1, 9), volume = 2 * volume, spread = 0 }) end
	Audio.Play2D("GoodLift", { pitch = FirstLift.Pitch(n), volume = volume, spread = 0 })
	if n == 1 or big then
		Audio.Play2D("BigRep", { spread = 0 })
		if n == 1 then
			Audio.Play2D("CrowdOoh", { spread = 0 })
			FirstLift.Say("One")
		end
		cameraPush(if n == 1 then 5 else 3)
		if metal then require(Shared.VFX.LiftIron).Slam(model, character, true) end
	end
	local slams = false
	for _, p in ipairs(FirstLift.Plates) do slams = slams or p.rep == n end
	keepPlates(slams)
	FirstLift.Landed:Fire(n, big, bar)
end

------------------------------------------------------------------------
-- On and off the machine
------------------------------------------------------------------------
function FirstLift.BindButton(button: GuiObject)
	if stroke then stroke:Destroy() end
	stroke = Instance.new("UIStroke")
	stroke.Name = "FirstMinuteGlow"
	stroke.Color, stroke.Thickness, stroke.Transparency = GREEN, 7, 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button
end
function FirstLift.Lift() if lift and FirstLift.On() then lift() end end

local function setGlow(on: boolean)
	if (player:GetAttribute("FirstMinuteGlow") == true) ~= on then player:SetAttribute("FirstMinuteGlow", if on then true else nil) end
	if stroke and stroke.Parent then stroke.Transparency = if on then 0 else 1 end
end
local seat, plated = nil, nil -- the machine you're on; the one that wears our plates
local function stop()
	if not session then return end
	session, lift = nil, nil
	ContextActionService:UnbindAction("FirstMinuteLift")
	for _, c in ipairs(watch or {}) do c:Disconnect() end
	watch = nil
	setGlow(false)
	if push then
		if push.tween then push.tween:Cancel() end
		push.camera.FieldOfView = push.fov
		push = nil
	end
end
-- starts and stops with the switch too, not only when you get on and off
local function sync()
	local current = seat and seat.current
	if not (current and FirstLift.Active(current)) then stop() return end
	if session == current then return end
	stop()
	local tryLift = seat.tryLift
	session, lift, plated = current, tryLift, current
	current.shown = current.shown or FirstLift.BarText(current.model, current.machine)
	-- Space, E and A lift. Above LiftFramingClient's "LiftLeave" (High), which would take Space off the bench
	ContextActionService:BindActionAtPriority("FirstMinuteLift", function(_, state)
		if not session or not FirstLift.On() then return Enum.ContextActionResult.Pass end
		if state == Enum.UserInputState.Begin then tryLift() end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 200, Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.ButtonA)
	watch = {
		RunService.Heartbeat:Connect(function()
			setGlow(session ~= nil and FirstLift.On() and not FirstLift.Paused() and FirstLift.Glowing(session, os.clock()))
		end),
		current.model:GetAttributeChangedSignal("Loadout"):Connect(function() if FirstLift.On() then keepPlates(false) end end),
	}
	keepPlates(false) -- (back after a rejoin at rep 5: the plates are already on)
end
if player then player:GetAttributeChangedSignal("FirstMinute"):Connect(sync) end
function FirstLift.Enter(current, tryLift)
	FirstLift.Leave()
	seat = { current = current, tryLift = tryLift }
	sync()
end
function FirstLift.Leave()
	seat = nil
	stop()
	local s = plated
	plated = nil
	if s and s.text and s.model:GetAttribute("Loadout") == s.text then s.model:SetAttribute("Loadout", if s.own then nil else s.base) end
end
return FirstLift
]=]
MODULES.FirstRace = [=[
-- FirstRace (ReplicatedStorage.Shared.FirstRace), 26 Dec 2026, lifting: Noodle Ned lifts on the bench beside a new player and
-- loses. Only this player sees him there (a local copy), so ten new players can race at once and no bench is really taken.
--   FirstRace.Start(yourBench) -> true when he is on a bench (false: you aren't on yours, or none free near you)
--   FirstRace.Stop(): away, no winner. He also goes by himself: you get off or die before you won, the switch goes off, or 12 s
--   after you won (until then he stands there for the coins, also when you got up)
--   FirstRace.Finished fires when you win.
--   FirstRace.Watch(First.Race): all the fight bar needs. fn(yours, his, goal) now and after every rep, fn(nil) = no race, hide it
-- The server gives the prize: it counts the same Goal reps itself, never this event.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FirstLift = require(Shared:WaitForChild("FirstLift"))

local FirstRace = {}
FirstRace.Goal = 8
FirstRace.Reach = 30 -- studs to his bench
FirstRace.NedAt = { 0.4, 1.8, 3.4, 5.4, 8, 11 } -- seconds of his reps: quick at first, then he dies
FirstRace.Finished = Instance.new("BindableEvent")
local changed = Instance.new("BindableEvent")

-- his reps: at most one ahead of you, and never the last two, so whoever keeps lifting wins, however slowly
function FirstRace.NedReps(t: number, yours: number): number
	local reps = 0
	for _, at in ipairs(FirstRace.NedAt) do if t >= at then reps += 1 end end
	return math.min(reps, yours + 1, FirstRace.Goal - 2)
end

local race = nil
function FirstRace.Watch(fn): RBXScriptConnection
	local function tell()
		if race then fn(race.yours, race.his, FirstRace.Goal) else fn(nil) end
	end
	tell()
	return changed.Event:Connect(tell)
end
local function free(model): boolean return model:GetAttribute("UserId") == nil and model:FindFirstChild("Occupant") == nil end
function FirstRace.Bench(mine: Model): Model?
	local best, near = nil, FirstRace.Reach
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		if model ~= mine and model:IsDescendantOf(workspace) and model:GetAttribute("MachineId") == "FlatBench" and free(model) then
			local d = (model:GetPivot().Position - mine:GetPivot().Position).Magnitude
			if d < near then best, near = model, d end
		end
	end
	return best
end
local function realNed(): Model?
	local npcs = workspace:FindFirstChild("NPCs")
	return npcs and npcs:FindFirstChild("NoodleNed")
end
local hidden = {} -- [his name tag / F prompt] = was it on
local function hideReal(on: boolean)
	local ned = realNed()
	for _, d in ipairs(ned and ned:GetDescendants() or {}) do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if on then 1 else 0
		elseif d:IsA("BillboardGui") or d:IsA("ProximityPrompt") then
			if on then
				hidden[d] = d.Enabled
				d.Enabled = false
			elseif hidden[d] ~= nil and not d.Enabled then -- (the game switched it on meanwhile: stays on)
				d.Enabled = hidden[d]
			end
		end
	end
	if not on then table.clear(hidden) end
end
local function sit(ned: Model, bench: Model)
	local def = require(Shared.Config.Machines).ById.FlatBench
	ned:PivotTo(bench:GetPivot() * require(Shared.Config.Poses)[def.pose].body)
	local marker = Instance.new("ObjectValue")
	marker.Name, marker.Value, marker.Parent = "Occupant", ned, bench -- (MachineClient poses whoever this names)
	return marker
end
local function stand(ned: Model, bench: Model)
	local hip, root = ned:FindFirstChildOfClass("Humanoid"), ned:FindFirstChild("HumanoidRootPart")
	local at = bench:GetPivot()
	local exit = at * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)
	ned:PivotTo(CFrame.new(exit.Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)) * at.Rotation)
end
local function rep(bench: Model) bench:SetAttribute("Reps", (bench:GetAttribute("Reps") or 0) + 1) end
-- a player or one of the gym's own people got on his bench
local function taken(r): boolean
	if not r.bench.Parent or r.bench:GetAttribute("UserId") ~= nil then return true end
	for _, c in ipairs(r.bench:GetChildren()) do if c.Name == "Occupant" and c ~= r.marker then return true end end
	return false
end
local function onRep()
	local r = race
	if not r or r.over then return end
	r.yours += 1
	r.over = r.yours >= FirstRace.Goal
	changed:Fire()
	if not r.over then return end
	require(Shared.Audio).Play2D("RivalWin")
	-- his last rep fails, then he stands beside the bench, head down
	if r.marker and not taken(r) then
		r.bench:SetAttribute("RepFailed", true)
		rep(r.bench)
	end
	FirstRace.Finished:Fire()
	task.delay(12, function() if race == r then FirstRace.Stop() end end)
	task.delay(1.6, function()
		if race ~= r then return end
		if r.marker then
			r.bench:SetAttribute("RepFailed", nil)
			r.marker:Destroy()
			r.marker = nil
			stand(r.ned, r.bench)
		end
		r.slump = os.clock()
	end)
end
local SLUMP = { { "UpperTorso", "Waist", -28 }, { "Head", "Neck", -32 }, { "RightUpperArm", "RightShoulder", 24 }, { "LeftUpperArm", "LeftShoulder", 24 } }
function FirstRace.Start(mine: Model): boolean
	FirstRace.Stop()
	if not FirstLift.On() or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId then return false end
	local bench, source = FirstRace.Bench(mine), realNed()
	if not bench or not source or not source:FindFirstChild("HumanoidRootPart") then return false end
	local was = source.Archivable
	source.Archivable = true
	local ned = source:Clone()
	source.Archivable = was
	for _, d in ipairs(ned:GetDescendants()) do
		if d:IsA("ProximityPrompt") or d:IsA("BaseScript") or d:IsA("BillboardGui") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide = false, false end -- (only the root holds him, the joints pose the rest)
	end
	ned.HumanoidRootPart.Anchored = true
	ned.Name = "FirstRaceNed"
	ned.Parent = workspace
	hideReal(true)
	local r = { mine = mine, ned = ned, bench = bench, marker = sit(ned, bench), start = os.clock(), yours = 0, his = 0 }
	race = r
	r.conns = {
		FirstLift.Landed.Event:Connect(onRep),
		RunService.Stepped:Connect(function()
			local now = os.clock()
			-- (once you have won he stays for the coins, also when you get up)
			local off = not mine.Parent or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId
			if not FirstLift.On() or (off and not r.over) then FirstRace.Stop() return end
			-- his bench got taken: he takes the next one, the score stays; none free = he stands beside it and waits for one
			if r.marker and taken(r) then
				if r.over then r.bench:SetAttribute("RepFailed", nil) end
				r.marker:Destroy()
				r.marker = nil
				if r.bench.Parent then stand(ned, r.bench) end
			end
			if r.slump then
				local k = math.min((now - r.slump) / 0.5, 1)
				for _, j in ipairs(SLUMP) do
					local part = ned:FindFirstChild(j[1])
					local joint = part and part:FindFirstChild(j[2])
					if joint then joint.Transform = CFrame.Angles(math.rad(j[3] * k), 0, 0) end
				end
				return
			end
			if r.over then return end
			if not r.marker then
				if now < (r.look or 0) then return end
				r.look = now + 0.5
				local other = FirstRace.Bench(mine)
				if not other then return end
				r.bench, r.marker = other, sit(ned, other)
			end
			local his = FirstRace.NedReps(now - r.start, r.yours)
			if his > r.his then
				r.his = his
				rep(r.bench)
				changed:Fire()
			end
		end),
	}
	changed:Fire()
	return true
end
function FirstRace.Stop()
	local r = race
	if not r then return end
	race = nil
	for _, c in ipairs(r.conns) do c:Disconnect() end
	if r.marker then
		r.bench:SetAttribute("RepFailed", nil)
		r.marker:Destroy()
	end
	r.ned:Destroy()
	hideReal(false)
	changed:Fire()
end
return FirstRace
]=]
local SES = game:GetService("ScriptEditorService")
local Shared = game:GetService("ReplicatedStorage").Shared
local function find(name)
	local hit
	for _, root in { game:GetService("StarterPlayer"), game:GetService("ServerScriptService"), Shared } do
		for _, d in root:GetDescendants() do
			if d.Name == name and d:IsA("LuaSourceContainer") then assert(not hit, name .. " found twice") hit = d end
		end
	end
	return assert(hit, name .. " not found")
end
local jobs, report = {}, {}
for name, edits in EDITS do
	local target = find(name)
	local new, before = target.Source, #target.Source
	for i, pair in edits do
		local from, to = pair[1], pair[2]
		if MODE == "undo" then from, to = to, from end
		local a, b = string.find(new, from, 1, true)
		assert(a, name .. " edit " .. i .. ": text not found (live source changed? or already patched)")
		assert(not string.find(new, from, a + 1, true), name .. " edit " .. i .. ": text found twice")
		assert(MODE == "undo" or not string.find(new, to, 1, true), name .. " edit " .. i .. ": already patched")
		new = string.sub(new, 1, a - 1) .. to .. string.sub(new, b + 1)
	end
	assert(loadstring(new), name .. " does not compile")
	table.insert(jobs, { target = target, new = new })
	table.insert(report, name .. " " .. before .. " -> " .. #new)
end
for name, source in MODULES do
	assert(loadstring(source), name .. " does not compile")
	assert(MODE == "undo" or not Shared:FindFirstChild(name), name .. " is already there")
end
if MODE ~= "dry" then
	for name, source in MODULES do
		if MODE == "undo" then
			if Shared:FindFirstChild(name) then Shared[name]:Destroy() end
		else
			local m = Instance.new("ModuleScript")
			m.Name, m.Source, m.Parent = name, source, Shared
		end
	end
	for _, j in jobs do SES:UpdateSourceAsync(j.target, function() return j.new end) end
end
return MODE .. ": " .. table.concat(report, ", ")
