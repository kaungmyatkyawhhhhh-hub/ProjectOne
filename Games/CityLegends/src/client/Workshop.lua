--[[
	Workshop (client): the car's upgrade screen, from the garage's UPGRADE, the menu and Optima Werkz.
	(owner, 24 Dec 2026: "This is super complicated and Shop and upgrades are like overlapping same systems too") One
	screen, one idea: pick a big tile, press one button.
	  * UPGRADE: the 7 groups (engine, turbo ... weight), each 3 stages; the panel shows what the next stage gives
	    and one button buys it (CarStats.stage, server CarLevels "stage")
	  * EXTRAS: what is a taste, not a step up: engine swaps, nitro, pops and flames, wings, drift kit, and the spare
	    parts (from the Night Market, or taken off a car)
	  * TUNE: the free sliders and the DYNO RUN
	  * PAINT: Optima Werkz's paint screen (CustomsClient) round the car in this room, for any car you own; opened from the
	    tuning bay it goes back to the one there
	There is no part shop and no list of slots any more (the server still takes "buy" for one part: EXTRAS uses it).
	The camera goes to the Optima Werkz workshop room, built on this screen only and high above the city: the real car on
	the floor, its wheels on the dyno's rollers, tool chests, a tyre rack, an engine on a stand.
	Every change is the server's (CarLevels): this screen asks and shows the answer.
	Drawn 390 high on a phone, 620 on a PC. Test hooks: see Workshop.init.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local PartData = require(Shared:WaitForChild("PartData"))
local Strings = require(Shared:WaitForChild("Strings"))

local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local ShortCash = require(script.Parent:WaitForChild("ShortCash")) :: any
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local CarFinish = require(script.Parent:WaitForChild("CarFinish")) :: any
local CustomsClient = require(script.Parent:WaitForChild("CustomsClient"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local PartArt = require(script.Parent:WaitForChild("PartArt"))
local CarUpgrades = require(script.Parent:WaitForChild("CarUpgrades"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))

local Workshop = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local new = Pack.new
local DF = Config.DrivingFeel

local STAGE = Vector3.new(0, 3400, 0) -- the room, high above the city (this screen only)
local FOV = 36
local PHONE = Pack.phone
local BASE = if PHONE then 390 else 620 -- the screen is drawn this high ...
local K = if PHONE then 2.5 else 3.3 -- ... with this outline
local EDGE = 14 -- the room round the screen's edge
local PANEL_H = 318

-- (the owner's look, 24 Dec: dark glass, white and grey; green = the one button to press and money, red = no)
local WHITE = Pack.WHITE
local GREY = Pack.ACCENTS.grey:Lerp(Pack.INK, 0.2) -- small words beside a value
local PALE = Color3.fromRGB(204, 210, 220) -- (words on a button that is off: grey on grey could not be read)
local NO = Pack.RED:Lerp(WHITE, 0.3) -- red words on dark glass
local BLACK = Color3.new(0, 0, 0)

-- the 7 tiles: short words that fit a small phone (photo: PartArt's, for the "to go" card)
local GROUPS = {
	{ key = "engine", name = "ENGINE", icon = "engine", photo = "block" },
	{ key = "boost", name = "TURBO", icon = "turbo", photo = "turbo" },
	{ key = "exhaust", name = "EXHAUST", icon = "exhaust", photo = "tips" },
	{ key = "drive", name = "GEARS", icon = "gearbox", photo = "gear" },
	{ key = "grip", name = "TYRES", icon = "tyre", photo = "tyre" },
	{ key = "chassis", name = "SPRINGS", icon = "coil", photo = "coils" },
	{ key = "body", name = "WEIGHT", icon = "feather", photo = "seat" },
}
local EXTRAS = {
	{ key = "swap", name = "SWAP", title = "ENGINE SWAP", icon = "swap", zoom = "engine" },
	{ key = "nitrous", name = "NITRO", icon = "bolt", zoom = "rear" },
	{ key = "ecumap", name = "FLAMES", icon = "flame", zoom = "rear" },
	{ key = "wing", name = "WING", icon = "wing", zoom = "rear" },
	{ key = "steering", name = "DRIFT", title = "DRIFT KIT", icon = "steer", zoom = "wheel" },
	{ key = "spares", name = "SPARES", title = "SPARE PARTS", icon = "gear", zoom = "home" },
}

local open = false
local closing = false
local gui: ScreenGui? = nil
local room: Folder? = nil
local grade: ColorCorrectionEffect? = nil
local conns: { RBXScriptConnection } = {}
local hiddenGuis: { [ScreenGui]: boolean } = {}
local savedHold: { boolean }? = nil
local savedWalk: { number }? = nil
local savedBlur: { [Instance]: boolean } = {}
local savedFov = 70
local savedCamType = Enum.CameraType.Custom
local letGo: Windows.LetGo? = nil

type St = {
	carId: string,
	spec: Cars.CarSpec,
	tab: string, -- UPGRADE, EXTRAS, TUNE
	group: string,
	extra: string,
	busy: boolean,
	dyno: boolean,
}
local st: St = nil :: any
local car: Model? = nil
local carL, carW, carH = 14, 6, 4
local rollers: { BasePart } = {}
local wheelMotors: { { motor: Motor6D, front: boolean } } = {}

-- the camera
local yaw, pitch, dist = 2.5, 0.2, 30
local wantYaw, wantPitch, wantDist = 2.5, 0.2, 30
local look = Vector3.zero
local wantLook = Vector3.zero
local posed = false -- a tile holds the shot (a drag lets go)
local idle = 0
-- where the free room between the panels is: its middle against the screen's, in half screens (left, up)
local shiftX, wantShift = 0, 0
local shiftY, wantShiftY = 0, 0

-- the screen's pieces, set by build
local ui: { [string]: any } = {}

---------------------------------------------------------------------
-- small things
---------------------------------------------------------------------
local money = UI.formatCash

local function short(n: number): string
	if n >= 1000000 then
		return string.format("$%gM", math.floor(n / 10000 + 0.5) / 100)
	elseif n >= 10000 then
		return string.format("$%gK", math.floor(n / 100 + 0.5) / 10)
	end
	return money(n)
end

local function parts(): CarStats.Parts
	return CarUpgrades.get(st.carId).parts
end

-- words on the screen: css px, bold, black outline
local function word(text: string, size: number, props: { [string]: any }, least: number?): any
	local t = Pack.text(text, size, math.max(2, size * 0.2), props)
	Pack.fitLine(t, function()
		return Pack.textSize(size)
	end, least or 8)
	return t
end
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function button(style: string, text: string, size: number, props: { [string]: any }, fn: () -> ()): (any, any)
	local b, w = Pack.button(style, text, size, props)
	Pack.paint(b, style, K)
	if style == "off" then
		w.TextColor3 = PALE
	end
	w.Size = UDim2.new(1, -12, 1, 0)
	w.Position = UDim2.fromOffset(6, 0)
	Pack.fitLine(w, function()
		return Pack.textSize(size)
	end, 8)
	b.Activated:Connect(function()
		Audio.click()
		fn()
	end)
	return b, w
end
-- a kit button changes its style ("go" = the main action, "dark" = off)
local function restyle(b: any, w: any, style: string, color: Color3?)
	Pack.paint(b, style, K, "blue")
	w.TextColor3 = color or WHITE
end

-- a panel of the kit: the dark body with a title bar over its whole width
local HEAD = 30
local function box(name: string, props: { [string]: any }): (any, any)
	local f = new("Frame", { Name = name, BackgroundTransparency = 1 })
	-- (Active: a press on the panel doesn't turn the car)
	Pack.piece("panel", K, { Name = "Body", Active = true, Position = UDim2.fromOffset(0, -8), Size = UDim2.new(1, 0, 1, 8), Parent = f })
	-- (the glass, the weave and the glowing line on the foot's edge, as in PackKit.window)
	local inside = { Position = UDim2.fromOffset(K, K - 8), Size = UDim2.new(1, -K * 2, 1, 8 - K * 2) }
	local clip = new("Frame", { Name = "GlassBox", BackgroundTransparency = 1, ClipsDescendants = true, Position = inside.Position, Size = inside.Size, Parent = f })
	new("ImageLabel", { Name = "Glass", BackgroundTransparency = 1, Image = Pack.IDS.glass, ImageTransparency = 0.12, Size = UDim2.fromScale(1, 1.1), Parent = clip })
	Pack.material(f, 0.78, nil, inside)
	Pack.piece("line", nil, { Name = "Foot", ImageColor3 = Color3.fromRGB(96, 226, 255), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -K * 0.5), Size = UDim2.new(0.86, 0, 0, K * 7), ZIndex = 5, Parent = f })
	local bar = Pack.piece("bar", K, { Name = "Bar", Position = UDim2.fromOffset(0, -8), Size = UDim2.new(1, 0, 0, HEAD), ZIndex = 2, Parent = f })
	Pack.paint(bar, "bar", K, "blue")
	local title = word("", 17, { Name = "Title", TextXAlignment = LEFT, Position = UDim2.fromOffset(13, -8), Size = UDim2.new(1, -26, 0, HEAD - 2), ZIndex = 3, Parent = f }, 9)
	for k, v in props do
		f[k] = v
	end
	return f, title
end

-- the picked tile, the part that is on the car: a light line and a soft glow, as in MY CARS
local function mark(parent: any, inset: number, props: { [string]: any }?): any
	local g = new("Frame", { Name = "Glow", BackgroundColor3 = Pack.PICKED, BackgroundTransparency = 0.76, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset) })
	new("UIStroke", { Color = Pack.PICKED, Thickness = K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter, Parent = g })
	for k, v in props or {} do
		g[k] = v
	end
	g.Parent = parent
	return g
end

-- the numbers the screen shows, for a set of parts
local function numbers(set: CarStats.Parts?): { [string]: any }
	local spec = CarStats.tunedSpec(st.carId, set)
	local hp = CarStats.powerOf(st.carId, set)
	local letter, color, pi = CarStats.classOf(st.carId, set)
	local kmh = Driving.units == "kmh"
	return {
		letter = letter,
		color = color,
		pi = pi,
		hp = math.floor(hp + 0.5),
		t100 = math.floor(spec.ZeroToSixty * (if kmh then 1.06 else 1) * 10 + 0.5) / 10,
		speed = math.floor(spec.TopSpeed * (if kmh then 1.609 else 1) + 0.5),
		grip = math.floor((DF.GripBase + DF.GripHandling * spec.Handling) * 100 + 0.5) / 100,
	}
end

local function showMsg(text: string, color: Color3?)
	local m = ui.msg
	if not m then
		return
	end
	ui.msgTurn = (ui.msgTurn or 0) + 1
	local turn = ui.msgTurn -- (not the words: LangUI turns them into Burmese)
	m.Text = text
	m.TextColor3 = color or WHITE
	local line = m.Parent -- (kept: the screen may be shut before the message goes)
	line.Visible = true
	ui.msgPlate()
	task.delay(2.5, function()
		if ui.msgTurn == turn then
			line.Visible = false
		end
	end)
end

-- the best spare of a part, and what it costs to fit on this car
local function spareOf(partId: string): (number?, number)
	local list = CarUpgrades.bag()[partId]
	if not list or #list == 0 then
		return nil, 0
	end
	local k = 0
	for _, v in list do
		k = math.max(k, v)
	end
	local def = PartData.Parts[partId]
	local swap = def.engine ~= nil
	local fee = math.max(0, Config.partCash(def.list, Config.partK(st.spec.Price), swap) - Config.partCash(def.list, k, swap))
	return k, fee
end

---------------------------------------------------------------------
-- the room
---------------------------------------------------------------------
local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if props then
		for k, v in props do
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function surfaceLight(p: BasePart, face: Enum.NormalId, color: Color3, brightness: number, range: number, angle: number)
	local l = Instance.new("SurfaceLight")
	l.Face = face
	l.Color = color
	l.Brightness = brightness
	l.Range = range
	l.Angle = angle
	l.Parent = p
	return l
end

-- (31 Dec, rival video 2) the garage wakes up: three rows of tubes, back to front, a big switch for each; and the paint mirrors them
-- (Roblox paint mirrors only the sky: tools/garage_sky.py is this room as a sky). Not on a weak phone: there the sky stays
local GARAGE_SKY = { Up = "rbxassetid://134255756113897", Dn = "rbxassetid://92089228974587", Ft = "rbxassetid://72142921560270", Bk = "rbxassetid://72142921560270", Lf = "rbxassetid://118545753893741", Rt = "rbxassetid://118545753893741" }
local tubes: { { any } } = {}
local townSky: Sky? = nil
local garageSky: Sky? = nil
local function skyBack()
	if garageSky then
		garageSky:Destroy()
		garageSky = nil
	end
	if townSky then
		townSky.Parent = Lighting
		townSky = nil
	end
end
local function skyIn()
	skyBack()
	local now = Lighting:FindFirstChildOfClass("Sky")
	if LowEnd.on or not now then
		return
	end
	townSky = now
	now.Parent = nil
	local s = Instance.new("Sky")
	s.Name = "GarageSky"
	for side, id in GARAGE_SKY do
		(s :: any)["Skybox" .. side] = id
	end
	s.CelestialBodiesShown = false
	s.StarCount = 0
	s.Parent = Lighting
	garageSky = s
end
-- the room's own light at every hour (31 Dec: the evening outside dyed it brown). The clock writes the town's light 4 times a second:
-- set again before every picture; when the garage shuts, the clock brings the town's back
local ROOM = {
	Ambient = Color3.fromRGB(78, 80, 86),
	OutdoorAmbient = Color3.fromRGB(78, 80, 86),
	ColorShift_Top = Color3.new(),
	ExposureCompensation = 0,
	EnvironmentDiffuseScale = 0.4,
}
local AIR = { Density = 0, Haze = 0, Glare = 0 }
local savedAir: { [string]: number } = {}
local savedSpec: number? = nil
local function roomLight()
	local world = Lighting :: any
	for key, value in ROOM do
		if world[key] ~= value then
			world[key] = value
		end
	end
	savedSpec = savedSpec or world.EnvironmentSpecularScale
	world.EnvironmentSpecularScale = if LowEnd.on then 0 else 1 -- (a weak phone keeps the town's sky: nothing may mirror it)
	local tint = Lighting:FindFirstChild("ColorCorrection") :: any
	if tint then
		tint.TintColor = Color3.new(1, 1, 1)
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere") :: any
	if air then
		for key, value in AIR do
			savedAir[key] = savedAir[key] or air[key]
			air[key] = value
		end
	end
end
local function townLight()
	if savedSpec then
		Lighting.EnvironmentSpecularScale = savedSpec
		savedSpec = nil
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere") :: any
	for key, value in savedAir do
		if air then
			air[key] = value
		end
	end
	table.clear(savedAir)
end
local function wake(mine: Instance)
	local dark = Color3.fromRGB(58, 58, 60)
	for _, row in tubes do
		for _, t in row do
			if t:IsA("Light") then
				t.Enabled = false
			else
				t:SetAttribute("Lit", t.Color)
				t.Material, t.Color = Enum.Material.SmoothPlastic, dark
			end
		end
	end
	local function set(row: { any }, on: boolean)
		for _, t in row do
			if t:IsA("Light") then
				t.Enabled = on
			else
				t.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
				t.Color = if on then t:GetAttribute("Lit") else dark
			end
		end
	end
	task.spawn(function()
		for i, row in tubes do
			task.wait(if i == 1 then 0.25 else 0.27)
			if not mine.Parent then
				return
			end
			Audio.play("GarageLamps", 0.5, 0.94 + i * 0.03)
			set(row, true) -- (a tube blinks once before it stays)
			task.wait(0.04)
			set(row, false)
			task.wait(0.05)
			set(row, true)
		end
	end)
end

local function sign(p: BasePart, text: string, sub: string)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Vector2.new(900, 180)
	g.LightInfluence = 0
	g.Parent = p
	Pack.text(text, 84, 0, { Position = UDim2.fromScale(0.03, 0.08), Size = UDim2.fromScale(0.94, 0.56), Parent = g })
	Pack.text(sub, 36, 0, { TextColor3 = Pack.RED, Position = UDim2.fromScale(0.03, 0.66), Size = UDim2.fromScale(0.94, 0.24), Parent = g })
end

local STEEL = { MaterialVariant = "YgnSteelPainted" } -- (31 Dec: plain metal in a grey room was a black block)
local function toolChest(f: Instance, c: CFrame, color: Color3)
	part(f, Vector3.new(7, 5.2, 3), c * CFrame.new(0, 3.1, 0), color, Enum.Material.Metal, STEEL)
	part(f, Vector3.new(7.3, 0.3, 3.3), c * CFrame.new(0, 5.85, 0), Color3.fromRGB(46, 47, 52), Enum.Material.Metal, STEEL)
	for k = 0, 4 do
		part(f, Vector3.new(6.5, 0.8, 0.12), c * CFrame.new(0, 1.2 + k * 0.98, 1.54), color:Lerp(Color3.fromRGB(70, 72, 80), 0.4), Enum.Material.Metal, STEEL)
		part(f, Vector3.new(4.6, 0.14, 0.2), c * CFrame.new(0, 1.42 + k * 0.98, 1.64), Color3.fromRGB(196, 198, 204), Enum.Material.Metal)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			part(f, Vector3.new(0.6, 0.5, 0.6), c * CFrame.new(sx * 3, 0.25, sz * 1.1), BLACK, Enum.Material.Rubber)
		end
	end
end

local function tyreRack(f: Instance, c: CFrame)
	for _, sx in { -7, 7 } do
		part(f, Vector3.new(0.5, 12, 0.5), c * CFrame.new(sx, 6, 0), Color3.fromRGB(190, 60, 44), Enum.Material.Metal)
	end
	for _, y in { 1.5, 5.3, 9.1 } do
		part(f, Vector3.new(14.6, 0.4, 2.8), c * CFrame.new(0, y, 0), Color3.fromRGB(64, 66, 74), Enum.Material.Metal)
		for k = 0, 5 do
			part(f, Vector3.new(1.3, 3, 3), c * CFrame.new(-6 + k * 2.4, y + 1.7, 0) * CFrame.Angles(0, math.rad(4 * ((k % 3) - 1)), 0), Color3.fromRGB(18, 18, 20), Enum.Material.Rubber, { Shape = Enum.PartType.Cylinder })
		end
	end
end

local function buildRoom(): Folder
	local f = Instance.new("Folder")
	f.Name = "WorkshopRoom"
	local c = CFrame.new(STAGE)
	local RW, RD, RH = 56, 46, 26
	local wall = Color3.fromRGB(128, 131, 138) -- (24 Dec: at 58 the room behind the car was a black hole on a PC)
	-- polished concrete (it mirrors the lights a little), joints across it
	part(f, Vector3.new(RW * 2, 1, RD * 2), c * CFrame.new(0, -0.5, 0), Color3.fromRGB(70, 72, 78), Enum.Material.Concrete, { MaterialVariant = "StudioConcrete" })
	for k = -2, 2 do
		part(f, Vector3.new(RW * 2, 0.02, 0.12), c * CFrame.new(0, 0.01, k * 18), Color3.fromRGB(70, 72, 78))
		part(f, Vector3.new(0.12, 0.02, RD * 2), c * CFrame.new(k * 22, 0.01, 0), Color3.fromRGB(70, 72, 78))
	end
	tubes = { {}, {}, {} }
	-- walls: concrete, a painted band low down and a red line, two roller doors, the ceiling
	for _, w in { { 0, -RD, 0 }, { 0, RD, math.pi }, { -RW, 0, math.pi / 2 }, { RW, 0, -math.pi / 2 } } do
		local wc = c * CFrame.new(w[1], 0, w[2]) * CFrame.Angles(0, w[3], 0)
		local len = if w[1] == 0 then RW * 2 else RD * 2
		part(f, Vector3.new(len, RH, 1), wc * CFrame.new(0, RH / 2, -0.5), wall, Enum.Material.Concrete) -- (31 Dec: it casts no shadow, or the paint would not see the garage's sky)
		part(f, Vector3.new(len, 6, 0.2), wc * CFrame.new(0, 3, 0.1), Color3.fromRGB(132, 137, 150), Enum.Material.SmoothPlastic)
		part(f, Vector3.new(len, 0.3, 0.24), wc * CFrame.new(0, 6.1, 0.12), Color3.fromRGB(196, 44, 48), Enum.Material.SmoothPlastic)
		for _, sx in { -22, 22 } do -- (two lamps wash each wall)
			local wash = Instance.new("PointLight")
			wash.Color = Color3.fromRGB(255, 246, 234)
			wash.Brightness = 1.7
			wash.Range = 30
			wash.Parent = part(f, Vector3.one, wc * CFrame.new(sx, 17, 9), BLACK, nil, { Transparency = 1 })
			table.insert(tubes[if w[2] < 0 then 1 elseif w[2] > 0 then 3 else 2], wash)
		end
	end
	part(f, Vector3.new(RW * 2, 1, RD * 2), c * CFrame.new(0, RH + 0.5, 0), Color3.fromRGB(34, 35, 40), Enum.Material.Concrete)
	for _, sx in { -1, 1 } do
		local d = c * CFrame.new(RW - 0.3, 0, sx * 20) * CFrame.Angles(0, -math.pi / 2, 0)
		part(f, Vector3.new(22, 16, 0.4), d * CFrame.new(0, 8, 0.2), Color3.fromRGB(96, 98, 104), Enum.Material.Metal)
		for k = 0, 7 do
			part(f, Vector3.new(22, 0.12, 0.1), d * CFrame.new(0, 1 + k * 2, 0.45), Color3.fromRGB(70, 72, 78), Enum.Material.Metal)
		end
	end
	-- the tubes (31 Dec: white; the warm ones made the whole room brown)
	for row, z in { -24, 0, 24 } do
		for _, x in { -30, 0, 30 } do
			local strip = part(f, Vector3.new(20, 0.3, 1.1), c * CFrame.new(x, RH - 0.2, z), Color3.fromRGB(255, 246, 234), Enum.Material.Neon)
			table.insert(tubes[row], strip)
			table.insert(tubes[row], surfaceLight(strip, Enum.NormalId.Bottom, Color3.fromRGB(255, 246, 234), 0.7, 48, 120))
		end
	end
	-- spots on the car
	for k = 0, 3 do
		local a = k * math.pi / 2 + math.pi / 4
		local p = (c * CFrame.new(math.cos(a) * 20, 21, math.sin(a) * 20)).Position
		local lamp = part(f, Vector3.new(1.2, 1.2, 2), CFrame.lookAt(p, STAGE + Vector3.new(0, 3, 0)), Color3.fromRGB(20, 20, 24), Enum.Material.Metal)
		local s = Instance.new("SpotLight")
		s.Face = Enum.NormalId.Front
		s.Color = Color3.fromRGB(255, 246, 234)
		s.Brightness = 0.75
		s.Range = 42
		s.Angle = 42
		s.Shadows = k < 2
		s.Parent = lamp
		table.insert(tubes[2], s)
	end
	local key = part(f, Vector3.one, c * CFrame.new(0, 14, 0), BLACK, nil, { Transparency = 1 })
	local pl = Instance.new("PointLight")
	pl.Color = Color3.fromRGB(255, 244, 232)
	pl.Brightness = 0.25
	pl.Range = 26
	pl.Parent = key
	-- the red ring and the floor light under the car
	local R, N = 15, 56
	for k = 0, N - 1 do
		local a = k / N * math.pi * 2
		part(f, Vector3.new(2 * math.pi * R / N + 0.05, 0.05, 0.34), c * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.04, R), Color3.fromRGB(230, 40, 48), Enum.Material.Neon)
	end
	part(f, Vector3.new(0.06, R * 2 - 1, R * 2 - 1), c * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(62, 63, 68), Enum.Material.Concrete, { MaterialVariant = "StudioConcrete", Shape = Enum.PartType.Cylinder, Reflectance = 0.05 })
	local glow = part(f, Vector3.new(14, 0.05, 22), c * CFrame.new(0, 0.05, 0), Color3.fromRGB(255, 226, 190), nil, { Transparency = 1 })
	surfaceLight(glow, Enum.NormalId.Top, Color3.fromRGB(255, 224, 186), 0.2, 12, 150)
	-- the props, against the walls
	sign(part(f, Vector3.new(34, 6.8, 0.4), CFrame.lookAt((c * CFrame.new(0, 15, -RD + 0.3)).Position, (c * CFrame.new(0, 15, 0)).Position), Color3.fromRGB(22, 23, 27)), "OPTIMA WERKZ", "WORKSHOP")
	for k = -2, 2 do
		toolChest(f, c * CFrame.new(k * 8.2, 0, -RD + 2), if k % 2 == 0 then Color3.fromRGB(176, 40, 44) else Color3.fromRGB(74, 78, 88))
	end
	part(f, Vector3.new(44, 7, 0.2), c * CFrame.new(0, 9.6, -RD + 0.15), Color3.fromRGB(44, 46, 52), Enum.Material.Metal) -- the tool wall
	for k = -9, 9 do
		part(f, Vector3.new(0.3, 2.2 + (k % 3) * 0.7, 0.14), c * CFrame.new(k * 2.2, 10 - (k % 3) * 0.3, -RD + 0.32), Color3.fromRGB(176, 178, 186), Enum.Material.Metal)
	end
	tyreRack(f, c * CFrame.new(-RW + 2, 0, -18) * CFrame.Angles(0, math.pi / 2, 0))
	tyreRack(f, c * CFrame.new(-RW + 2, 0, 18) * CFrame.Angles(0, math.pi / 2, 0))
	-- (25 Dec: the block engines on stands and the plank bench are gone: seen close behind the car they looked unfinished)
	tyreRack(f, c * CFrame.new(RW - 2, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0))
	for k = -2, 2 do
		toolChest(f, c * CFrame.new(k * 8.2, 0, RD - 2) * CFrame.Angles(0, math.pi, 0), if k % 2 == 0 then Color3.fromRGB(74, 78, 88) else Color3.fromRGB(176, 40, 44))
	end
	f.Parent = workspace
	return f
end

-- the car on the floor: each axle on a flat steel bed with two rollers, the tyres resting between them
-- (owner, 24 Dec: "Car floating and also there is overlapping/flickering parts on the thing below roller": the lift is
-- gone; the bed's top lay in the plane of the floor's round plate)
local BED = 0.14 -- the bed's top over the room's floor (the round plate's top is at 0.06)
local ROLLER = 0.5
local function lowest(m: Model): number
	local y = math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local r, u, l = p.CFrame.RightVector.Y, p.CFrame.UpVector.Y, p.CFrame.LookVector.Y
			y = math.min(y, p.Position.Y - (math.abs(r) * p.Size.X + math.abs(u) * p.Size.Y + math.abs(l) * p.Size.Z) / 2)
		end
	end
	return y
end

local function buildRollers(f: Instance)
	local c = CFrame.new(STAGE)
	table.clear(rollers)
	for _, w in wheelMotors do
		if w.motor.C0.Position.X > 0 then
			local hub = (w.motor.Part0 :: BasePart).CFrame * w.motor.C0
			local z = hub.Position.Z - STAGE.Z
			local r = hub.Position.Y - STAGE.Y - BED -- the tyre's radius
			local dz = 0.62
			local y = BED + r - math.sqrt((r + ROLLER) ^ 2 - dz ^ 2)
			part(f, Vector3.new(carW + 1.6, BED - 0.01, 3), c * CFrame.new(0, (BED - 0.01) / 2 + 0.005, z), Color3.fromRGB(30, 31, 36), Enum.Material.Metal)
			for _, side in { -1, 1 } do
				local roller = part(f, Vector3.new(carW + 0.7, ROLLER * 2, ROLLER * 2), c * CFrame.new(0, y, z + side * dz), Color3.fromRGB(150, 152, 158), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
				table.insert(rollers, roller)
			end
		end
	end
end

local function showCar(id: string)
	local spec = Cars.get(id)
	local ok, m = pcall(CarBuilder.build, spec, { anchored = true, interior = false })
	if not ok or not m then
		return
	end
	-- (its own number plate, when it is the car you came in)
	local all = workspace:FindFirstChild("PlayerCars")
	local mine = all and all:FindFirstChild(player.Name)
	if mine and mine:GetAttribute("CarId") == id then
		m:SetAttribute("Plate", mine:GetAttribute("Plate"))
		m:SetAttribute("PlateKind", mine:GetAttribute("PlateKind"))
	end
	pcall(CarSkin.apply, m, true)
	carH = (m:GetAttribute("Height") :: number?) or 4
	carL = (m:GetAttribute("Length") :: number?) or 14
	carW = (m:GetAttribute("Width") :: number?) or 6
	m.Parent = room
	local info = CarUpgrades.get(id)
	if type(info.look) == "table" then
		pcall(CustomsClient.paintCar, m, info.look)
	end
	car = m
	table.clear(wheelMotors)
	local root = m.PrimaryPart
	if root then
		for _, j in root:GetChildren() do
			if j:IsA("Motor6D") and j.Name:sub(1, 6) == "Wheel_" then
				table.insert(wheelMotors, { motor = j, front = j.C0.Position.Z < 0 })
			end
		end
	end
	m:PivotTo(CFrame.new(STAGE + Vector3.new(0, carH / 2 + 0.3, 0)))
	-- (its lowest point is a tyre: that stands on the bed)
	local low = lowest(m)
	if low < math.huge then
		m:PivotTo(m:GetPivot() + Vector3.new(0, STAGE.Y + BED - low, 0))
	end
	buildRollers(room :: Folder)
	-- (31 Dec) the car stands on its rollers, so its own soft shadow ends up there: a second one lies on the floor
	local foot = part(room :: Folder, Vector3.new(1, 0.02, 1), CFrame.new(STAGE), BLACK, Enum.Material.Concrete, { Transparency = 1 })
	CarFinish.footShadow(foot, Vector3.new(0, 0.04, 0), Vector3.new(carW * 1.35, 0, carL * 1.12))
end

---------------------------------------------------------------------
-- camera poses
---------------------------------------------------------------------
local function midEngine(): boolean
	return st.spec.Class == "Supercar" or st.spec.Class == "Hypercar"
end

-- how far away the whole car fits the free room beside the panel
local function homeDist(): number
	local v = camera.ViewportSize
	local half = math.tan(math.rad(FOV / 2)) * v.X / math.max(v.Y, 1) * (1 - (ui.side or 0))
	return math.max(carL * 1.05 + 5, (carL * 0.5 + 1.2) / math.max(half, 0.15))
end

local function pose(name: string)
	posed = true
	idle = 0
	local base = STAGE + Vector3.new(0, carH / 2 + BED, 0)
	local near = carL * 0.95 + 4
	if name == "engine" then
		-- the bonnet, or behind the seats on a mid-engined car
		local z = if midEngine() then carL * 0.22 else -carL * 0.3
		wantYaw, wantPitch, wantDist = if midEngine() then 0.5 else math.pi - 0.55, 0.48, near
		wantLook = base + Vector3.new(0, carH * 0.2, z)
	elseif name == "rear" then
		wantYaw, wantPitch, wantDist = 0.42, 0.16, near
		wantLook = base + Vector3.new(0, 0, carL * 0.36)
	elseif name == "wheel" then
		wantYaw, wantPitch, wantDist = math.pi * 0.66, 0.12, near * 0.85
		wantLook = base + Vector3.new(-carW * 0.3, -carH * 0.1, -carL * 0.24)
	elseif name == "side" then
		wantYaw, wantPitch, wantDist = -math.pi * 0.72, 0.14, homeDist()
		wantLook = base
	elseif name == "dyno" then
		wantYaw, wantPitch, wantDist = 0.72, 0.16, carL * 1.5 + 8 -- (between the top bar and the chart)
		wantLook = base
	else
		wantPitch, wantDist = 0.2, homeDist()
		wantLook = base
		posed = false
	end
	-- turn the short way round
	local d = (wantYaw - yaw + math.pi) % (2 * math.pi) - math.pi
	wantYaw = yaw + d
end

---------------------------------------------------------------------
-- doing things
---------------------------------------------------------------------
local refreshAll: () -> ()

-- after: the car's parts when it goes through. They show at once, with the sound; the server's no takes them back
local function act(what: string, arg: { [string]: any }, okText: string?, after: CarStats.Parts?): boolean
	if st.busy then
		return false
	end
	st.busy = true
	arg.car = arg.car or st.carId
	local mine = st
	local undo = if after then CarUpgrades.guess(arg.car, after) else nil
	local function done()
		if okText then
			showMsg(okText)
		end
		Audio.ui("Confirm") -- (26 Nov: the UI family's confirm; was the cut-up chime)
		if okText == "Upgrade fitted" then
			RewardFx.upgrade(car)
		end
	end
	if undo then
		done()
		refreshAll()
	end
	local res = CarUpgrades.ask(what, arg)
	if undo and not res.ok then
		undo()
	end
	mine.busy = false
	if st ~= mine or not open then
		return res.ok == true
	end
	if res.ok then
		if not undo then
			done()
		end
	else
		Audio.ui("Error")
		showMsg(res.message or "Couldn't do that", NO)
	end
	refreshAll()
	return res.ok == true
end

local function clear(f: Instance)
	for _, c in f:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

---------------------------------------------------------------------
-- the tiles along the bottom (UPGRADE: the groups, EXTRAS: the kinds). Picked = a light line, a soft glow and a step up
---------------------------------------------------------------------
type Tile = { button: any, pick: (boolean) -> (), stage: (number, number) -> () }
local function makeTile(strip: any, order: number, def: any, w: number, steps: boolean, onPick: () -> ()): Tile
	local slot = new("Frame", { Name = def.key, BackgroundTransparency = 1, LayoutOrder = order, Size = UDim2.new(0, w, 1, 0), Parent = strip })
	local b = Pack.piece("tile", K, { Name = "Tile", Size = UDim2.fromScale(1, 1), Parent = slot }, "ImageButton")
	local glow = mark(b, 2, { Visible = false })
	local pic = Pack.icon(def.icon, math.min(42, w * 0.66), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, if steps then 27 else 32), ZIndex = 2, Parent = b })
	local pips: { any } = {}
	local row = new("Frame", { Name = "Pips", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 51), Size = UDim2.new(1, -12, 0, 5), ZIndex = 2, Parent = b })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4), Parent = row })
	word(def.name, 11, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -4, 0, 18), ZIndex = 3, Parent = b }, 7)
	b.Activated:Connect(function()
		Audio.click()
		onPick()
	end)
	return {
		button = b,
		pick = function(on: boolean)
			glow.Visible = on
			if on and not glow:GetAttribute("On") then
				Pack.hop(pic)
			end
			glow:SetAttribute("On", on)
			TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, if on then -6 else 0) }):Play()
		end,
		stage = function(at: number, max: number)
			for n = #pips + 1, max do
				local pip, fill = Pack.bar({ Size = UDim2.fromOffset(math.min(14, (w - 22) / max), 5), Parent = row })
				pips[n] = { pip, fill }
			end
			for n, p in pips do
				p[1].Visible = n <= max
				p[2].Size = UDim2.fromScale(if n <= at then 1 else 0, 1)
			end
		end,
	}
