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
local Driving = require(script.Parent:WaitForChild("Driving"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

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
		-- (24 Dec) the HUD's thick black outline
		Pack.new("UIStroke", { Color = Pack.INK, Thickness = if UI.isTouch then 2 else 3, Parent = l })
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
	Pack.new("UIStroke", { Color = Pack.INK, Thickness = 2, Parent = chaseLabel })
	chaseLabel.Visible = false
	chaseLabel.Parent = top

	bustBar = Instance.new("Frame")
	bustBar.AnchorPoint = Vector2.new(0.5, 0)
	bustBar.Position = UDim2.new(0.5, 0, 0, 66)
	bustBar.Size = UDim2.fromOffset(220, 26)
	bustBar.BackgroundColor3 = Pack.BAR
	bustBar.BorderSizePixel = 0
	bustBar.Visible = false
	bustBar.Parent = top
	Pack.new("UIStroke", { Color = Pack.INK, Thickness = if UI.isTouch then 2 else 3, LineJoinMode = Enum.LineJoinMode.Miter, Parent = bustBar })
	bustFill = Instance.new("Frame")
	bustFill.Size = UDim2.fromScale(0, 1)
	bustFill.BackgroundColor3 = Theme.Danger
	bustFill.BorderSizePixel = 0
	bustFill.Parent = bustBar
	bustText = Instance.new("TextLabel")
	bustText.BackgroundTransparency = 1
	bustText.Size = UDim2.fromScale(1, 1)
	bustText.Font = Enum.Font.GothamBlack
	bustText.TextSize = 13
	bustText.TextColor3 = Color3.new(1, 1, 1)
	bustText.ZIndex = 2
	bustText.Parent = bustBar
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
-- Light bars and sirens: every police player's patrol car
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
	for model, b in bars do
		if model.Parent == nil then
			bars[model] = nil
		elseif b.on then
			paint(b, phase, not phase)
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
	gui.Enabled = Driving.loadHold ~= true -- (not over the loading streets)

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
	local fill, words, color = 0, "", Theme.Danger
	if type(caught) == "number" and level > 0 then
		fill, words = caught, "POLICE ARE CATCHING YOU"
	elseif player:GetAttribute("Officer") then
		local who, k = suspect()
		if who then
			-- (only the one you are close to: the bar is the server's, for every officer in range)
			local mine, at = whereIs(player), whereIs(who)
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
	chaseLabel.Visible = level > 0
	if level > 0 then
		local line = if copNear then "GET AWAY FROM THE POLICE" else string.format("WANTED FOR %d:%02d", left // 60, left % 60)
		if chaseLabel:GetAttribute("Words") ~= line then
			chaseLabel:SetAttribute("Words", line)
			chaseLabel.Text = line
		end
	end
	if level > 0 and copNear then
		-- (under the flash limit of 3 a second)
		local phase = (os.clock() * 1.5) % 1 < 0.5
		glow.Color = if phase then Color3.fromRGB(255, 30, 40) else Color3.fromRGB(40, 90, 255)
		glow.Transparency = 0.6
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
		if level > old and level > 0 then
			local why = if info.reason == "camera" then "SPEED CAMERA"
				elseif info.reason == "bank" then "BANK ROBBERY"
				elseif info.reason == "atm" then "ATM BROKEN OPEN"
				elseif info.reason == "breakout" then "YOU BROKE OUT"
				elseif info.reason == "gems" then "GEM ROBBERY"
				elseif info.reason == "car theft" then "CAR STOLEN"
				else "YOU ARE WANTED"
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
		showBanner("ESCAPED", `Bounty +{formatCash(tonumber(info.reward) or 0)}`, Theme.Money, 4)
		Audio.cutUp(3, "ESCAPED")
	elseif info.kind == "norob" then
		UI.toast("Police can't rob: quit the job first", Theme.Warning)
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
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local event = remotes:WaitForChild("PoliceEvent") :: RemoteEvent
	buildHud()
	wanted = (player:GetAttribute("Wanted") :: number?) or 0
	event.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("Wanted"):Connect(function()
		wanted = (player:GetAttribute("Wanted") :: number?) or 0
	end)
	RunService.Heartbeat:Connect(update)
end

return Police
