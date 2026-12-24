-- CarStudio (24 Dec): the dark photo studio one car stands in, high above the city, on this screen only (the dealer).
-- A closed black room with a glow along the horizon, our wet concrete on the ground, four lamps that go round with the
-- camera: from every side the light runs over the paint as if the car stood on a turntable.
--   CarStudio.open(at)   at = the ground under the car's middle. Returns the folder: put the car in it
--   CarStudio.step(yaw)  every frame, after the camera is set (yaw: the camera's, round the car, 0 = it looks to -Z)
--   CarStudio.close()    everything as it was
-- The light of the world is off in there (the same recipe as the crate opening: client/CrateOpening)
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")

local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local CarStudio = {}

local BLACK = Color3.new(0, 0, 0)
local HALF, TALL = 78, 44 -- the room: half its width, its height (the camera stays inside: at most 60 from the car)
local GLOW = Color3.fromRGB(40, 54, 80) -- along the horizon
local LIGHT = {
	Brightness = 0,
	Ambient = Color3.fromRGB(34, 36, 44),
	OutdoorAmbient = Color3.fromRGB(34, 36, 44),
	EnvironmentDiffuseScale = 0,
	EnvironmentSpecularScale = 1,
	ExposureCompensation = 0,
}
local HAZE = { Density = 0, Haze = 0, Glare = 0 }
-- kind, where (seen from the camera: +X right, +Z towards it), what it looks at, range, angle, colour, how bright
local LAMPS = {
	{ "SpotLight", Vector3.new(-14, 19, 17), Vector3.new(0, 1.5, 0), 60, 62, Color3.fromRGB(255, 243, 224), 2.8, true },
	{ "SpotLight", Vector3.new(17, 11, -12), Vector3.new(0, 2, 0), 46, 80, Color3.fromRGB(214, 228, 255), 2.4 },
	{ "SpotLight", Vector3.new(-18, 9, -13), Vector3.new(0, 2, 0), 46, 80, Color3.fromRGB(214, 228, 255), 1.6 },
	{ "PointLight", Vector3.new(11, 8, 22), nil, 46, nil, Color3.fromRGB(223, 232, 255), 0.6 },
}

local undo: { () -> () } = {}
local lamps: { { part: BasePart, at: Vector3, look: Vector3? } } = {}
local light: { [string]: any }? = nil
local atmosphere: Atmosphere? = nil
local centre = Vector3.zero
local ground: Part? = nil
local loaded = false -- the wet concrete's pictures

local function put(o: any, key: string, value: any)
	local was = o[key]
	table.insert(undo, function()
		o[key] = was
	end)
	o[key] = value
end

local function wet()
	local g = ground
	if g and loaded and g.MaterialVariant ~= CrateArt.floor then
		g.Color, g.MaterialVariant = Color3.fromRGB(84, 87, 95), CrateArt.floor
	end
end

function CarStudio.open(at: Vector3): Folder
	CarStudio.close()
	centre = at
	local folder = Instance.new("Folder")
	folder.Name = "CarStudio"
	local function block(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material
		p.Parent = folder
		return p
	end
	-- the walls: black, and at their foot the glow (the ground runs out into it: no line shows where it ends)
	for k = 0, 3 do
		local turn = CFrame.new(at) * CFrame.Angles(0, k * math.pi / 2, 0)
		local wall = block("Wall", Vector3.new(HALF * 2 + 2, TALL, 1), turn * CFrame.new(0, TALL / 2 - 0.5, HALF + 0.5), BLACK, Enum.Material.Neon)
		local face = Instance.new("SurfaceGui")
		face.Name = "Horizon"
		face.Face = Enum.NormalId.Front
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 4
		face.LightInfluence = 0
		face.Parent = wall
		local f = Instance.new("Frame")
		f.BackgroundColor3 = GLOW
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0, 1)
		f.Position = UDim2.fromScale(0, 1)
		f.Size = UDim2.fromScale(1, 0.75)
		f.Parent = face
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.82), NumberSequenceKeypoint.new(1, 0) })
		g.Parent = f
	end
	-- (the ceiling also keeps the rain off: Weather looks for a roof over the camera)
	block("Ceiling", Vector3.new(HALF * 2 + 2, 1, HALF * 2 + 2), CFrame.new(at + Vector3.new(0, TALL, 0)), BLACK, Enum.Material.Neon).CanQuery = true
	-- the ground: dark concrete, wet as soon as its pictures are there; towards the walls it takes the glow's colour
	local floor = block("Ground", Vector3.new(HALF * 2, 1, HALF * 2), CFrame.new(at - Vector3.new(0, 0.5, 0)), Color3.fromRGB(22, 23, 27), Enum.Material.Concrete)
	ground = floor
	local fade = Instance.new("SurfaceGui")
	fade.Name = "Fade"
	fade.Face = Enum.NormalId.Top
	fade.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	fade.PixelsPerStud = 4
	fade.LightInfluence = 0
	fade.Parent = floor
	for i, e in { { 0, 0, 0.36, 1 }, { 0, 0, 1, 0.36 }, { 1, 0, 0.36, 1 }, { 0, 1, 1, 0.36 } } do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = GLOW
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(e[1], e[2])
		f.Position = UDim2.fromScale(e[1], e[2])
		f.Size = UDim2.fromScale(e[3], e[4])
		f.Parent = fade
		local g = Instance.new("UIGradient")
		g.Rotation = (i - 1) * 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.65, 0.8), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
	end
	wet()
	if not loaded then
		task.spawn(function()
			local m = MaterialService:FindFirstChild(CrateArt.floor)
			if m then
				pcall(function()
					ContentProvider:PreloadAsync({ m })
				end)
				loaded = true
				wet()
			end
		end)
	end
	-- the lamps
	for i, t in LAMPS do
		local p = block("Lamp" .. i, Vector3.new(0.2, 0.2, 0.2), CFrame.new(at + t[2]), BLACK, Enum.Material.SmoothPlastic)
		p.Transparency = 1
		local l = Instance.new(t[1]) :: any
		l.Range, l.Color, l.Brightness = t[4], t[6], t[7]
		l.Shadows = t[8] == true and not LowEnd.on
		if t[5] then
			l.Angle, l.Face = t[5], Enum.NormalId.Front
		end
		l.Parent = p
		table.insert(lamps, { part = p, at = t[2], look = t[3] })
	end

	-- the light of the world outside
	local now = table.clone(LIGHT)
	if LowEnd.on then
		now.EnvironmentSpecularScale = 0 -- (the town's sky stays there: nothing may mirror it)
	end
	light = now
	for key, value in now do
		put(Lighting, key, value)
	end
	for _, e in Lighting:GetChildren() do
		if e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("SunRaysEffect") then
			if e.Enabled then
				put(e, "Enabled", false)
			end
		elseif e:IsA("Atmosphere") then
			atmosphere = e
			for key, value in HAZE do
				put(e, key, value)
			end
		elseif e:IsA("Sky") and not LowEnd.on then
			put(e, "Parent", nil)
		end
	end
	if not LowEnd.on then
		local side = CrateArt.sky.side
		local sky = Instance.new("Sky")
		sky.Name = "StudioLamps"
		sky.SkyboxUp, sky.SkyboxDn = CrateArt.sky.up, CrateArt.sky.down
		sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxFt, sky.SkyboxBk = side, side, side, side
		sky.CelestialBodiesShown = false
		sky.StarCount = 0
		sky.Parent = Lighting
		table.insert(undo, function()
			sky:Destroy()
		end)
	end
	table.insert(undo, function()
		folder:Destroy()
	end)
	folder.Parent = workspace
	CarStudio.step(0)
	return folder
end

function CarStudio.step(yaw: number)
	local now = light
	if not now then
		return
	end
	local turn = CFrame.new(centre) * CFrame.Angles(0, yaw, 0)
	for _, l in lamps do
		local p = (turn * CFrame.new(l.at)).Position
		l.part.CFrame = if l.look then CFrame.lookAt(p, centre + l.look) else CFrame.new(p)
	end
	-- (the clock writes the light again and again)
	local world, air = Lighting :: any, atmosphere :: any
	for key, value in now do
		if world[key] ~= value then
			world[key] = value
		end
	end
	if air then
		for key, value in HAZE do
			if air[key] ~= value then
				air[key] = value
			end
		end
	end
end

function CarStudio.close()
	light, atmosphere, ground = nil, nil, nil
	table.clear(lamps)
	while #undo > 0 do
		pcall(table.remove(undo) :: any)
	end
end

return CarStudio