end

local function makeStrip(name: string, defs: { any }, onPick: (string) -> ()): { [string]: Tile }
	local old = ui.strips[name]
	if old then
		old.frame:Destroy()
	end
	local n = #defs
	local free = ui.wide - ui.sideW - EDGE * 3
	local w = math.clamp(math.floor((free - (n - 1) * 6) / math.max(n, 1)), 46, 76)
	local strip = new("Frame", { Name = "Tiles_" .. name, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -(ui.sideW + EDGE) / 2, 1, -EDGE), Size = UDim2.fromOffset(n * w + (n - 1) * 6, 80), Visible = st.tab == name and not st.dyno, Parent = ui.root })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = strip })
	local tiles: { [string]: Tile } = {}
	for k, def in defs do
		tiles[def.key] = makeTile(strip, k, def, w, name == "UPGRADE", function()
			onPick(def.key)
		end)
	end
	ui.strips[name] = { frame = strip, tiles = tiles }
	return tiles
end

---------------------------------------------------------------------
-- UPGRADE: the picked group's next stage, one button
---------------------------------------------------------------------
local function groupOf(key: string): any
	for _, g in GROUPS do
		if g.key == key then
			return g
		end
	end
	return GROUPS[1]
end

local function stageOf(key: string): CarStats.Stage
	return CarStats.stage(st.carId, key, parts(), CarUpgrades.bag())
