--[[
	Police (client)
	The chase as a wanted player sees it, the catch bar, and every police car's lights and siren.
	  * Wanted (the server's "Wanted" attribute, 1-5 stars): 1-2 police cars hunt you. They are traffic cars
	    (Traffic.setPolice, 24 Dec 2026): on the real lanes, red lights ignored, never into anyone. None while a
	    police PLAYER is near you (attribute CopNear, server/Crime.lua)
	  * When one catches up (close and in sight), a red zone rings the spot you're at: get out of it within ZoneSeconds
	    or you're BUSTED (the lockup). Out of sight and far enough away for long enough, or past the chase timer:
	    ESCAPED (a bounty)
	  * A police player close to you fills your Catch attribute (decided by the server): the same bar, on both screens
	  * Speed cameras flash (white screen, shutter) when they catch you; everyone sees the flash.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local UI = require(script.Parent:WaitForChild("UI"))

local P = Config.Police
local Theme = Config.Theme
local player = Players.LocalPlayer

local Police = {}

-- the police cars after you (Traffic's cars), and whether each one sees you
local units: { any } = {}
local sees: { [any]: boolean } = {}
local report: RemoteEvent
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local wanted = 0
local loseT = 0
-- the police zone round you: where it is and how long you have left to get out of it
local zone: { center: Vector3, left: number }? = nil
local zoneCooldown = 0
local zoneModel: Model
local zoneText: TextLabel
local showZone: (at: Vector3?) -> ()
local reportedAt = 0 -- busted / escaped sent then, waiting for the server (it may refuse: asked again after 3 s)
local chaseT = 0 -- seconds since this chase started
local chaseLabel: TextLabel
local tick5 = 0

---------------------------------------------------------------------
-- HUD: stars, the busted bar, banners, the camera flash
---------------------------------------------------------------------
local gui: ScreenGui
local stars: { TextLabel } = {}
local bustBar: Frame
local bustFill: Frame
local bustText: TextLabel
local banner: Frame
local bannerTitle: TextLabel
local bannerSub: TextLabel
local flashFrame: Frame
local edgeGlow: Frame
local glow: UIStroke

local function formatCash(n: number): string
	local s = tostring(math.floor(n))
	local f = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if f:sub(1, 1) == "," then
		f = f:sub(2)
	end
	return "$" .. f
end

local function buildHud()
	gui = Instance.new("ScreenGui")
	gui.Name = "PoliceHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 12
	gui.Parent = player:WaitForChild("PlayerGui")

	local row = Instance.new("Frame")
	row.Name = "Stars"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, 8)
	row.Size = UDim2.fromOffset(5 * 34, 34)
	row.BackgroundTransparency = 1
	row.Visible = false
	row.Parent = gui
	for i = 1, 5 do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromOffset(34, 34)
		l.Position = UDim2.fromOffset((i - 1) * 34, 0)
		l.Font = Enum.Font.GothamBlack
		l.Text = "★"
		l.TextSize = 30
		l.TextColor3 = Color3.fromRGB(255, 255, 255)
		l.TextTransparency = 0.75
		l.TextStrokeTransparency = 0.4
		l.Parent = row
		stars[i] = l
	end

	-- the chase timer under the stars
	chaseLabel = Instance.new("TextLabel")
	chaseLabel.Name = "ChaseTimer"
	chaseLabel.AnchorPoint = Vector2.new(0.5, 0)
	chaseLabel.Position = UDim2.new(0.5, 0, 0, 42)
	chaseLabel.Size = UDim2.fromOffset(260, 20)
	chaseLabel.BackgroundTransparency = 1
	chaseLabel.Font = Enum.Font.GothamBlack
	chaseLabel.TextSize = 15
	chaseLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	chaseLabel.TextStrokeTransparency = 0.5
	chaseLabel.Visible = false
	chaseLabel.Parent = gui

	bustBar = Instance.new("Frame")
	bustBar.AnchorPoint = Vector2.new(0.5, 0)
	bustBar.Position = UDim2.new(0.5, 0, 0, 66)
	bustBar.Size = UDim2.fromOffset(220, 26)
	bustBar.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
	bustBar.BackgroundTransparency = 0.15
	bustBar.Visible = false
	bustBar.Parent = gui
	Instance.new("UICorner").Parent = bustBar
	bustFill = Instance.new("Frame")
	bustFill.Size = UDim2.fromScale(0, 1)
	bustFill.BackgroundColor3 = Theme.Danger
	bustFill.Parent = bustBar
	Instance.new("UICorner").Parent = bustFill
	bustText = Instance.new("TextLabel")
	bustText.BackgroundTransparency = 1
	bustText.Size = UDim2.fromScale(1, 1)
	bustText.Font = Enum.Font.GothamBlack
	bustText.TextSize = 13
	bustText.TextColor3 = Color3.new(1, 1, 1)
	bustText.Text = "GET OUT OF THE ZONE"
	bustText.ZIndex = 2
	bustText.Parent = bustBar
	-- the zone's countdown over the bar
	zoneText = Instance.new("TextLabel")
	zoneText.AnchorPoint = Vector2.new(0.5, 1)
	zoneText.Position = UDim2.new(0.5, 0, 0, 64)
	zoneText.Size = UDim2.fromOffset(420, 40)
	zoneText.BackgroundTransparency = 1
	zoneText.Font = Enum.Font.GothamBlack
	zoneText.TextSize = 30
	zoneText.TextColor3 = Color3.fromRGB(255, 60, 60)
	zoneText.TextStrokeTransparency = 0.3
	zoneText.Visible = false
	zoneText.Parent = gui

	banner = Instance.new("Frame")
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.new(0.5, 0, 0.12, 170) -- (under the stars and the loot card on a phone too)
	banner.Size = UDim2.fromOffset(520, 110)
	banner.BackgroundTransparency = 1
	banner.Visible = false
	banner.Parent = gui
	bannerTitle = Instance.new("TextLabel")
	bannerTitle.BackgroundTransparency = 1
	bannerTitle.Size = UDim2.new(1, 0, 0, 64)
	bannerTitle.Font = Enum.Font.GothamBlack
	bannerTitle.TextSize = 58
	bannerTitle.TextStrokeTransparency = 0.3
	bannerTitle.Parent = banner
	bannerSub = Instance.new("TextLabel")
	bannerSub.BackgroundTransparency = 1
	bannerSub.Position = UDim2.fromOffset(0, 66)
	bannerSub.Size = UDim2.new(1, 0, 0, 30)
	bannerSub.Font = Enum.Font.GothamBold
	bannerSub.TextSize = 22
	bannerSub.TextColor3 = Color3.new(1, 1, 1)
	bannerSub.TextStrokeTransparency = 0.4
	bannerSub.Parent = banner

	flashFrame = Instance.new("Frame")
	flashFrame.Size = UDim2.fromScale(1, 1)
	flashFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	flashFrame.BackgroundTransparency = 1
	flashFrame.ZIndex = 20
	flashFrame.Parent = gui

	-- red / blue glow at the screen edges while police are close
	edgeGlow = Instance.new("Frame")
	edgeGlow.Size = UDim2.fromScale(1, 1)
	edgeGlow.BackgroundTransparency = 1
	edgeGlow.Parent = gui
	local st = Instance.new("UIStroke")
	st.Name = "Glow"
	st.Thickness = 18
	st.Transparency = 1
	st.Color = Color3.fromRGB(255, 30, 40)
	st.Parent = edgeGlow
	glow = st
end

local bannerToken = 0
local function showBanner(title: string, sub: string, color: Color3, seconds: number?)
	bannerToken += 1
	local my = bannerToken
	bannerTitle.Text = title
	bannerTitle.TextColor3 = color
	bannerSub.Text = sub
	banner.Visible = true
	banner.Size = UDim2.fromOffset(620, 130)
	TweenService:Create(banner, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(520, 110) }):Play()
	task.delay(seconds or 3, function()
		if bannerToken == my then
			banner.Visible = false
		end
	end)
end

local function setStars(level: number, blinking: boolean)
	local row = stars[1].Parent :: Frame
	row.Visible = level > 0
	local on = not blinking or (os.clock() * 3) % 1 < 0.6
	for i, l in stars do
		local lit = i <= level
		l.TextColor3 = if lit then Color3.fromRGB(255, 214, 64) else Color3.fromRGB(255, 255, 255)
		l.TextTransparency = if lit then (if on then 0 else 0.6) else 0.8
	end
end

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function target(): (Vector3?, Vector3, number, number)
	-- the player's position, velocity, speed and half length (in a car or on foot)
	local root = Driving.getRoot()
	if root then
		local m = Driving.getModel()
		local half = if m then ((m:GetAttribute("Length") :: number?) or 14) / 2 else 7
		local v = root.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		return root.Position, flat, flat.Magnitude, half
	end
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if hrp then
		local v = hrp.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		return hrp.Position, flat, flat.Magnitude, 1
	end
	return nil, Vector3.zero, 0, 0
end

local function groundY(pos: Vector3, fallback: number): number
	local hit = workspace:Raycast(pos + Vector3.new(0, 18, 0), Vector3.new(0, -50, 0), rayParams)
	return if hit then hit.Position.Y else fallback
end

local function lineOfSight(a: Vector3, b: Vector3): boolean
	local from = a + Vector3.new(0, 3, 0)
	local dir = (b + Vector3.new(0, 3, 0)) - from
	return workspace:Raycast(from, dir, rayParams) == nil
end

---------------------------------------------------------------------
-- Light bars and sirens: the chasing cars' and every police player's patrol car
---------------------------------------------------------------------
local RED, RED_OFF = Color3.fromRGB(255, 30, 30), Color3.fromRGB(90, 0, 0)
local BLUE, BLUE_OFF = Color3.fromRGB(40, 90, 255), Color3.fromRGB(0, 10, 90)
type Bar = { red: BasePart, blue: BasePart, siren: Sound?, on: boolean }
local bars: { [Model]: Bar } = {}

local function paint(b: Bar, red: boolean, blue: boolean)
	b.red.Material = if red then Enum.Material.Neon else Enum.Material.SmoothPlastic
	b.blue.Material = if blue then Enum.Material.Neon else Enum.Material.SmoothPlastic
	b.red.Color = if red then RED else RED_OFF
	b.blue.Color = if blue then BLUE else BLUE_OFF
end

local function setBar(model: Model, on: boolean)
	local b = bars[model]
	if b and not b.red:IsDescendantOf(model) then
		b = nil :: any -- (the car got a new body)
	end
	if not b then
		local kit = model:FindFirstChild("LightBar", true)
		local red = kit and kit:FindFirstChild("Red", true)
		local blue = kit and kit:FindFirstChild("Blue", true)
		if not (red and blue) then
			return
		end
		b = { red = red :: BasePart, blue = blue :: BasePart, siren = nil, on = true }
		bars[model] = b
	end
	if b.on == on and (not on or b.siren) then
		return
	end
	b.on = on
	paint(b, false, false)
	local snd = b.siren
	if on and not snd then
		local id = Audio.pickCustom("Siren")
		if id then
			local new = Instance.new("Sound")
			new.Name = "Siren"
			new.SoundId = id
			new.Looped = true
			new.Volume = if model.Name == player.Name then 0.25 else 0.5
			new.RollOffMinDistance = 30
			new.RollOffMaxDistance = 600
			new.Parent = b.red
			snd, b.siren = new, new
		end
	end
	if snd then
		snd.Playing = on
	end
end

-- a police player's patrol car: the light bar goes on its roof here (the body itself is put on by each client)
local function dressPatrol(car: Model)
	local root = car.PrimaryPart
	local skin = car:FindFirstChild("Skin")
	local kit = ReplicatedStorage:FindFirstChild("CrimeKit")
	local template = kit and kit:FindFirstChild("LightBar")
	if not (root and skin and template) then
		return
	end
	-- the roof: the top of the big pieces that lie over the car's middle
	local top = -math.huge
	for _, d in skin:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local cf = root.CFrame:ToObjectSpace(d.CFrame)
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local half = d.Size / 2
			local hx = math.abs(r.X) * half.X + math.abs(u.X) * half.Y + math.abs(l.X) * half.Z
			local hy = math.abs(r.Y) * half.X + math.abs(u.Y) * half.Y + math.abs(l.Y) * half.Z
			local hz = math.abs(r.Z) * half.X + math.abs(u.Z) * half.Y + math.abs(l.Z) * half.Z
			if hx > 1.2 and hz > 1 and math.abs(cf.X) < hx and math.abs(cf.Z) < hz then
				top = math.max(top, cf.Y + hy)
			end
		end
	end
	if top == -math.huge then
		return
	end
	local b = template:Clone() :: Model
	b.Name = "LightBar"
	b:PivotTo(root.CFrame * CFrame.new(0, top - 0.03, 0.4))
	for _, d in b:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = false, false, false, false
			d.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = root, d
			w.Parent = d
		end
	end
	b.Parent = skin -- (in the skin: CarSkin hides every other part of the car)
end

-- 5 times a second
local barPhase = false
local function stepBars()
	barPhase = not barPhase -- (2.5 flashes a second: under the limit of 3)
	local phase = barPhase
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, car in if cars then cars:GetChildren() else {} do
		if car:IsA("Model") and car:GetAttribute("JobCar") == "police" then
			if not car:FindFirstChild("LightBar", true) then
				dressPatrol(car)
			end
			setBar(car, car:GetAttribute("Siren") == true)
		end
	end
	for _, u in units do
		setBar(u.model, wanted > 0)
	end
	for model, b in bars do
		if model.Parent == nil then
			bars[model] = nil
		elseif b.on then
			paint(b, phase, not phase)
		end
	end
end

---------------------------------------------------------------------
-- The police zone on the ground: a faint red disc, a glowing ring and a low wall of light
---------------------------------------------------------------------
local ZONE_SEGS = 40
local function buildZone()
	zoneModel = Instance.new("Model")
	zoneModel.Name = "PoliceZone"
	local function piece(name: string, size: Vector3, transparency: number, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromRGB(255, 40, 40)
		p.Transparency = transparency
		p.Size = size
		if shape then
			p.Shape = shape
		end
		p.Parent = zoneModel
		return p
	end
	local R = P.ZoneRadius
	piece("Disc", Vector3.new(0.2, R * 2, R * 2), 0.88, Enum.PartType.Cylinder)
	for i = 1, ZONE_SEGS do
		piece("Ring", Vector3.new(2 * math.pi * R / ZONE_SEGS + 0.3, 0.6, 1.2), 0.2)
		piece("Wall", Vector3.new(2 * math.pi * R / ZONE_SEGS + 0.3, 6, 0.3), 0.75)
	end
end

-- shows the zone round `at` on the ground (nil hides it)
showZone = function(at: Vector3?)
	if not at then
		zoneModel.Parent = nil
		return
	end
	local y = groundY(at, at.Y - 2)
	local R = P.ZoneRadius
	local ring, wall = 0, 0
	for _, p in zoneModel:GetChildren() do
		local part = p :: BasePart
		if part.Name == "Disc" then
			part.CFrame = CFrame.new(at.X, y + 0.12, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
		else
			local i = if part.Name == "Ring" then ring else wall
			local a = (i + 0.5) / ZONE_SEGS * 2 * math.pi
			local h = if part.Name == "Ring" then 0.3 else 3
			part.CFrame = CFrame.new(at.X + math.cos(a) * R, y + h, at.Z + math.sin(a) * R) * CFrame.Angles(0, -a + math.pi / 2, 0)
			if part.Name == "Ring" then
				ring += 1
			else
				wall += 1
			end
		end
	end
	zoneModel.Parent = workspace
end

---------------------------------------------------------------------
-- Main loop
---------------------------------------------------------------------
-- the wanted player a police player is closest to catching
local function suspect(): (Player?, number)
	local best, bestK = nil, 0
	for _, p in Players:GetPlayers() do
		local k = p:GetAttribute("Catch")
		if p ~= player and type(k) == "number" and k > bestK then
			best, bestK = p, k
		end
	end
	return best, bestK
end

local seen, closest = false, math.huge
local nearSees = false -- the closest police car sees you

local function update(dt: number)
	dt = math.min(dt, 0.1)
	local tPos, tVel = target()
	local level = wanted
	local stars5 = math.clamp(level, 1, 5)
	local copNear = player:GetAttribute("CopNear")
	-- while the streets round you still load (out of the lockup, a jump) the chase waits, and starts with a few seconds' head start
	local hold = Driving.loadHold == true
	gui.Enabled = not hold
	if hold then
		zoneCooldown = 6
		if zone then
			zone = nil
			showZone(nil)
		end
	end

	tick5 += dt
	if tick5 > 0.2 then
		tick5 = 0
		-- the police cars: only in a chase, none near a police player, gone when it ends
		if P.Cars ~= false and (level > 0 or #units > 0) then
			local want = 0
			if level > 0 and tPos and not copNear and not hold then
				want = math.min(math.floor(1 + level * P.UnitsPerStar), if LowEnd.on then 1 else P.MaxUnits)
			end
			units = Traffic.setPolice(want, if level > 0 then tPos else nil, tVel, Config.mphToSps(P.ChaseMph[stars5]))
		end
		-- who sees you
		seen, closest, nearSees = false, math.huge, false
		if tPos and level > 0 and #units > 0 then
			local ignore: { Instance } = {}
			for _, n in { "Traffic", "PlayerCars" } do
				table.insert(ignore, workspace:FindFirstChild(n))
			end
			for _, p in Players:GetPlayers() do
				table.insert(ignore, p.Character)
			end
			rayParams.FilterDescendantsInstances = ignore
			for _, u in units do
				local d = (u.pos - tPos).Magnitude
				local los = d < P.LoseRange and lineOfSight(u.pos, tPos)
				seen = seen or los
				if d < closest then
					closest, nearSees = d, los
				end
			end
		end
		stepBars()
		UI.setChase(level > 0 or player:GetAttribute("Lockup") ~= nil)
	end

	if level == 0 then
		loseT, chaseT = 0, 0
		if zone then
			zone = nil
			showZone(nil)
		end
	elseif tPos and not hold and os.clock() - reportedAt > 3 then
		-- the police zone: a unit that catches up rings you in; out of it in time or busted
		zoneCooldown = math.max(0, zoneCooldown - dt)
		if not zone then
			-- (24 Dec) only when you are slow or stopped: at speed you were out of it in a second, again and again
			if zoneCooldown <= 0 and closest < P.ZoneTrigger and nearSees and tVel.Magnitude < Config.mphToSps(P.ZoneMph) then
				zone = { center = tPos, left = P.ZoneSeconds }
				showZone(tPos)
				Audio.play("CameraFlash", 0.4)
			end
		else
			local z = zone :: { center: Vector3, left: number }
			local off = Vector3.new(tPos.X - z.center.X, 0, tPos.Z - z.center.Z).Magnitude
			if off > P.ZoneRadius then
				zone = nil
				zoneCooldown = P.ZoneCooldown
				showZone(nil)
				showBanner("OUT OF THE ZONE", "Keep going!", Theme.Accent, 1.5)
			else
				z.left -= dt
				if z.left <= 0 then
					zone = nil
					showZone(nil)
					reportedAt = os.clock()
					report:FireServer("busted")
				end
			end
		end
		-- escaped: nobody sees you for long enough, or the chase runs out of time (owner: a timer when the police
		-- stop chasing). A police player who could still see you (CopNear 2) stops both clocks
		if copNear == 2 then
			loseT = 0
		else
			loseT = if seen then 0 else loseT + dt
			chaseT += dt
			if loseT >= P.LoseSeconds[stars5] or chaseT >= P.ChaseSeconds[stars5] then
				reportedAt = os.clock()
				report:FireServer("escaped")
			end
		end
	end

	-- HUD: one bar for the zone and for being caught (or catching)
	setStars(level, level > 0 and loseT > 0.6)
	local z = zone
	local caught = player:GetAttribute("Catch")
	local fill, words, color = 0, "", Theme.Danger
	if type(caught) == "number" and level > 0 then
		fill, words = caught, "POLICE ARE CATCHING YOU"
	elseif z then
		fill, words = z.left / P.ZoneSeconds, "GET OUT OF THE ZONE"
	elseif player:GetAttribute("Officer") then
		local who, k = suspect()
		if who then
			-- (only the one you are close to: the bar is the server's, for every officer in range)
			local mine, theirs = target(), who.Character and who.Character.PrimaryPart
			local cars = workspace:FindFirstChild("PlayerCars")
			local car = cars and cars:FindFirstChild(who.Name)
			local at = if theirs then theirs.Position elseif car and car:IsA("Model") then car:GetPivot().Position else nil
			if mine and at and (mine - at).Magnitude < 120 then
				fill, words, color = k, "CATCHING " .. who.DisplayName .. ": STAY CLOSE", Theme.Accent
			end
		end
	end
	bustBar.Visible = words ~= ""
	if words ~= "" then
		bustFill.Size = UDim2.fromScale(math.clamp(fill, 0, 1), 1)
		bustFill.BackgroundColor3 = color
		if bustText:GetAttribute("Words") ~= words then
			bustText:SetAttribute("Words", words)
			bustText.Text = words
		end
	end
	zoneText.Visible = z ~= nil
	chaseLabel.Visible = level > 0 and z == nil
	if chaseLabel.Visible then
		if copNear == 2 then
			chaseLabel.Text = "GET AWAY FROM THE POLICE"
		else
			local left = math.max(0, math.ceil(P.ChaseSeconds[stars5] - chaseT))
			chaseLabel.Text = string.format("POLICE GIVE UP IN %d:%02d", left // 60, left % 60)
		end
	end
	if z then
		zoneText.Text = string.format("POLICE ZONE  ·  %d", math.ceil(z.left))
		local pulse = (os.clock() * 2) % 1 < 0.5
		for _, p in zoneModel:GetChildren() do
			if p:IsA("BasePart") and p.Name == "Ring" then
				p.Transparency = if pulse then 0.15 else 0.45
			end
		end
	end
	if level > 0 and closest < 140 then
		-- (2 changes a second: under the flash limit)
		local phase = (os.clock() * 1.5) % 1 < 0.5
		glow.Color = if phase then Color3.fromRGB(255, 30, 40) else Color3.fromRGB(40, 90, 255)
		glow.Transparency = 0.55 + 0.4 * (closest / 140)
	elseif glow.Transparency < 1 then
		glow.Transparency = 1
	end
end

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "wanted" then
		local level = tonumber(info.level) or 0
		local old = wanted
		wanted = level
		reportedAt = 0
		loseT = 0
		if old == 0 then
			chaseT = 0
		end
		if level == 0 and zone then
			zone = nil
			showZone(nil)
		end
		if level > old and level > 0 then
			local why = if info.reason == "camera" then "SPEED CAMERA"
				elseif info.reason == "spotted" then "SPOTTED SPEEDING"
				elseif info.reason == "rammed" then "ASSAULT ON POLICE"
				elseif info.reason == "bank" then "BANK ROBBERY"
				elseif info.reason == "atm" then "ATM BROKEN OPEN"
				elseif info.reason == "breakout" then "YOU BROKE OUT"
				else "POLICE ARE COMING"
			showBanner(string.rep("★", level), why, Color3.fromRGB(255, 214, 64), 2.5)
		end
	elseif info.kind == "camera" then
		flashFrame.BackgroundTransparency = 0.05
		TweenService:Create(flashFrame, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		Audio.play("CameraFlash", 0.8)
		showBanner("SPEED CAMERA", `{info.kmh} KM/H  ·  LIMIT {info.limit}  ·  FINE {formatCash(tonumber(info.fine) or 0)}`, Theme.Warning, 3)
	elseif info.kind == "flash" then
		local cams = workspace:FindFirstChild("SpeedCameras")
		local cam = if cams then cams:FindFirstChild("SpeedCamera" .. tostring(info.id)) else nil
		local lens = if cam then cam:FindFirstChild("Lens") else nil
		local light = if lens then lens:FindFirstChild("Flash") :: PointLight? else nil
		if light then
			light.Enabled = true
			light.Brightness = 12
			local fade = TweenService:Create(light, TweenInfo.new(0.4), { Brightness = 0 })
			fade.Completed:Connect(function()
				light.Enabled = false
			end)
			fade:Play()
		end
	elseif info.kind == "busted" then
		wanted = 0
		local fine = tonumber(info.fine) or 0
		showBanner("BUSTED", if fine > 0 then `Fine {formatCash(fine)}` elseif info.by then "Caught by " .. tostring(info.by) else "Off to the lockup", Theme.Danger, 3)
		Audio.crash(0.4)
	elseif info.kind == "escaped" then
		wanted = 0
		reportedAt = 0
		showBanner("ESCAPED", `Bounty +{formatCash(tonumber(info.reward) or 0)}`, Theme.Money, 4)
		Audio.cutUp(3, "ESCAPED")
	elseif info.kind == "norob" then
		UI.toast("Police can't rob: quit the job first", Theme.Warning)
	end
end

function Police.getWanted(): number
	return wanted
end

-- where the police cars are (the minimap's blips)
function Police.getUnitPositions(): { Vector3 }
	local out = {}
	for _, u in units do
		if u.model.Parent and wanted > 0 then
			table.insert(out, u.pos)
		end
	end
	return out
end

function Police.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	report = remotes:WaitForChild("PoliceReport") :: RemoteEvent
	local event = remotes:WaitForChild("PoliceEvent") :: RemoteEvent
	buildHud()
	buildZone()
	wanted = (player:GetAttribute("Wanted") :: number?) or 0
	event.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("Wanted"):Connect(function()
		wanted = (player:GetAttribute("Wanted") :: number?) or 0
	end)
	RunService.Heartbeat:Connect(update)
end

return Police
