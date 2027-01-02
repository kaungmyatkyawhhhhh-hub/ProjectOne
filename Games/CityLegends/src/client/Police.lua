--[[
	Police (client)
	The stars as a wanted player sees them, the catch bar, and every patrol car's lights and siren.
	  * Only police PLAYERS chase you (owner, 24 Dec 2026: "In jailbreak, theres no AI police. AI police is annoying
	    too"): never put computer police back
	  * Wanted (1-5 stars) and WantedLeft (seconds) come from the server (server/Police.lua); the clock stands still
	    while a police player is near you (attribute CopNear, server/Crime.lua)
	  * A police player close to you fills your Catch attribute (decided by the server): the same bar, on both screens
	  * Speed cameras flash (white screen, shutter) when they catch you; everyone sees the flash.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JobRules = require(Shared:WaitForChild("JobRules"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) -- (silent while an event of the bank is off)
local CarLamps = require(script.Parent:WaitForChild("CarLamps"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))

local Theme = Config.Theme
local player = Players.LocalPlayer

local Police = {}

local wanted = 0
local chaseLabel: TextLabel
local tick5 = 0

---------------------------------------------------------------------
-- HUD: stars, the busted bar, banners, the camera flash
---------------------------------------------------------------------
local gui: ScreenGui
local STAR_ON = Color3.fromRGB(232, 66, 58)
local STAR_OFF = Color3.fromRGB(92, 98, 108)
local stars: { any } = {}
local bustBar: any
local bustFills: { [string]: any } = {} -- [accent] = { bar, fill }
local bustText: TextLabel
local banner: any
local bannerPop: UIScale
local bannerTitle: TextLabel
local bannerSub: TextLabel
local flashFrame: Frame
local glow: { any } = {} -- the light at the left and right edge

local formatCash = UI.formatCash

local function buildHud()
	gui = Instance.new("ScreenGui")
	gui.Name = "PoliceHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 12
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	-- (24 Dec) stars, clock and catch bar in one frame, sized like the rest of the HUD (on a PC they were tiny)
	local top = Pack.scaled({ Name = "Top", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(340, 100), Parent = gui }, if UI.isTouch then 1 else 1.7)
	local row = Instance.new("Frame")
	row.Name = "Stars"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, 8)
	row.Size = UDim2.fromOffset(5 * 34, 34)
	row.BackgroundTransparency = 1
	row.Visible = false
	row.Parent = top
	-- (24 Dec) the kit's stars: red while they count, on a dark star a little bigger (seen on a white sky too)
	for i = 1, 5 do
		local back = Pack.icon("star", 36, { Name = "Star", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((i - 0.5) * 34, 17), ImageColor3 = Pack.INK, ImageTransparency = 0.15, Parent = row })
		stars[i] = Pack.icon("star", 27, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = STAR_OFF, ZIndex = 2, Parent = back })
	end

	-- the chase timer under the stars
	chaseLabel = Pack.text("", 14.5, 4, { Name = "ChaseTimer", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.fromOffset(270, 20), Visible = false, Parent = top })

	-- the catch bar: a small tile with its words over the bar (red: they catch you; white: you catch someone)
	-- (a small phone: a little to the right, off the MENU tile, which ends at 254; the loot card does the same)
	local cam = workspace.CurrentCamera
	local aside = if UI.isTouch and cam then math.clamp(254 + 140 - cam.ViewportSize.X / Pack.scaleNow() / 2, 0, 60) else 0
	bustBar = Pack.strip({ Name = "Catch", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, aside, 0, 65), Size = UDim2.fromOffset(280, 40), Visible = false, Parent = top })
	for _, accent in { "red", "grey" } do
		local bar, fill = Pack.bar({ Accent = accent, Position = UDim2.new(0, 9, 1, -11), Size = UDim2.new(1, -18, 0, 5), ZIndex = 2, Parent = bustBar })
		fill.ZIndex = 3
		bustFills[accent] = { bar, fill }
	end
	bustText = Pack.text("", 18, 4, { Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 23), ZIndex = 2, Parent = bustBar })
	Pack.fitLine(bustText, function()
		return Pack.textSize(18)
	end, 9)

	-- the big words (wanted, caught, away, a speed camera), under whatever is up at the top
	local touch = UI.isTouch
	banner = Pack.scaled({ Name = "Banner", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if touch then 100 else 190), Size = if touch then UDim2.fromOffset(420, 66) else UDim2.fromOffset(900, 150), Visible = false, Parent = gui })
	TopRow.add("Stars", row)
	TopRow.add("Timer", chaseLabel, chaseLabel)
	TopRow.add("Catch", bustBar)
	TopRow.add("Banner", banner)
	local words = Pack.new("Frame", { Name = "Words", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = banner })
	bannerPop = Pack.new("UIScale", { Parent = words })
	bannerTitle = Pack.text("", if touch then 34 else 76, if touch then 7 else 14, { Size = UDim2.new(1, 0, 0.64, 0), Parent = words })
	bannerSub = Pack.text("", if touch then 14.5 else 28, if touch then 4 else 7, { Position = UDim2.fromScale(0, 0.64), Size = UDim2.fromScale(1, 0.36), Parent = words })

	flashFrame = Instance.new("Frame")
	flashFrame.Size = UDim2.fromScale(1, 1)
	flashFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	flashFrame.BackgroundTransparency = 1
	flashFrame.ZIndex = 20
	flashFrame.Parent = gui

	-- red / blue light from the sides while police are close: soft, gone before the middle of the screen
	for i = 1, 2 do
		local side = Pack.new("Frame", { Name = "Light", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(i - 1, 0), Position = UDim2.fromScale(i - 1, 0), Size = UDim2.fromScale(0.09, 1), Visible = false, ZIndex = 0, Parent = gui })
		Pack.new("UIGradient", { Rotation = if i == 1 then 0 else 180, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.68), NumberSequenceKeypoint.new(0.45, 0.91), NumberSequenceKeypoint.new(1, 1) }), Parent = side })
		glow[i] = side
	end