end

local STATS = {
	{ key = "hp", name = "POWER", fmt = "%d hp", k = function(v) return v / 1200 end },
	{ key = "t100", name = "0-60", fmt = "%.1f s", k = function(v) return UI.sprintShare(if Driving.units == "kmh" then v / 1.06 else v) end },
	{ key = "speed", name = "TOP SPEED", fmt = "%d MPH", k = function(v) return UI.speedShare(if Driving.units == "kmh" then v / 1.609 else v) end },
	{ key = "grip", name = "GRIP", fmt = "%.2f g", k = function(v) return (v - 0.8) / 0.45 end },
}

local function buildUpgrade()
	local f, title = box("Upgrade", { AnchorPoint = ui.sideAnchor, Position = ui.sidePos, Size = UDim2.fromOffset(ui.sideW, PANEL_H), Parent = ui.root })
	ui.upgrade, ui.upTitle = f, title
	local W = ui.sideW
	ui.priceText = word("", 14, { TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Pack.MONEY, Position = UDim2.fromOffset(16, 29), Size = UDim2.fromOffset(W - 32, 20), ZIndex = 2, Parent = f })
	ui.stageText = word("", 14, { TextXAlignment = LEFT, Position = UDim2.fromOffset(16, 29), Size = UDim2.fromOffset(W - 32, 20), ZIndex = 2, Parent = f })
	local a, setA = Pack.classBadge(26, { Position = UDim2.fromOffset(16, 55), ZIndex = 2, Parent = f })
	local arrow = Pack.icon("right", 18, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(102, 68), ZIndex = 2, Parent = f })
	local b, setB = Pack.classBadge(26, { Position = UDim2.fromOffset(117, 55), ZIndex = 2, Parent = f })
	local _ = a
	ui.setA, ui.setB, ui.classB, ui.classArrow = setA, setB, b, arrow
	ui.stat = {}
	STATS[2].name = UI.sprintName()
	STATS[3].fmt = if Driving.units == "kmh" then "%d KM/H" else "%d MPH"
	for n, s in STATS do
		local y = 90 + (n - 1) * 31
		word(s.name, 11, { TextColor3 = GREY, TextXAlignment = LEFT, Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(86, 16), ZIndex = 2, Parent = f })
		local value = word("", 13, { RichText = true, TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W - 16, y - 1), Size = UDim2.fromOffset(W - 118, 17), ZIndex = 2, Parent = f })
		value:SetAttribute("NoLang", true)
		local bar, fill = Pack.bar({ Position = UDim2.fromOffset(16, y + 18), Size = UDim2.fromOffset(W - 32, 7), ZIndex = 2, Parent = f })
		-- (what the next stage adds: fainter, behind what the car has)
		local more = new("Frame", { Name = "More", BackgroundTransparency = 0.5, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = bar })
		fill.ZIndex = 2
		ui.stat[s.key] = { value = value, fill = fill, more = more }
	end
	ui.buy, ui.buyWord = button("go", "", 18, { Name = "Buy", Position = UDim2.fromOffset(14, 215), Size = UDim2.fromOffset(W - 28, 48), ZIndex = 2, Parent = f }, function()
		local s = stageOf(st.group)
		if not s.parts then
			return
		end
		if UI.getCash() < s.cash then
			local g = groupOf(st.group)
			if not ShortCash.ask({ kind = "Part", item = st.group, name = g.name, price = s.cash, icon = g.photo, leave = Workshop.close }) then
				Audio.ui("Error")
				showMsg("Not enough cash", NO)
			end
			return
		end
		act("stage", { group = st.group, stage = s.stage + 1, pay = "cash" }, "Upgrade fitted", s.parts)
	end)
	-- (29 Dec) the way back: all parts of this group off, free, and on again
	ui.revert, ui.revertWord = button("dark", "", 12, { Name = "Revert", Position = UDim2.fromOffset(14, 267), Size = UDim2.fromOffset(W - 28, 43), ZIndex = 2, Visible = false, Parent = f }, function()
		local off, back = CarStats.revert(st.carId, st.group, parts(), CarUpgrades.bag())
		local after = table.clone(parts())
		for _, slot in off do
			after[slot] = nil
		end
		for slot, id in if #off == 0 then back else {} do
			after[slot] = id
		end
		act("revert", { group = st.group, back = #off == 0 }, if #off > 0 then "Back to stock" else "Upgrade fitted", after)
	end)
	ui.buyCp, ui.buyCpWord = button("dark", "", 12, { Name = "BuyCP", Position = UDim2.fromOffset(14, 267), Size = UDim2.fromOffset(W - 28, 43), ZIndex = 2, Parent = f }, function()
		local s = stageOf(st.group)
		if s.parts and s.cp then
			act("stage", { group = st.group, stage = s.stage + 1, pay = "cp" }, "Upgrade fitted", s.parts)
		end
	end)
end

local function refreshUpgrade()
	local shown: { any } = {}
	local seen = ""
	for _, g in GROUPS do
		if stageOf(g.key).max > 0 then
			table.insert(shown, g)
			seen ..= g.key
		end
	end
	local pickOk = false
	for _, g in shown do
		pickOk = pickOk or g.key == st.group
	end
	if not pickOk and shown[1] then
		st.group = shown[1].key
	end
	if ui.shownGroups ~= seen then
		ui.shownGroups = seen
		makeStrip("UPGRADE", shown, function(key)
			st.group = key
			refreshAll()
			for _, c in PartData.Cats do
				if c.key == key then
					pose(c.zoom)
				end
			end
		end)
	end
	for key, t in ui.strips.UPGRADE.tiles do
		local s = stageOf(key)
		t.stage(s.stage, s.max)
		t.pick(key == st.group)
	end

	local s = stageOf(st.group)
	local now = numbers(parts())
	local after = if s.parts then numbers(s.parts) else now
	ui.upTitle.Text = groupOf(st.group).name
	ui.stageText.Text = if s.parts then string.format("STAGE %d OF %d", s.stage + 1, s.max) else string.format("STAGE %d OF %d", s.max, s.max)
	ui.setA(now.letter, now.pi, now.color)
	ui.setB(after.letter, after.pi, after.color)
	ui.classB.Visible = s.parts ~= nil
	ui.classArrow.Visible = s.parts ~= nil
	for _, d in STATS do
		local u = ui.stat[d.key]
		local a, b = now[d.key], after[d.key]
		local gain = b - a
		local txt = string.format(d.fmt, a)
		if math.abs(gain) > 0.001 then
			local better = (gain > 0) == (d.key ~= "t100")
			local num = string.format(string.match(d.fmt, "%%[%d%.]*%a") :: string, math.abs(gain))
			txt ..= string.format('  <font color="#%s">%s%s</font>', (if better then WHITE else NO):ToHex(), if gain > 0 then "+" else "-", num)
		end
		u.value.Text = txt
		local ka, kb = math.clamp(d.k(a), 0.02, 1), math.clamp(d.k(b), 0.02, 1)
		Pack.fill(u.fill, math.min(ka, kb))
		Pack.fill(u.more, math.max(ka, kb))
		u.more.BackgroundColor3 = if kb >= ka then WHITE else NO
	end
	local cash = UI.getCash()
	local cp = CarUpgrades.get(st.carId).cp
	ui.priceText.Text = if s.parts and cash < s.cash then money(s.cash) else "" -- (the button only says how much is missing)
	if not s.parts then
		restyle(ui.buy, ui.buyWord, "off", PALE)
		ui.buyWord.Text = "TOP STAGE"
	elseif cash >= s.cash then
		restyle(ui.buy, ui.buyWord, "go")
		ui.buyWord.Text = if s.cash > 0 then "UPGRADE  " .. money(s.cash) else "UPGRADE  FREE"
	else
		restyle(ui.buy, ui.buyWord, "off", PALE)
		ui.buyWord.Text = string.format("NEED %s MORE", money(s.cash - cash))
	end
	-- (Car Points come from driving this car: only shown when they can pay)
	ui.buyCp.Visible = s.cp ~= nil and cp >= (s.cp or 0)
	ui.buyCpWord.Text = string.format("OR USE %d OF %d CP", s.cp or 0, cp)
	local off, back = CarStats.revert(st.carId, st.group, parts(), CarUpgrades.bag())
	ui.revert.Visible = #off > 0 or next(back) ~= nil
	ui.revertWord.Text = if #off > 0 then "BACK TO STOCK" else "PUT PARTS BACK"
	-- (both: side by side)
	local both = ui.revert.Visible and ui.buyCp.Visible
	local w = if both then (ui.sideW - 34) / 2 else ui.sideW - 28
	ui.buyCp.Size, ui.revert.Size = UDim2.fromOffset(w, 43), UDim2.fromOffset(w, 43)
	ui.revert.Position = UDim2.fromOffset(if both then 20 + w else 14, 267)
end

---------------------------------------------------------------------
-- EXTRAS: a list, each line one button
---------------------------------------------------------------------
local function buildExtras()
	local f, title = box("Extras", { AnchorPoint = ui.sideAnchor, Position = ui.sidePos, Size = UDim2.fromOffset(ui.sideW, PANEL_H), Visible = false, Parent = ui.root })
	ui.extras, ui.exTitle = f, title
	ui.list = new("ScrollingFrame", {
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 30),
		Size = UDim2.new(1, -20, 1, -42),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Pack.SCROLL,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 2,
		Parent = f,
	})
	new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ui.list })
	new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 9), PaddingBottom = UDim.new(0, 6), Parent = ui.list })
	ui.sellAll, ui.sellAllWord = button("dark", "", 12, { Name = "SellAll", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -11), Size = UDim2.new(1, -28, 0, 46), ZIndex = 2, Visible = false, Parent = f }, function()
		-- (two presses: it sells every spare part)
		if ui.sure and os.clock() - ui.sure < 4 then
			ui.sure = nil
			act("sellAll", {}, "Sold")
		else
			ui.sure = os.clock()
			restyle(ui.sellAll, ui.sellAllWord, "red")
			ui.sellAllWord.Text = "PRESS AGAIN TO SELL ALL"
			task.delay(4, function()
				if open and ui.sure and os.clock() - ui.sure >= 4 then
					ui.sure = nil
					refreshAll()
				end
			end)
		end
	end)
