--[[
	ChallengesClient
	The client side of the free-roam challenges (owner, 2026-10-23: "make the game 1000000000x
	better and cooler"); the server (Challenges.lua) checks and pays:
	  * drift scoring: sliding (the car pointing away from where it's going) at speed builds
	    points; the multiplier grows while the drift stays linked; a short calm banks the run, a
	    crash loses it. A counter at the top of the screen
	  * speed traps: driving through a gantry (ChallengeData.traps) sends your speed; the result
	    (medal, personal best) pops up
	  * jumps: time in the air off a ramp (or anywhere) pays when you land
	  * the leaderboard panel: J
	Reads Driving through its getters only.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local ChallengeData = require(Shared:WaitForChild("ChallengeData"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local K = Config.Challenges
local Theme = Config.Theme
local player = Players.LocalPlayer

local ChallengesClient = {}

local GOLD = Color3.fromRGB(255, 204, 60)
local MEDAL_COLOR = {
	BRONZE = Color3.fromRGB(214, 140, 80),
	SILVER = Color3.fromRGB(210, 216, 226),
	GOLD = GOLD,
}

local function money(n: number): string
	local f = (UI :: any).formatCash
	return if type(f) == "function" then f(n) else ("$" .. tostring(math.floor(n)))
end

local function new(className: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(className)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
end

---------------------------------------------------------------------
-- HUD
---------------------------------------------------------------------
local gui: ScreenGui
local driftFrame: Frame
local driftScore: TextLabel
local driftMult: TextLabel
local driftInk: UIStroke -- (the score's outline: it fades with the score)
local driftTitle: TextLabel
local popup: any
local popAt: any -- (its place)
local popMid = 0
local popTitle: TextLabel
local popSub: TextLabel

local function buildHud()
	gui = new("ScreenGui", { Name = "Challenges", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 11, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	-- drift counter (top middle, under the police stars): the kit's outlined words
	local touch = UI.isTouch
	local function word(parent: Instance, y: number, h: number, size: number, outline: number, color: Color3): any
		local t = Pack.text("", size, outline, { TextColor3 = color, Position = UDim2.fromOffset(8, y), Size = UDim2.new(1, -16, 0, h), ZIndex = 2, Parent = parent })
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, 9)
		return t
	end
	driftFrame = Pack.scaled({ Name = "Drift", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if touch then 108 else 190), Size = if touch then UDim2.fromOffset(240, 78) else UDim2.fromOffset(420, 140), Visible = false, Parent = gui })
	driftTitle = word(driftFrame, 0, if touch then 18 else 32, if touch then 14 else 25, if touch then 4 else 7, Pack.WHITE)
	driftTitle.Text = "DRIFT"
	driftScore = word(driftFrame, if touch then 16 else 30, if touch then 40 else 74, if touch then 34 else 64, if touch then 6.5 else 12, Pack.WHITE)
	driftInk = driftScore:FindFirstChildOfClass("UIStroke") :: UIStroke
	driftMult = word(driftFrame, if touch then 57 else 104, if touch then 20 else 34, if touch then 15 else 27, if touch then 4 else 7, Pack.WHITE)
	-- result pop-up (speed traps, jumps, banked drifts): a tile of the kit in a holder that grows with the screen
	-- (a phone: between the four tiles and the map, like every card there)
	local mid, cardW = Pack.mid(if touch then 300 else 560)
	popAt = Pack.scaled({ Name = "ResultAt", AnchorPoint = Vector2.new(0.5, 0), Position = if touch then UDim2.new(0.5, mid, 0, 10) else UDim2.fromScale(0.5, 0.26), Size = UDim2.fromOffset(cardW, if touch then 52 else 104), Parent = gui })
	popMid = mid
	popup = Pack.piece("tile", nil, { Name = "Result", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), Visible = false, Parent = popAt })
	popTitle = word(popup, if touch then 4 else 10, if touch then 26 else 50, if touch then 22 else 42, if touch then 5 else 9, Pack.WHITE)
	popSub = word(popup, if touch then 30 else 60, if touch then 16 else 32, if touch then 12.5 else 23, 0, Pack.WHITE)
end

local popLeft = 0 -- seconds the result still has to show
local function showPopup(title: string, sub: string, color: Color3?)
	popTitle.Text = title
	popTitle.TextColor3 = color or Pack.WHITE
	popSub.Text = sub
	popLeft = 3.2
	popup.Visible = false -- (stepPopup brings it in)
end

-- (24 Dec) the result and another driver's race question want the same place: the question can run out, so it goes first
-- and the result waits for it
local function stepPopup(dt: number)
	local races = player.PlayerGui:FindFirstChild("ActivitiesHUD")
	local asked = races ~= nil and races:FindFirstChild("DuelCard") ~= nil
	local show = popLeft > 0 and not asked
	if show then
		popLeft -= dt
	end
	if show == popup.Visible then
		return
	end
	if show then
		if UI.isTouch then
			-- (wanted: under the stars and the catch bar; with loot under that card too)
			local y = if not UI.chaseOn then 10 elseif (tonumber(player:GetAttribute("Loot")) or 0) > 0 then 142 else 102
			local k = Pack.scaleNow()
			popAt.Position = UDim2.new(0.5, popMid * k, 0, y * k)
		end
		popup.Position = UDim2.fromScale(0.5, -0.2)
		TweenService:Create(popup, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.5, 0) }):Play()
	end
	popup.Visible = show
end

---------------------------------------------------------------------
-- Detection
---------------------------------------------------------------------
local report: RemoteEvent? = nil

-- drift run
local drifting = false
local runOn = false
local runStart = 0
local points = 0
local mult = 1
local multTimer = 0
local calm = 0
-- crash detection: a big speed loss in a moment
local speedSample = 0
local sampleTimer = 0
-- air
local airT = 0
local takeoff: Vector3? = nil
-- traps: which side of each gate we were on
local trapSide: { [string]: number } = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local rayModel: Instance?, rayChar: Instance? = nil, nil -- (2026-11-26) the filter is set again only when these change

local function endRun(lost: boolean)
	if runOn and not lost and points >= 50 and report then
		report:FireServer("drift", math.floor(points), os.clock() - runStart)
	elseif runOn and lost and points >= 50 then
		showPopup("DRIFT LOST", "you crashed: " .. math.floor(points) .. " points gone", Theme.Danger)
	end
	runOn = false
	points = 0
	mult = 1
	multTimer = 0
	calm = 0
	driftFrame.Visible = false
end

local rayT = 0
local function step(dt: number)
	if not Driving.isDriving() then
		if runOn then
			endRun(true)
		end
		airT = 0
		takeoff = nil
		table.clear(trapSide)
		return
	end
	local root = Driving.getRoot()
	local model = Driving.getModel()
	if not (root and model) then
		return
	end
	local v = root.AssemblyLinearVelocity
	local flat = Vector3.new(v.X, 0, v.Z)
	local sps = flat.Magnitude
	local mph = Config.spsToMph(sps)
	local look = model:GetPivot().LookVector
	local fwd = Vector3.new(look.X, 0, look.Z)
	local pos = root.Position

	-- crash: lost a third of the speed in a fifth of a second
	sampleTimer += dt
	if sampleTimer >= 0.2 then
		if speedSample - sps > math.max(25, speedSample * 0.35) then
			if runOn then
				endRun(true)
			end
		end
		speedSample = sps
		sampleTimer = 0
	end

	-- drift
	local angle = 0
	if sps > 5 and fwd.Magnitude > 0.1 then
		local d = flat.Unit:Dot(fwd.Unit)
		if d > 0 then
			angle = math.deg(math.acos(math.clamp(d, -1, 1)))
		end
	end
	drifting = mph >= K.DriftMinMph and angle >= K.DriftMinAngle and angle <= 80
	if drifting then
		if not runOn then
			runOn = true
			runStart = os.clock()
			points = 0
			mult = 1
			multTimer = 0
		end
		calm = 0
		multTimer += dt
		if multTimer >= K.DriftMultEvery then
			multTimer = 0
			mult = math.min(mult + K.DriftMultStep, K.DriftMultMax)
		end
		points += dt * mph * (math.min(angle, 60) / 30) * mult
		driftFrame.Visible = points >= 25 and not popup.Visible -- (never on top of a result; a bump over a kerb isn't a drift: "DRIFT 0")
		driftScore.TextTransparency = 0
		driftInk.Transparency = 0
		driftScore.Text = tostring(math.floor(points))
		driftMult.Text = string.format("x%.1f", mult)
		driftTitle.Text = if angle > 40 then "BIG DRIFT" else "DRIFT"
	elseif runOn then
		calm += dt
		driftScore.TextTransparency = math.clamp(calm / K.DriftLinkSeconds, 0, 0.6)
		driftInk.Transparency = driftScore.TextTransparency
		if calm >= K.DriftLinkSeconds then
			driftScore.TextTransparency = 0
			driftInk.Transparency = 0
			endRun(false)
		end
	end

	-- air: nothing under the car
	local char = player.Character
	if model ~= rayModel or char ~= rayChar then
		rayModel, rayChar = model, char
		rayParams.FilterDescendantsInstances = { model, char :: Instance }
	end
	-- (28 Dec) 20 times a second while the wheels are down, every frame in the air
	rayT += dt
	local look20 = airT > 0 or rayT >= 0.05
	local hit = not look20 or workspace:Raycast(pos, Vector3.new(0, -9, 0), rayParams)
	if look20 then
		rayT = 0
	end
	if not hit then
		if airT == 0 then
			takeoff = pos
		end
		airT += dt
	elseif airT > 0 then
		if airT >= K.StuntMinAir and takeoff and report then
			local dist = Vector3.new(pos.X - takeoff.X, 0, pos.Z - takeoff.Z).Magnitude
			report:FireServer("stunt", airT, dist)
		end
		airT = 0
		takeoff = nil
	end

	-- speed traps: crossing a gate's line inside its width
	for _, t in ChallengeData.traps do
		local rel = pos - t.pos
		if math.abs(rel.Y) < 25 and rel.Magnitude < 200 then
			local along = rel:Dot(t.dir)
			local lateral = math.abs(rel:Dot(t.dir:Cross(Vector3.yAxis)))
			local side = if along >= 0 then 1 else -1
			local before = trapSide[t.id]
			if before and before ~= side and lateral <= t.half + 4 and report then
				report:FireServer("trap", t.id, mph)
			end
			trapSide[t.id] = side
		else
			trapSide[t.id] = nil
		end
	end
end

---------------------------------------------------------------------
-- Results from the server
---------------------------------------------------------------------
local function onResult(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "trap" then
		local medal = info.medal
		local title = if medal then string.format("%s  ·  %d MPH", medal, info.mph) else string.format("%d MPH", info.mph)
		local sub = tostring(info.name) .. (if info.newBest then "  ·  NEW BEST" else "  ·  best " .. tostring(info.best) .. " mph")
		if (tonumber(info.cash) or 0) > 0 then
			sub ..= "  +" .. money(info.cash)
		end
		showPopup(title, sub, if medal then MEDAL_COLOR[medal] else Pack.WHITE)
		Audio.cutUp(if medal == "GOLD" then 10 elseif medal == "SILVER" then 6 else 2, "TRAP")
	elseif info.kind == "drift" then
		showPopup(string.format("DRIFT  %d", info.score), "+" .. money(info.cash) .. (if info.newBest then "  ·  NEW BEST" else ""))
		Audio.cutUp(8, "DRIFT")
	elseif info.kind == "stunt" then
		showPopup(string.format("BIG AIR  %.1fs", info.air), string.format("%d studs  +%s%s", math.floor(info.dist), money(info.cash), if info.newBest then "  ·  NEW BEST" else ""))
		Audio.cutUp(6, "AIR")
	end
end

local warned = false
function ChallengesClient.init()
	buildHud()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	task.spawn(function()
		report = remotes:WaitForChild("ChallengeReport", 60) :: RemoteEvent?
		local ev = remotes:WaitForChild("ChallengeEvent", 60) :: RemoteEvent?
		if ev then
			ev.OnClientEvent:Connect(onResult)
		end
	end)
	RunService.Heartbeat:Connect(function(dt)
		stepPopup(dt)
		gui.Enabled = not (UI.modalOpen or Pack.isUp()) and player.PlayerGui:FindFirstChild("PhotoMode") == nil -- (24 Dec: never over an open window)
		local ok, err = pcall(step, math.min(dt, 0.1))
		if not ok and not warned then
			warned = true
			warn("[CityLegends] challenges:", err)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == K.BoardKey then
			if UI.onLeaderboard then -- (24 Dec: the menu's board; this module had an older copy of its own)
				UI.onLeaderboard()
			end
		end
	end)
end

return ChallengesClient