end

local bannerToken = 0
local function showBanner(title: string, sub: string, color: Color3, seconds: number?)
	bannerToken += 1
	local my = bannerToken
	bannerTitle.Text = title
	bannerTitle.TextColor3 = color
	bannerSub.Text = sub
	UI.setBigWords(true)
	banner.Visible = true
	bannerPop.Scale = 1.2
	TweenService:Create(bannerPop, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(seconds or 3, function()
		if bannerToken == my then
			banner.Visible = false
			UI.setBigWords(false)
		end
	end)
end

local function setStars(level: number, blinking: boolean)
	local row = stars[1].Parent.Parent :: Frame
	row.Visible = level > 0
	local on = not blinking or (os.clock() * 3) % 1 < 0.6
	for i, l in stars do
		local lit = i <= level
		l.ImageColor3 = if lit then STAR_ON else STAR_OFF
		l.ImageTransparency = if lit then (if on then 0 else 0.6) else 0.35
	end
end

---------------------------------------------------------------------
-- Light bars and sirens: every police player's patrol car
---------------------------------------------------------------------
local RED, RED_OFF = Color3.fromRGB(255, 30, 30), Color3.fromRGB(90, 0, 0)
local BLUE, BLUE_OFF = Color3.fromRGB(40, 90, 255), Color3.fromRGB(0, 10, 90)
type Bar = { red: BasePart, blue: BasePart, siren: Sound?, on: boolean, lamp: PointLight?, spot: Attachment?, odd: boolean? }
local bars: { [Model]: Bar } = {}
local OWN_BAR = { police_hilux = true, police_mark2 = true, police_crown = true }

local function paint(b: Bar, red: boolean, blue: boolean)
	b.red.Material = if red then Enum.Material.Neon else Enum.Material.SmoothPlastic
	b.blue.Material = if blue then Enum.Material.Neon else Enum.Material.SmoothPlastic
	b.red.Color = if red then RED else RED_OFF
	b.blue.Color = if blue then BLUE else BLUE_OFF
end

local function ownBar(model: Model): (BasePart?, BasePart?)
	local skin = model:FindFirstChild("Skin")
	local red: BasePart?, blue: BasePart? = nil, nil
	for _, d in if skin then skin:GetDescendants() else {} do
		local name = d:GetAttribute("SrcName")
		if name == "Beacon_BarL" then
			red = d :: BasePart
		elseif name == "Beacon_BarR" then
			blue = d :: BasePart
		end
	end
	return red, blue
end

local function setBar(model: Model, on: boolean, loud: boolean)
	local b = bars[model]
	if b and not b.red:IsDescendantOf(model) then
		b = nil :: any -- (the car got a new body)
	end
	if not b then
		local kit = model:FindFirstChild("LightBar", true)
		local red = kit and kit:FindFirstChild("Red", true)
		local blue = kit and kit:FindFirstChild("Blue", true)
		if not kit then -- (2 Jan 2027: a model with its own bar, left red, right blue)
			red, blue = ownBar(model)
		end
		if not (red and blue) then
			return
		end
		b = { red = red :: BasePart, blue = blue :: BasePart, siren = nil, on = true }
		bars[model] = b
	end
	if b.siren and b.siren.Playing ~= (on and loud) then
		b.siren.Playing = on and loud
	end
	if b.on == on and (not on or not loud or b.siren) then
		return
	end
	b.on = on
	paint(b, false, false)
	if b.lamp and not on then
		b.lamp.Enabled = false
	end
	local snd = b.siren
	if on and loud and not snd then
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
		snd.Playing = on and loud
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
	local lit: { any } = {}
	local eye = workspace.CurrentCamera.CFrame.Position
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, car in if cars then cars:GetChildren() else {} do
		if car:IsA("Model") and car:GetAttribute("JobCar") == "police" then
			if not OWN_BAR[tostring(car:GetAttribute("CarId"))] and not car:FindFirstChild("LightBar", true) then
				dressPatrol(car)
			end
			setBar(car, JobRules.beacons(car), car:GetAttribute("Siren") == true) -- (by the switch: the lights alone)
		end
	end
	for model, b in bars do
		if model.Parent == nil then
			bars[model] = nil
		elseif b.on then
			if b.odd == nil then
				b.odd = math.random() < 0.5 -- (each car on its own beat, as real ones)
			end
			local red = phase ~= b.odd
			paint(b, red, not red)
			table.insert(lit, { b = b, red = red, d = (b.red.Position - eye).Magnitude })
		end
	end
	-- (31 Dec) the colour lands on the road and the walls: one light without shadows, on the nearest four; on a weak phone the nearest
	table.sort(lit, function(x, y)
		return x.d < y.d
	end)
	local night = 0.25 + 0.75 * CarLamps.night()
	for i, e in lit do
		local show = i <= (if LowEnd.on then 1 else 4) and e.d < 260
		local lamp = e.b.lamp
		if show and not (lamp and lamp.Parent) then
			local spot = Instance.new("Attachment") -- (beside the car, on the side of its colour: two pools, not one wash)
			spot.Name = "PatrolGlow"
			spot.Parent = e.b.red
			lamp = Instance.new("PointLight")
			lamp.Name = "PatrolGlow"
			lamp.Range = 22
			lamp.Shadows = false
			lamp.Parent = spot
			e.b.lamp, e.b.spot = lamp, spot
		end
		if lamp then
			lamp.Enabled = show
			local red, blue = e.b.red.Position, e.b.blue.Position
			local side = if (red - blue).Magnitude > 0.05 then (red - blue).Unit else Vector3.xAxis
			e.b.spot.WorldPosition = (red + blue) / 2 + side * (if e.red then 5.5 else -5.5) - Vector3.new(0, 1.5, 0)
			lamp.Brightness = 3 * night
			lamp.Color = if e.red then RED else BLUE
		end
	end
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

-- where a player is: on foot or in their car
local function whereIs(p: Player): Vector3?
	local root = p.Character and p.Character.PrimaryPart
	if root then
		return root.Position
	end
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(p.Name)
	return if car and car:IsA("Model") then car:GetPivot().Position else nil
end

local function update(dt: number)
	local level = wanted
	local copNear = player:GetAttribute("CopNear") ~= nil
	-- (not over the loading streets, an open window or photo mode)
	gui.Enabled = Driving.loadHold ~= true and not (UI.modalOpen or Pack.isUp()) and player.PlayerGui:FindFirstChild("PhotoMode") == nil

	tick5 += dt
	if tick5 > 0.2 then
		tick5 = 0
		stepBars()
		UI.setChase(level > 0 or player:GetAttribute("Lockup") ~= nil)
	end

	-- HUD: one bar for being caught (or catching)
	local left = (player:GetAttribute("WantedLeft") :: number?) or 0
	setStars(level, not copNear and left <= 10)
	local caught = player:GetAttribute("Catch")
	local fill, words, accent = 0, "", "red"
	if type(caught) == "number" and level > 0 then
		fill, words = caught, "POLICE ARE STOPPING YOUR CAR"
	elseif player:GetAttribute("Officer") then
		local who, k = suspect()
		if who then
			-- (only the one you are close to: the bar is the server's, for every officer in range)
			local mine, at = whereIs(player), whereIs(who)
			if mine and at and (mine - at).Magnitude < 120 then
				fill, words, accent = k, "STOPPING " .. who.DisplayName .. ": STAY CLOSE", "grey"
			end
		end
	end
	bustBar.Visible = words ~= ""
	if words ~= "" then
		for a, b in bustFills do
			b[1].Visible = a == accent
		end
		bustFills[accent][2].Size = UDim2.fromScale(math.clamp(fill, 0, 1), 1)
		if bustText:GetAttribute("Words") ~= words then
			bustText:SetAttribute("Words", words)
			bustText.Text = words
		end
	end
	chaseLabel.Visible = level > 0
	if level > 0 then
		local line = if copNear then "GET AWAY FROM THE POLICE" else string.format("WANTED FOR %d:%02d", left // 60, left % 60)
		if chaseLabel:GetAttribute("Words") ~= line then
			chaseLabel:SetAttribute("Words", line)
			chaseLabel.Text = line
		end
	end
	local lights = level > 0 and copNear
	-- (under the flash limit of 3 a second)
	local phase = (os.clock() * 1.5) % 1 < 0.5
	for i, side in glow do
		side.Visible = lights
		if lights then
			side.BackgroundColor3 = if phase == (i == 1) then Color3.fromRGB(255, 30, 40) else Color3.fromRGB(40, 90, 255)
		end
	end
end

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "wanted" then
		local level = tonumber(info.level) or 0
		-- (27 Dec) the server's own count from before: the Wanted attribute gets here first and had already changed `wanted`
		local old = tonumber(info.old) or wanted
		wanted = level
		if old == 0 and level > 0 then
			SoundPlay.play("Wanted", 1)
		end
		if level > old and level > 0 and info.reason ~= "eye" then -- (a street camera: client/HeatClient says it)
			local why = if info.reason == "camera" then "SPEED CAMERA"
				elseif info.reason == "bank" then "BANK ROBBERY"
				elseif info.reason == "atm" then "ATM BROKEN OPEN"
				elseif info.reason == "breakout" then "YOU BROKE OUT"
				elseif info.reason == "gems" then "GEM ROBBERY"
				elseif info.reason == "sedona" then "HOTEL ROBBERY"
				elseif info.reason == "central" then "BANK ROBBERY"
				elseif info.reason == "truck" then "CASH TRUCK"
				elseif info.reason == "car theft" then "CAR STOLEN"
				else ""
			showBanner("YOU ARE A CRIMINAL", why, STAR_ON, 2.5) -- (how many stars: they are at the top)
		end
	elseif info.kind == "camera" then
		flashFrame.BackgroundTransparency = 0.05
		TweenService:Create(flashFrame, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		Audio.play("CameraFlash", 0.8)
		showBanner("SPEED CAMERA", `{info.kmh} KM/H  ·  LIMIT {info.limit}  ·  FINE {formatCash(tonumber(info.fine) or 0)}`, Pack.WHITE, 3)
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
		showBanner("BUSTED", if fine > 0 then `Fine {formatCash(fine)}` elseif info.by then "Caught by " .. tostring(info.by) elseif info.why == "shutter" then "The shutter locked you in" else "Off to the lockup", STAR_ON, 3)
		Audio.play("RobCaught", 0.9)
	elseif info.kind == "escaped" then
		wanted = 0
		local reward = tonumber(info.reward) or 0
		showBanner("ESCAPED", if reward > 0 then `Bounty +{formatCash(reward)}` else "You are a civilian again", Theme.Money, 4)
		if not SoundPlay.play("Escaped", 1) then
			Audio.cutUp(3, "ESCAPED")
		end
	elseif info.kind == "norob" then
		UI.toast("Do it again and you lose your police job", Theme.Warning)
	elseif info.kind == "turned" then
		UI.toast("You are not police any more", Theme.Danger)
	end
end

function Police.getWanted(): number
	return wanted
end

-- where the police players are while you are wanted (the minimap's blips)
function Police.getUnitPositions(): { Vector3 }
	local out = {}
	if wanted > 0 then
		for _, p in Players:GetPlayers() do
			local at = if p ~= player and p:GetAttribute("Officer") then whereIs(p) else nil
			if at then
				table.insert(out, at)
			end
		end
	end
	return out
end

function Police.init()
	local event = Ask.remote("PoliceEvent") :: RemoteEvent?
	if not event then
		return
	end
	buildHud()
	wanted = (player:GetAttribute("Wanted") :: number?) or 0
	event.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("Wanted"):Connect(function()
		wanted = (player:GetAttribute("Wanted") :: number?) or 0
	end)
	RunService.Heartbeat:Connect(update)
end

return Police