end

-- one part: its picture, the name, what it does, one or two buttons; its rarity is the light at the card's foot
local function row(order: number, def: any, about: string, on: boolean, acts: { { any } })
	local r = Pack.card(Pack.look(PartData.Rarity[def.rarity].color), { Name = "Row", LayoutOrder = order, Size = UDim2.new(1, 0, 0, 106), Parent = ui.list })
	if on then
		mark(r, 1, { BackgroundTransparency = 0.9, ZIndex = 2 })
	end
	-- (the studio photo, or the white icon while a part has none)
	new("ImageLabel", { Name = "Pic", BackgroundTransparency = 1, Image = PartArt.Engine[def.id] or PartArt.Photo[def.icon] or PartArt[def.icon] or PartArt.block, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(44, 44), ZIndex = 3, Parent = r })
	word(def.name, 12, { TextXAlignment = LEFT, Position = UDim2.fromOffset(56, 5), Size = UDim2.new(1, -62, 0, 16), ZIndex = 3, Parent = r })
	local what = Pack.text(about, 10, 0, { TextColor3 = if on then WHITE else GREY, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(56, 21), Size = UDim2.new(1, -62, 0, 29), ZIndex = 3, Parent = r })
	Pack.fit(what, Pack.textSize(10), 9)
	local n = #acts
	for k, a in acts do
		local gap = 6
		button(a[2], a[1], 13, {
			Name = a[4] or "Act",
			Position = UDim2.new((k - 1) / n, if k == 1 then 6 else gap / 2, 0, 52),
			Size = UDim2.new(1 / n, if n == 1 then -12 else -6 - gap / 2, 0, 46),
			ZIndex = 3,
			Parent = r,
		}, a[3])
	end
end

local function extraParts(slot: string): { any }
	local out = {}
	for _, def in PartData.BySlot[slot] or {} do
		if CarStats.fits(st.carId, def.id, parts()) then
			local cash, cp = CarStats.partPrice(st.carId, def.id)
			table.insert(out, { def = def, cash = cash, cp = cp })
		end
	end
	table.sort(out, function(a, b)
		if a.cash ~= b.cash then
			return a.cash < b.cash
		end
		return a.def.id < b.def.id
	end)
	return out
end

local function aboutPart(def: any): string
	-- (25 Dec: it said only what the engine reaches with every upgrade, "450 hp" for one that comes with 180)
	if def.engine then
		local set = table.clone(parts())
		local words = string.format("%d hp. Fully upgraded: %d hp", def.engine.hp, def.engine.tuned)
		if set.swap ~= def.id then
			local now = numbers(set).pi
			set.swap = def.id
			if numbers(set).pi < now then
				words ..= "\nSlower than your engine now"
			end
		end
		return words
	end
	return def.perk or def.desc or PartData.Slots[def.slot].name
end

local function sellPrice(def: any, k: number): number
	return math.floor(Config.partCash(def.list, k, def.engine ~= nil) * Config.CarParts.SellShare / 100 + 0.5) * 100
end

local function refreshExtras()
	local shown: { any } = {}
	local seen = ""
	for _, e in EXTRAS do
		local has = if e.key == "spares" then next(CarUpgrades.bag()) ~= nil else #extraParts(e.key) > 0
		if has then
			table.insert(shown, e)
			seen ..= e.key
		end
	end
	local pick = shown[1]
	for _, e in shown do
		if e.key == st.extra then
			pick = e
		end
	end
	if ui.shownExtras ~= seen then
		ui.shownExtras = seen
		makeStrip("EXTRAS", shown, function(key)
			st.extra = key
			ui.list.CanvasPosition = Vector2.zero
			refreshAll()
			for _, e in EXTRAS do
				if e.key == key then
					pose(e.zoom)
				end
			end
		end)
	end
	clear(ui.list)
	ui.sellAll.Visible = false
	if not pick then
		ui.exTitle.Text = "EXTRAS"
		return
	end
	st.extra = pick.key
	for key, t in ui.strips.EXTRAS.tiles do
		t.pick(key == st.extra)
	end
	ui.exTitle.Text = pick.title or pick.name
	local cash = UI.getCash()
	local now = parts()
	ui.list.Size = UDim2.new(1, -20, 1, -42)
	if pick.key == "spares" then
		local ids = {}
		for id in CarUpgrades.bag() do
			if PartData.Parts[id] then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for n, id in ids do
			local def = PartData.Parts[id]
			local k, fee = spareOf(id)
			local count = #CarUpgrades.bag()[id]
			local acts = {}
			if now[def.slot] ~= id and CarStats.fits(st.carId, id, now) then
				table.insert(acts, { if fee > 0 then "FIT  " .. short(fee) else "FIT", if cash >= fee then "go" else "off", function()
					act("install", { part = id }, "Upgrade fitted")
				end, "Fit" })
			end
			table.insert(acts, { "SELL " .. short(sellPrice(def, k or 1)), "dark", function()
				act("sell", { part = id }, "Sold")
			end, "Sell" })
			row(n, def, if count > 1 then "x" .. count else aboutPart(def), false, acts)
		end
		local worth = CarStats.bagWorth(CarUpgrades.bag())
		ui.sellAll.Visible = #ids > 1
		if #ids > 1 then
			ui.list.Size = UDim2.new(1, -20, 1, -94)
		end
		if not ui.sure then
			restyle(ui.sellAll, ui.sellAllWord, "dark")
			ui.sellAllWord.Text = string.format("SELL ALL  %s", money(worth))
		end
		return
	end
	-- what is on the car first, then by price
	local fitted = now[pick.key]
	for n, p in extraParts(pick.key) do
		local def = p.def
		local on = def.id == fitted
		local spare, fee = spareOf(def.id)
		local cost = if spare then fee else p.cash
		local function with(id: string?): CarStats.Parts
			local after = table.clone(parts())
			after[pick.key] = id :: any
			return after
		end
		local acts
		if on then
			acts = { { "TAKE OFF", "dark", function()
				act("uninstall", { slot = pick.key }, "Taken off", with(nil))
			end, "Off" } }
		else
			acts = { { if spare then (if fee > 0 then "FIT  " .. short(fee) else "FIT") else money(cost), if cash >= cost then "go" else "off", function()
				if UI.getCash() < cost then
					if not ShortCash.ask({ kind = "Part", item = def.id, name = def.name, price = cost, icon = if def.engine then def.id else def.icon, leave = Workshop.close }) then
						Audio.ui("Error")
						showMsg("Not enough cash", NO)
					end
				elseif spare then
					act("install", { part = def.id }, "Upgrade fitted", with(def.id))
				else
					act("buy", { part = def.id, pay = "cash", install = true }, "Upgrade fitted", with(def.id))
				end
			end, "Buy" } }
			local have = CarUpgrades.get(st.carId).cp
			if not spare and p.cp and have >= p.cp then
				table.insert(acts, { p.cp .. " CP", "dark", function()
					act("buy", { part = def.id, pay = "cp", install = true }, "Upgrade fitted", with(def.id))
				end, "BuyCP" })
			end
		end
		row(if on then 0 else n, def, aboutPart(def), on, acts)
	end
end

---------------------------------------------------------------------
-- TUNE: the free sliders
---------------------------------------------------------------------
local function tuneValueText(def: any, v: number): string
	if def.rpm then
		return string.format("%d rpm", math.floor(v * CarStats.redlineOf(st.carId, parts()) * 10 + 0.5) * 100)
	end
	local p = math.floor((v - def.def) * 100 + 0.5)
	if p == 0 then
		return Strings.tr("NORMAL")
	end
	return Strings.tr(string.upper(if p > 0 then def.high else def.low)) .. "  " .. math.abs(p)
end

local function sendSetup(values: { [string]: number })
	task.spawn(function()
		CarUpgrades.ask("setup", { car = st.carId, values = values })
	end)
end

local dynoRun: () -> ()
local function buildTune()
	local f, title = box("Tune", { AnchorPoint = ui.sideAnchor, Position = ui.sidePos, Size = UDim2.fromOffset(ui.sideW, PANEL_H), Visible = false, Parent = ui.root })
	title.Text = "TUNE"
	ui.tune = f
	ui.tuneRows = new("Frame", { Name = "Rows", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 30), Size = UDim2.new(1, -32, 0, 222), ZIndex = 2, Parent = f })
	button("dark", "RESET", 13, { Name = "Reset", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -11), Size = UDim2.new(0.36, -14, 0, 46), ZIndex = 2, Parent = f }, function()
		task.spawn(function()
			CarUpgrades.ask("setup", { car = st.carId, values = {} })
			if open then
				showMsg("Back to normal")
				refreshAll()
			end
		end)
	end)
	button("go", "DYNO RUN", 15, { Name = "Dyno", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -11), Size = UDim2.new(0.64, -22, 0, 46), ZIndex = 2, Parent = f }, function()
		dynoRun()
	end)
end

local tuneConns: { RBXScriptConnection } = {}
local function refreshTune()
	for _, c in tuneConns do
		c:Disconnect()
	end
	table.clear(tuneConns)
	clear(ui.tuneRows)
	local values: { [string]: number } = table.clone(CarUpgrades.get(st.carId).setup)
	local n = 0
	for _, def in PartData.Tune do
		if def.wing and not parts().wing then
			continue
		end
		n += 1
		local f = new("Frame", { Name = def.key, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, (n - 1) * 37), Size = UDim2.new(1, 0, 0, 37), Parent = ui.tuneRows })
		word(string.upper(def.name), 11, { TextColor3 = GREY, TextXAlignment = LEFT, Size = UDim2.new(0.56, 0, 0, 15), Parent = f })
		local valueText = word("", 11, { TextXAlignment = RIGHT, Position = UDim2.fromScale(0.56, 0), Size = UDim2.new(0.44, 0, 0, 15), Parent = f })
		valueText:SetAttribute("NoLang", true)
		-- (the line is thin; its whole row takes the finger)
		local track = new("TextButton", { Name = "Track", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = f })
		local bar, fill = Pack.bar({ Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, 0, 0, 8), Parent = track })
		local knob = Pack.piece("pick", K * 0.7, { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 21), ZIndex = 3, Parent = bar })
		local function show(v: number)
			local k = (v - def.min) / (def.max - def.min)
			local zero = if def.rpm then 0 else math.clamp((def.def - def.min) / (def.max - def.min), 0, 1)
			fill.Position = UDim2.fromScale(math.min(zero, k), 0)
			fill.Size = UDim2.fromScale(math.abs(k - zero), 1)
			knob.Position = UDim2.fromScale(k, 0.5)
			valueText.Text = tuneValueText(def, v)
		end
		show(values[def.key] or def.def)
		local function setTo(v: number)
			v = math.clamp(def.min + math.floor((v - def.min) / def.step + 0.5) * def.step, def.min, def.max)
			if math.abs(v - def.def) < def.step / 2 then
				v = def.def
			end
			values[def.key] = v
			show(v)
		end
		local function setFrom(x: number)
			local k = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			setTo(def.min + k * (def.max - def.min))
		end
		local dragging = false
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				setFrom(input.Position.X)
			elseif input.KeyCode == Enum.KeyCode.DPadLeft or input.KeyCode == Enum.KeyCode.DPadRight then
				setTo((values[def.key] or def.def) + (if input.KeyCode == Enum.KeyCode.DPadRight then def.step else -def.step))
				sendSetup(values)
			end
		end)
		table.insert(tuneConns, UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				setFrom(input.Position.X)
			end
		end))
		table.insert(tuneConns, UserInputService.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				Audio.click()
				sendSetup(values)
			end
		end))
	end
end

---------------------------------------------------------------------
-- DYNO RUN
---------------------------------------------------------------------
local function line(parent: Instance, a: Vector2, b: Vector2, color: Color3, thick: number, transparency: number?): Frame
	local d = b - a
	return new("Frame", {
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2),
		Size = UDim2.fromOffset(d.Magnitude + 1, thick),
		Rotation = math.deg(math.atan2(d.Y, d.X)),
		Parent = parent,
	})
end

local function dynoFlames(): { ParticleEmitter }
	local out = {}
	local m = car
	local root = m and m.PrimaryPart
	if not (m and root) then
		return out
	end
	local i = 1
	while true do
		local p = m:GetAttribute("Exhaust" .. i)
		if typeof(p) ~= "Vector3" then
			break
		end
		local att = Instance.new("Attachment")
		att.Position = p
		att.Parent = root
		local e = Instance.new("ParticleEmitter")
		e.Rate = 0
		e.LockedToPart = true
		e.EmissionDirection = Enum.NormalId.Back
		e.Lifetime = NumberRange.new(0.05, 0.14)
		e.Speed = NumberRange.new(8, 15)
		e.SpreadAngle = Vector2.new(8, 8)
		e.Size = NumberSequence.new(0.34, 0.04)
		e.Color = ColorSequence.new(Color3.fromRGB(90, 140, 255), Color3.fromRGB(255, 150, 50))
		e.Transparency = NumberSequence.new(0.05, 1)
		e.LightEmission = 1
		e.Brightness = 2
		e.Parent = att
		table.insert(out, e)
		i += 1
	end
	return out
end

function dynoRun()
	if st.dyno then
		return
	end
	st.dyno = true
	local carId = st.carId
	local spec = st.spec
	local set = parts()
	local clean = CarStats.cleanParts(carId, set)
	local tune = CarStats.tuneOf(clean)
	local dyno = CarStats.dyno(carId, set)
	local stock = CarStats.dyno(carId, nil)
	ui.show()
	ui.dynoResult.Text = ""
	ui.dynoLive.TextColor3 = WHITE
	ui.dynoClose.Visible = false
	clear(ui.dynoGraph)
	-- the axes
	local gw, gh = 330, 104
	local topHp, topNm = math.max(dyno.hp, stock.hp) * 1.08, math.max(dyno.nm, stock.nm) * 1.08
	for k = 0, 4 do
		line(ui.dynoGraph, Vector2.new(0, k * gh / 4), Vector2.new(gw, k * gh / 4), WHITE, 1, 0.9)
	end
	local maxRpm = math.max(dyno.redline, stock.redline)
	for k = 1, math.floor(maxRpm / 1000) do
		local x = k * 1000 / maxRpm * gw
		line(ui.dynoGraph, Vector2.new(x, 0), Vector2.new(x, gh), WHITE, 1, 0.94)
		if k % 2 == 0 then
			Pack.text(tostring(k) .. "k", 11, 2, { TextColor3 = GREY, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x, gh + 3), Size = UDim2.fromOffset(28, 13), Parent = ui.dynoGraph })
		end
	end
	local function px(p: any, v: number, top: number): Vector2
		return Vector2.new(p.rpm / maxRpm * gw, gh - v / top * gh)
	end
	-- the stock curve, faint, then the live ones
	for k = 2, #stock.points do
		line(ui.dynoGraph, px(stock.points[k - 1], stock.points[k - 1].hp, topHp), px(stock.points[k], stock.points[k].hp, topHp), WHITE, 1, 0.65)
	end
	local segs: { { rpm: number, hp: Frame, nm: Frame } } = {}
	for k = 2, #dyno.points do
		local a, b = dyno.points[k - 1], dyno.points[k]
		local h = line(ui.dynoGraph, px(a, a.hp, topHp), px(b, b.hp, topHp), WHITE, 3)
		local n = line(ui.dynoGraph, px(a, a.nm, topNm), px(b, b.nm, topNm), Pack.SCROLL, 3)
		h.Visible, n.Visible = false, false
		table.insert(segs, { rpm = b.rpm, hp = h, nm = n })
	end
	pose("dyno")
	Driving.muteEngine(true)
	task.spawn(function()
		task.wait(0.4)
		if not (open and st and st.dyno) then
			return
		end
		local engine = Audio.engine(spec.Class, nil, spec.Id, tune.engine and tune.engine.layout)
		engine:setRedline(dyno.redline)
		engine:setMods(tune)
		engine:setRunning(not spec.Electric)
		if not spec.Electric then
			engine:crank()
		end
		task.wait(if spec.Electric then 0.2 else 1)
		local flames = {} :: { ParticleEmitter } -- shortcut: dyno flames off with the driving ones (owner, 2026-11-21); was dynoFlames()
		local _ = dynoFlames
		local driven = CarStats.of(carId).drive
		local spin = 0
		local rate = 0
		local function step(r: number, throttle: number, dt: number)
			engine:update(r, throttle, 0, 0, 1, 0)
			rate = r * 70
			spin -= rate * dt
			for _, w in wheelMotors do
				if driven == "AWD" or (driven == "FWD") == w.front then
					w.motor.Transform = CFrame.Angles(spin, 0, 0)
				end
			end
			for i, p in rollers do
				p.CFrame *= CFrame.Angles(rate * dt * 2 * (if i % 2 == 0 then 1 else -1), 0, 0)
			end
		end
		-- the pull: idle to the limiter
		local T = 5
		local start = os.clock()
		local last = start
		while open and st and st.dyno do
			local now = os.clock()
			local k = (now - start) / T
			if k >= 1 then
				break
			end
			local r = 0.14 + 0.86 * k ^ 1.1
			step(r, 1, now - last)
			last = now
			local rpm = r * dyno.redline
			local hpNow = 0
			for _, s in segs do
				local on = s.rpm <= rpm
				s.hp.Visible, s.nm.Visible = on, on
			end
			for _, p in dyno.points do
				if p.rpm <= rpm then
					hpNow = math.max(hpNow, p.hp)
				end
			end
			ui.dynoLive.Text = string.format("%d rpm    %d hp", math.floor(rpm / 50) * 50, hpNow)
			task.wait()
		end
		for _, s in segs do
			s.hp.Visible, s.nm.Visible = true, true
		end
		-- on the limiter, then off the throttle: the car's pops
		local holdStart = os.clock()
		last = holdStart
		while open and st and st.dyno and os.clock() - holdStart < 0.7 do
			local now = os.clock()
			step(0.97 + 0.03 * math.sin(now * 40), 1, now - last)
			last = now
			task.wait()
		end
		local liftStart = os.clock()
		last = liftStart
		local nextPop = liftStart + 0.05
		local pops = if tune.pop == "crackle" or tune.pop == "antilag" then 10 elseif tune.pop == "pop" then 6 elseif tune.pop == "burble" then 4 else 2
		while open and st and st.dyno and os.clock() - liftStart < 2 do
			local now = os.clock()
			step(0.14 + 0.83 * math.max(0, 1 - (now - liftStart) / 1.6) ^ 2, 0, now - last)
			last = now
			if pops > 0 and now >= nextPop and not spec.Electric then
				pops -= 1
				nextPop = now + 0.07 + math.random() * 0.12
				engine:pop(0.6 + math.random() * 0.4)
				-- (2026-11-21) flames only with the parts that make them (CarStats.flameLevel)
				local fl = CarStats.flameLevel(tune)
				for _, e in flames do
					if fl > 0 then
						e:Emit(if fl >= 2 then 11 elseif tune.loud >= 2 or tune.decat then 7 else 3)
					end
				end
			end
			task.wait()
		end
		engine:destroy()
		for _, w in wheelMotors do
			w.motor.Transform = CFrame.new()
		end
		for _, e in flames do
			if e.Parent then
				e.Parent:Destroy()
			end
		end
		if not (open and st and st.dyno) then
			return
		end
		local a, b = math.floor(stock.hp + 0.5), math.floor(dyno.hp + 0.5)
		ui.dynoResult.Text = if b ~= a then string.format("%d hp  →  %d hp  (%s%d)", a, b, if b > a then "+" else "", b - a) else string.format("%d hp  ·  stock", b)
		ui.dynoLive.TextColor3 = Pack.SCROLL -- (the colour of the torque's line)
		ui.dynoLive.Text = string.format("%d Nm    redline %.1fk", dyno.nm, dyno.redline / 1000)
		Audio.cutUp(8, "DYNO")
		ui.dynoClose.Visible = true
	end)
end

local function dynoDone()
	st.dyno = false
	Driving.muteEngine(false)
	ui.show()
	pose("home")
end

---------------------------------------------------------------------
-- the screen
---------------------------------------------------------------------
local TABS = { "UPGRADE", "PAINT", "EXTRAS", "TUNE" }
-- (1 Jan 2027) the paint window beside the car; this screen's own pieces wait behind it
local asking = false
local function paint(alone: boolean?)
	if asking or not car then
		return
	end
	asking = true
	local mine = ui.root
	mine.Visible = not alone -- (straight from CARS: the upgrade tab doesn't flash up first)
	local g, side = gui, ui.side
	local function messages(on: boolean) -- (a toast is a screen of its own, and this one hides them all)
		for s in hiddenGuis do
			if s.Name == "Toasts" and s.Parent then
				s.Enabled = on
			end
		end
	end
	CustomsClient.open({
		car = car :: Model,
		carId = st.carId,
		ready = function(share: number)
			if g and g.Parent then
				g.Enabled = false
			end
			messages(true)
			ui.side = math.clamp(share + 0.03, 0.2, 0.65) -- (the car in the middle of what the window leaves free)
			wantShift, wantShiftY = ui.side, 0
			pose("home")
		end,
		turn = function(dx: number)
			yaw -= dx * 0.008
			wantYaw, idle, posed = yaw, 0, false
		end,
		painted = function(look: any)
			CarUpgrades.setLook(st.carId, look)
		end,
		parts = function()
			messages(false)
			Driving.cameraHold = true -- (the paint window let go of it; the workshop still has the camera)
			ui.side = side
			if g and g.Parent then
				g.Enabled, mine.Visible = true, true
			end
			refreshAll()
			ui.show()
			pose("home")
		end,
		leave = function()
			Workshop.close()
		end,
		fail = function(why: string)
			showMsg(why, NO)
		end,
	})
	asking = false
	if not CustomsClient.isOpen() then
		mine.Visible = true -- (no answer: the tabs, with the reason)
	end
end
local function setTab(name: string)
	if st.dyno then
		return
	end
	if name == "PAINT" then
		if CustomsClient.isOpen() then
			Workshop.close() -- (the tuning bay's paint screen is underneath)
		else
			task.spawn(paint)
		end
		return
	end
	st.tab = name
	ui.sure = nil
	for key, t in ui.tabs do
		restyle(t.button, t.word, if key == name then "tab" else "dark")
	end
	refreshAll()
	ui.show()
end

refreshAll = function()
	if not open or not st or not ui.root then
		return
	end
	ui.cashText.Text = money(UI.getCash())
	if st.tab == "UPGRADE" then
		refreshUpgrade()
	elseif st.tab == "EXTRAS" then
		refreshExtras()
	else
		refreshTune()
	end
	if not PHONE then
		-- (a PC draws this screen 620 high, the kit's windows 900: the same weave needs smaller tiles here)
		for _, d in ui.root:GetDescendants() do
			if d.Name == "Mat" then
				d.TileSize = UDim2.fromOffset(150 * BASE / 900, 150 * BASE / 900)
			end
		end
	end
end

local function buildGui()
	local g = Instance.new("ScreenGui")
	g.Name = "Workshop"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 60
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	table.clear(ui)
	Pack.ACCENT = "blue"
	Pack.last = g -- (coins fly to this screen's money)
	ui.tabs = {}
	ui.strips = {}

	-- a drag anywhere on the car turns round it
	local drag: TextButton = new("TextButton", { Name = "Turn", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = g })
	-- everything stands in `root`: the whole screen, drawn BASE high (on a phone inside the notch's safe room)
	local function safe(): (number, number, number, number) -- x, y, w, h in screen px
		if RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true then
			return 0, 0, 812, 375 -- (Studio's phone preview: play_kit.luau scales this box up)
		end
		local size = g.AbsoluteSize
		if size.X < 10 then
			size = camera.ViewportSize
		end
		return 0, 0, size.X, size.Y
	end
	local x, y, w, h = safe()
	local k = h / BASE
	local root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromScale(1 / k, 1 / k), Parent = g })
	local scale = new("UIScale", { Scale = k, Parent = root })
	ui.root, ui.scale = root, scale
	ui.wide = w / k
	ui.sideW = math.clamp(math.floor(ui.wide * 0.31), 226, 262)
	ui.side = (ui.sideW + EDGE) / ui.wide
	ui.sideAnchor = if PHONE then Vector2.new(1, 1) else Vector2.new(1, 0.5)
	ui.sidePos = if PHONE then UDim2.new(1, -EDGE, 1, -EDGE + 2) else UDim2.new(1, -EDGE - 4, 0.5, 12)
	local function fit()
		local _, _, _, now = safe()
		local s = now / BASE
		scale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	table.insert(conns, g:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))

	-- the top row: the tabs, the cash, the X
	local x0 = if PHONE then math.max(EDGE, math.floor(Pack.freeLeft() / k) + 8) else math.max(EDGE, math.floor((Pack.freeLeft() + 14) / k))
	local bar = Pack.piece("bar", K, { Name = "Bar", Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 0, 54), Parent = root })
	Pack.paint(bar, "bar", K, "blue")
	local names = {}
	for _, name in TABS do
		table.insert(names, name)
	end
	local tw = math.clamp(math.floor((ui.wide - x0 - 56 - 116) / #names) - 6, 60, 92)
	for n, name in names do
		local b, t = button("dark", name, 13, { Name = "Tab" .. name, Position = UDim2.fromOffset(x0 + (n - 1) * (tw + 6), 4), Size = UDim2.fromOffset(tw, 42), ZIndex = 3, Parent = root }, function()
			setTab(name)
		end)
		ui.tabs[name] = { button = b, word = t }
	end
	ui.cashText = word("", 19, { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 9), Size = UDim2.fromOffset(112, 28), ZIndex = 3, Parent = root })
	-- (the windows' X; the finger's area is bigger than the picture)
	local close = new("ImageButton", { Name = "Close", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -31, 0, 25), Size = UDim2.fromOffset(56, 50), ZIndex = 4, Parent = root })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), Parent = close })
	close.Activated:Connect(function()
		Audio.click()
		Workshop.close()
	end)
	word(st.spec.Name, 19, { Name = "Car", TextXAlignment = LEFT, Position = UDim2.fromOffset(EDGE, 58), Size = UDim2.fromOffset(ui.wide - ui.sideW - EDGE * 3, 26), Parent = root })

	buildUpgrade()
	buildExtras()
	buildTune()

	-- the dyno's panel
	local dp, dt = box("DynoPanel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(384, 204), Visible = false, Parent = root })
	dt.Text = "DYNO"
	ui.dynoPanel = dp
	ui.dynoLive = word("", 13, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -13, 0, -8), Size = UDim2.fromOffset(210, HEAD - 2), ZIndex = 3, Parent = dp })
	ui.dynoLive:SetAttribute("NoLang", true)
	ui.dynoGraph = new("Frame", { Name = "Graph", BackgroundTransparency = 1, Position = UDim2.fromOffset(27, 30), Size = UDim2.fromOffset(330, 98), ZIndex = 2, Parent = dp })
	ui.dynoResult = word("", 16, { TextXAlignment = LEFT, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -20), Size = UDim2.fromOffset(236, 22), ZIndex = 2, Parent = dp })
	ui.dynoResult:SetAttribute("NoLang", true)
	ui.dynoClose = button("go", "DONE", 14, { Name = "DynoDone", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -11, 1, -8), Size = UDim2.fromOffset(110, 46), Visible = false, ZIndex = 2, Parent = dp }, function()
		dynoDone()
	end)

	-- what is on the screen: the tab's panel and tiles, or the dyno alone
	ui.show = function()
		local up, ex, tu = st.tab == "UPGRADE" and not st.dyno, st.tab == "EXTRAS" and not st.dyno, st.tab == "TUNE" and not st.dyno
		ui.upgrade.Visible, ui.extras.Visible, ui.tune.Visible = up, ex, tu
		for name, s in ui.strips do
			s.frame.Visible = st.tab == name and not st.dyno
		end
		dp.Visible = st.dyno
		wantShift = if st.dyno then 0 else ui.side
		wantShiftY = if st.dyno then (if PHONE then 0.39 else 0.26) elseif tu then -0.06 else (if PHONE then 0.13 else 0.08)
	end

	-- a message line, on a small panel as wide as its words (as UI.toast over a window)
	local say = new("Frame", { Name = "Message", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, -(ui.sideW + EDGE) / 2, 0, 88), Size = UDim2.fromOffset(ui.wide - ui.sideW - EDGE * 3 - 40, 34), Visible = false, ZIndex = 5, Parent = root })
	local plate = Pack.piece("panel", K, { Name = "Plate", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = say })
	ui.msg = word("", 15, { ZIndex = 2, Parent = say }, 9)
	ui.msgPlate = function()
		plate.Size = UDim2.new(math.min(1, ui.msg.TextBounds.X / math.max(ui.msg.AbsoluteSize.X, 1)), 32, 1, 0)
	end
	ui.msg:GetPropertyChangedSignal("TextBounds"):Connect(ui.msgPlate) -- (Burmese is set a moment later)

	-- dragging turns round the car, the wheel comes closer
	local dragging = false
	local lastPos = Vector2.zero
	drag.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			lastPos = Vector2.new(input.Position.X, input.Position.Y)
			idle = 0
		end
	end)
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			local d = p - lastPos
			lastPos = p
			yaw -= d.X * 0.008
			wantYaw = yaw
			pitch = math.clamp(pitch + d.Y * 0.005, 0.05, 0.75)
			wantPitch = pitch
			idle = 0
			posed = false
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			wantDist = math.clamp(wantDist * (1 - input.Position.Z * 0.08), carL * 0.7, carL * 2.4 + 10)
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	table.insert(conns, UserInputService.InputBegan:Connect(function(input, processed)
		if UI.overlayOpen then
			return -- (the "to go" card, ShortCash, lies over this)
		elseif input.KeyCode == Enum.KeyCode.Escape or (not processed and input.KeyCode == Enum.KeyCode.Backspace) then
			if not (st and st.dyno) then
				Workshop.close()
			end
		end
	end))
	-- (a gift, a sale on the market, a level up while it is open. A slider in the hand is left alone)
	local function again()
		if open and st and not st.busy and st.tab ~= "TUNE" then
			refreshAll()
		end
	end
	table.insert(conns, CarUpgrades.onChangeConn(again))
	table.insert(conns, UI.cashChanged.Event:Connect(function()
		if open and ui.cashText then
			ui.cashText.Text = money(UI.getCash())
		end
		again()
	end))
end

---------------------------------------------------------------------
-- open / close
---------------------------------------------------------------------
function Workshop.isOpen(): boolean
	return open or closing
end

function Workshop.close()
	if not open then
		return
	end
	open = false
	CustomsClient.shut()
	if st and st.dyno then
		st.dyno = false
		Driving.muteEngine(false)
	end
	pcall(function()
		RunService:UnbindFromRenderStep("WorkshopCamera")
	end)
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	for _, c in tuneConns do
		c:Disconnect()
	end
	table.clear(tuneConns)
	DayCycle.inside = false
	skyBack()
	townLight()
	if gui then
		gui:Destroy()
		gui = nil
	end
	if car then
		car:Destroy()
		car = nil
	end
	if room then
		room:Destroy()
		room = nil
	end
	if grade then
		grade:Destroy()
		grade = nil
	end
	for g, _ in hiddenGuis do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(hiddenGuis)
	for fx, was in savedBlur do
		if fx.Parent then
			(fx :: any).Enabled = was
		end
	end
	table.clear(savedBlur)
	Driving.workshopOpen = false
	if savedHold then
		Driving.cameraHold = savedHold[1]
		Driving.menuHold = savedHold[2]
		savedHold = nil
	end
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum and savedWalk then
		hum.WalkSpeed = savedWalk[1]
		hum.JumpPower = savedWalk[2]
	end
	savedWalk = nil
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	end)
	camera.CameraType = savedCamType
	camera.FieldOfView = savedFov
	-- (a beat later: Backspace shuts this, and the same press would go on to put the car back on the road)
	closing = true
	task.delay(0.1, function()
		closing = false
	end)
	if letGo then
		letGo(0.1)
		letGo = nil
	end
end

-- tab "PAINT": straight to the paint
function Workshop.open(carId: string, tab: string?)
	if open then
		Workshop.close()
	end
	Audio.ui("Open")
	if not Cars.ById[carId] then
		return
	end
	open = true
	letGo = Windows.hold("workshop")
	st = {
		carId = carId,
		spec = Cars.get(carId),
		tab = "UPGRADE",
		group = "engine",
		extra = "swap",
		busy = false,
		dyno = false,
	}
	for _, g in player.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "Workshop" then
			hiddenGuis[g] = true
			g.Enabled = false
		end
	end
	for _, fx in Lighting:GetChildren() do
		if fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect") then
			savedBlur[fx] = fx.Enabled
			fx.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum then
		savedWalk = { hum.WalkSpeed, hum.JumpPower }
		hum.WalkSpeed = 0
		hum.JumpPower = 0
	end
	savedHold = { Driving.cameraHold, Driving.menuHold }
	Driving.cameraHold = true
	Driving.menuHold = true
	Driving.workshopOpen = true
	savedFov = camera.FieldOfView
	savedCamType = camera.CameraType
	DayCycle.inside = true -- (no sun in the room)
	room = buildRoom()
	skyIn()
	wake(room :: any)
	showCar(carId)
	-- (the room is lit by its own lamps: the sky's light would wash it out)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "WorkshopGrade"
	cc.Brightness = -0.01
	cc.Contrast = 0.1
	cc.Parent = Lighting
	grade = cc

	buildGui()
	yaw, pitch = 2.5, 0.15
	wantYaw, wantPitch = yaw, pitch
	setTab("UPGRADE")
	pose("home")
	dist, look, shiftX, shiftY = wantDist, wantLook, wantShift, wantShiftY
	if tab == "PAINT" then
		task.spawn(paint, true)
	end
	task.spawn(function()
		CarUpgrades.refresh()
		if open and st and st.carId == carId then
			refreshAll()
		end
	end)

	-- (bound last in the frame, so a driving or on-foot camera can't take the shot back)
	pcall(function()
		RunService:UnbindFromRenderStep("WorkshopCamera")
	end)
	RunService:BindToRenderStep("WorkshopCamera", Enum.RenderPriority.Last.Value, function(dt)
		roomLight()
		idle += dt
		if not posed and idle > 1.5 and not st.dyno then
			yaw += dt * 0.12 -- slowly round
			wantYaw = yaw
		end
		local k = math.min(1, dt * 3.5)
		yaw += (wantYaw - yaw) * k
		pitch += (wantPitch - pitch) * k
		dist += (wantDist - dist) * k
		look = look:Lerp(wantLook, k)
		shiftX += (wantShift - shiftX) * k
		shiftY += (wantShiftY - shiftY) * k
		local offset = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch)) * dist
		local v = camera.ViewportSize
		-- the car stands in the middle of the free room: left of the panel, over the tiles
		local halfH = math.tan(math.rad(FOV / 2)) * dist
		local sx = halfH * v.X / v.Y * shiftX
		local sy = -halfH * shiftY
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FOV
		camera.CFrame = CFrame.lookAt(look + offset, look) * CFrame.new(sx, sy, 0)
		camera.Focus = CFrame.new(look)
	end)
end

function Workshop.init()
	CarUpgrades.screen = { open = Workshop.open, close = Workshop.close, isOpen = Workshop.isOpen }
	-- Studio test hooks (MCP clicks don't reach the game): player attribute TestWorkshop = a car id opens it, "" shuts it;
	-- TestWorkshopDo = "tab:EXTRAS", "pick:exhaust" (a tile), "up" (the big button), "upcp", "buy:id", "fit:id",
	-- "off:slot", "sellAll", "dyno", "dynoDone"
	if RunService:IsStudio() then
		player:GetAttributeChangedSignal("TestWorkshop"):Connect(function()
			local id = player:GetAttribute("TestWorkshop")
			if type(id) == "string" and id ~= "" then
				Workshop.open(id)
			else
				Workshop.close()
			end
		end)
		player:GetAttributeChangedSignal("TestWorkshopDo"):Connect(function()
			local cmd = player:GetAttribute("TestWorkshopDo")
			if type(cmd) ~= "string" or not open then
				return
			end
			local what, arg = string.match(cmd, "^(%a+):?(.*)$")
			if what == "tab" then
				setTab(arg)
			elseif what == "pick" then
				if st.tab == "EXTRAS" then
					st.extra = arg
				else
					st.group = arg
				end
				refreshAll()
			elseif what == "up" or what == "upcp" then
				act("stage", { group = st.group, stage = stageOf(st.group).stage + 1, pay = if what == "up" then "cash" else "cp" }, "Upgrade fitted")
			elseif what == "dyno" then
				dynoRun()
			elseif what == "dynoDone" then
				dynoDone()
			elseif what == "buy" then
				act("buy", { part = arg, pay = "cash", install = true })
			elseif what == "fit" then
				act("install", { part = arg })
			elseif what == "off" then
				act("uninstall", { slot = arg })
			elseif what == "sellAll" then
				act("sellAll", {})
			end
		end)
	end
end

return Workshop
