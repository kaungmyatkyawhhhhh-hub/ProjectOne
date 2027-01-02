--[[
	Real surfaces on the new imports only (owner, 2026-11-04: "make the car exterior looks better and
	the interior also better", "I meant the new imports only"). Parts carry plain names from
	tools/lambo/finish_car.py. Paint: a glossy MaterialVariant, so the colour stays true and the shine
	comes at the edges (Reflectance washes it with the sky). Everything else already has its own
	SurfaceAppearance in ReplicatedStorage.CarModels (tools/lambo/PbrApply.luau). Lenses: tinted see-through
	covers, so the lamps inside show. The variants are in MaterialService, saved in the place.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local CarFinish = {}

CarFinish.CARS = {
	lambrini_lp700 = true,
	lambrini_lp750 = true,
	lambrini_lp570 = true,
	lambrini_lp560 = true,
	lambrini_huracan = true,
	lambrini_performante = true,
	lambrini_sto = true,
	lambrini_sterrato = true,
	lambrini_revuelto = true,
	lambrini_lp640 = true,
	lambrini_lp670 = true,
	lambrini_urusp = true,
	ferrara_california = true,
	ferrara_458spider = true,
	ferrara_458speciale = true,
	dearb_focus_rs = true,
	lexis_lfa = true,
	lexis_lfa_circuit = true,
	lambrini_countach = true,
	bentz_s680 = true,
	bentz_gls = true,
	mclaran_12c = true,
	bentz_sls = true,
	fire_pumper = true, -- (job cars: no Body_Paint part, so nothing is painted over their picture)
	fire_rescue = true,
	fire_ladder = true,
	police_hilux = true, police_mark2 = true, police_crown = true,
	astin_dbx = true,
	ferrara_599 = true,
	bentz_sl65bs = true,
	bentlee_contgt = true,
	nisun_350z = true,
	bnw_330i_g20 = true,
	audy_r8 = true,
	audy_r8_lw = true,
	audy_r8_4s = true,
	bnw_m5_e60 = true,
	bentlee_bentayga = true,
	nisun_gtr = true,
	bnw_m5_f90 = true,
	bnw_m4_f82 = true,
	porsha_gt3 = true,
	bnw_m3_e92 = true,
	toyoka_chaser = true,
	toyoka_supra_mk4 = true,
	nisun_r34 = true,
	toyoka_ae86 = true,
	ronin_cp9a_champ = true,
	ronin_cp9a = true,
	pleiad_gc8 = true,
	ronin_ct9a = true, -- (2026-12-07: the 2006 model, imported by Claude through Open Cloud)
	ronin_cz4a = true,
	pleiad_gdb = true,
	pleiad_zc6 = true,
	bentz_cls63s = true, -- (28 Dec 2026: these four)
	bentz_cla45 = true,
	bentz_g63 = true,
	bnw_m3_f80 = true,
	lexis_lx570 = true,
} :: { [string]: boolean }

-- Optima Werkz' finishes on these cars
CarFinish.VARIANT = {
	gloss = "CL_PaintGloss",
	matte = "CL_PaintMatte",
	metallic = "CL_PaintMetal",
	satin = "CL_PaintSatin",
} :: { [string]: string }
-- (28 Dec) the shine a car comes with, where the real one of our photos is not glossy. Customs' STOCK gives it back
CarFinish.FACTORY = {
	lambrini_svj = "matte",
	lambrini_svj63 = "matte",
	bnw_m5_f90 = "satin",
} :: { [string]: string }

-- (2026-11-06, the Ghost Driver look: new models only, never the older ones) the new models that came
-- before the list above: they get the contact shadow and the carbon too, and the two SVJs the paint
CarFinish.NEW = table.clone(CarFinish.CARS)
for _, id in { "lambrini_svj", "lambrini_svj63", "bugotti_veyron", "bugotti_veyron_sport", "bugotti_veyron_top", "bugotti_chiron", "bugotti_chiron_pursport", "bugotti_chiron_supersport" } do
	CarFinish.NEW[id] = true
end
local PLAIN_PAINT = { Body_A_CAR_PAINT = true, Body_MAIN_PAINT = true } -- (the SVJs' paint: a plain colour, no picture)
local CARBON_TINT = Color3.fromRGB(150, 150, 156) -- darker than its picture, less shine than the paint

-- can Customs give this car a real satin?
function CarFinish.hasPaint(id: string): boolean
	return CarFinish.CARS[id] == true or id == "lambrini_svj" or id == "lambrini_svj63"
end

local GLASS = "CL_GlassGloss"
local LENS = {
	Red = { color = Color3.fromRGB(150, 12, 14), transparency = 0.32 },
	Orange = { color = Color3.fromRGB(226, 110, 18), transparency = 0.4 },
	Clear = { color = Color3.fromRGB(14, 16, 20), transparency = 0.9 }, -- (28 Dec: 0.72 was a smoked cover, and chrome bowls became black holes; real ones are clear glass. The same as every window)
} :: { [string]: { color: Color3, transparency: number } }

-- (27 Dec) tail lamps that had no red in them with the lights off: seen on the tour of all 58 cars, against real photos.
-- RED_PART: the red lens is in the model, under another name. RED_SHELL: the lamp is part of one big lamp picture; its own shell
-- (LampFx_Tail) is a smoked red cover while the lights are off. (The DBX707's lamps really have no red: left alone.)
CarFinish.RED_PART = {
	lambrini_lp670 = "SeeThrough_Window2",
	lambrini_lp700 = "SeeThrough_Lens_Orange",
	ferrara_458spider = "SeeThrough_Window",
	lambrini_svj63 = "SeeThrough_RED_GLASS",
	bugotti_veyron = "Body_detail_glass_red", -- (red rings round clear glass)
	-- (28 Dec: the Veyron Sport is not here: its lamps are clear by day on the real car and light red through TailLights)
	bugotti_veyron_top = "SeeThrough_RED_BLASS", -- (only the two reflectors low in the grille: the round lamps are clear, as they should be)
	bugotti_chiron = "SeeThrough_Chironred_glass",
	bugotti_chiron_pursport = "SeeThrough_RED_GLASS",
	bugotti_chiron_supersport = "SeeThrough_red_glass",
} :: { [string]: string }
-- (28 Dec) the other way round: the model's red lens is clear by day on the real car (the 12C's thin LED strips between black
-- slats, white with the lamps off). It still lights red: Driving puts this look back only when the lamps are off.
CarFinish.CLEAR_TAIL = { mclaran_12c = true } :: { [string]: boolean }
local STRIP = { color = Color3.fromRGB(178, 182, 188), transparency = 0.2 }
CarFinish.RED_SHELL = { lambrini_sto = true, lambrini_performante = true, lambrini_urusp = true, lambrini_revuelto = true } :: { [string]: boolean }

-- a tail lamp's shell with the lights off (Driving and LampLife call it too)
function CarFinish.shellOff(t: BasePart)
	if t:GetAttribute("RedOff") then
		t.Material = Enum.Material.SmoothPlastic
		t.MaterialVariant = GLASS
		t.Color = Color3.fromRGB(96, 6, 10)
		t.Transparency = 0.42
	else
		t.Transparency = 1
	end
end

local function bare(p: BasePart)
	local sa = p:FindFirstChildOfClass("SurfaceAppearance")
	if sa then
		sa:Destroy()
	end
	if p:IsA("MeshPart") then
		pcall(function()
			(p :: MeshPart).TextureID = ""
		end)
	end
end

-- (27 Dec, owner: "side of the urus have some auras") these models carry their lamps twice: Body_LampGlow is the very same mesh in
-- the very same place as Body_Lamp, with the picture of the LIT lamps, and that picture shines by itself day and night. On the
-- Urus it won: orange strips on both mirrors, pale panels at the corners, red bars at the back, all with the lamps off. The shells
-- (LampFx) light the lamps, so the second skin is not drawn (CarSkin). Its piece on a mirror is that mirror's indicator.
-- (28 Dec) The Continental's 66 faces are twins too: they drew the strip over its rear window red through the black one.
CarFinish.GLOW_SKIN = { lambrini_urusp = true, lambrini_sto = true, lambrini_performante = true, bentlee_contgt = true } :: { [string]: boolean }
function CarFinish.isGlowSkin(id: string, name: string): boolean
	return CarFinish.GLOW_SKIN[id] == true and name:sub(1, 13) == "Body_LampGlow"
end
-- side = the front door it hangs on: dark until CarLamps blinks it; a hair bigger, so it lies over the lens and not in it
function CarFinish.mirrorLamp(p: BasePart, side: string)
	bare(p)
	p.Size *= 1.08
	p.Material = Enum.Material.Neon
	p.Transparency = 1
	p.CastShadow = false
	p:SetAttribute("Trim", nil)
	p:SetAttribute("SrcName", "LampFx_MirrorTurn" .. side)
end

-- the game's shade is blue and a cabin is all shade: a soft warm light inside your own car, so black
-- leather reads black and not navy (only yours: one light, and only where you sit)
local function cabinLight(skin: Instance)
	local model = skin.Parent
	if not model or not model:IsA("Model") or model.Name ~= Players.LocalPlayer.Name then
		return
	end
	local root = model.PrimaryPart
	local eye = model:GetAttribute("Eye")
	if not root or typeof(eye) ~= "Vector3" then
		return
	end
	local at = Instance.new("Attachment")
	at.Name = "CabinLight"
	at.Position = Vector3.new(0, eye.Y + 0.1, eye.Z + 0.2) -- (between the seats, under the roof: nearer the dash it burns a patch on it)
	at.Parent = root
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 246, 236)
	light.Brightness = 0.55
	light.Range = 3.2 -- (2026-11-06: 7 reached the road under the car and lit a patch there)
	light.Shadows = false
	light.Parent = at
	task.spawn(function() -- (27 Dec) at night only: by day it lit the cabin evenly, where a real one is dark with hard sun shapes
		while at.Parent do
			local h = Lighting.ClockTime
			light.Brightness = 0.55 * math.clamp(math.max(h - 17.2, 6.8 - h), 0, 1)
			task.wait(3)
		end
	end)
end

-- (26 Dec 2026) paint can only mirror the sky and real lamps, and the night sky gives it nothing: a dark car was a black
-- hole between two street lamps. Two small lamps over your own car, at night only, put lamp shine on the paint.
local function nightShine(skin: Instance)
	local model = skin.Parent
	local root = if model and model:IsA("Model") then model.PrimaryPart else nil
	if not (model and root) or model.Name ~= Players.LocalPlayer.Name or root:FindFirstChild("NightShine") then
		return
	end
	local half = (select(2, (model :: Model):GetBoundingBox()) :: Vector3).Z / 2
	local lamps = {}
	for _, s in { -1, 1 } do
		local at = Instance.new("Attachment")
		at.Name = "NightShine"
		at.Position = Vector3.new(2.6 * s, 4.6, (half - 0.4) * s)
		at.Parent = root
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 246, 232)
		l.Brightness = 1.1
		l.Range = 8
		l.Shadows = false
		l.Enabled = false
		l.Parent = at
		table.insert(lamps, l)
	end
	task.spawn(function()
		while root.Parent do
			local h = Lighting.ClockTime
			for _, l in lamps do
				l.Enabled = h > 18.4 or h < 5.8
				l.Brightness = if Players.LocalPlayer:GetAttribute("PhotoOpen") then 0.35 else 1.1 -- (a photo: the street's lamps light it)
			end
			task.wait(3)
		end
	end)
end

-- a soft dark shadow right under the car, on top of the real one, so it never looks like it floats: a wide soft patch and a
-- tight dark one. (27 Dec: "it must look identical ... they think its real life") it was a lit picture on a part: it mirrored
-- the sky, so it was grey instead of black and drew a grey film over the tyres' feet. A flat Beam takes no light at all.
-- at = the car's bottom centre as the root sees it, size = the car's width, height and length.
function CarFinish.footShadow(root: BasePart, at: Vector3, size: Vector3)
	if root:FindFirstChild("FootShadow") then
		return
	end
	for _, row in { { 1.16, 1.1, 0.06, 0.55 }, { 1.04, 1.02, 0.09, 0.12 } } do
		local long = size.Z * row[2]
		local ends = {}
		for i, s in { -1, 1 } do
			local a = Instance.new("Attachment")
			a.Name = "FootShadow"
			a.CFrame = CFrame.fromMatrix(at + Vector3.new(0, row[3], s * long / 2), Vector3.zAxis, Vector3.xAxis)
			a.Parent = root
			ends[i] = a
		end
		local b = Instance.new("Beam")
		b.Name = "FootShadow"
		b.Attachment0 = ends[1]
		b.Attachment1 = ends[2]
		b.Width0 = size.X * row[1]
		b.Width1 = b.Width0
		b.Texture = Config.Look.ShadowImage
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureLength = 1
		b.TextureSpeed = 0
		b.FaceCamera = false
		b.Segments = 1
		b.Color = ColorSequence.new(Color3.new(0, 0, 0))
		b.Transparency = NumberSequence.new(row[4])
		b.LightEmission = 0
		b.LightInfluence = 0
		b.Parent = root
	end
end

local function contactShadow(skin: Instance)
	local model = skin.Parent
	local root = if model and model:IsA("Model") then model.PrimaryPart else nil
	if not (model and root) then
		return
	end
	local box, size = (model :: Model):GetBoundingBox()
	local mid = root.CFrame:ToObjectSpace(box).Position
	CarFinish.footShadow(root, mid - Vector3.new(0, size.Y / 2, 0), size)
end

-- (27 Dec, owner: "in our game, our lamborghini doesnt have those so it looks fake") read off photos of the real car from the
-- same angles (City Legends/2026-12-27 Real SV against ours - study.md): its lamps are almost black when off, its lower trim is
-- satin black, its glass is dark from outside. lamp, trim = brightness of the part's own picture, 0 to 255.
CarFinish.LOOK = {
	lambrini_lp750 = { lamp = 97, trim = 84 },
	lambrini_lp700 = { lamp = 184 },
} :: { [string]: { lamp: number, trim: number? } }
local TRIM = { Body_Trim = true, Body_Trim2 = true, Body_Belt = true, Body_Base = true }

local function dress(look: { lamp: number, trim: number? }, d: BasePart, src: string)
	local v = if src == "Body_Lamp" then look.lamp elseif TRIM[src] then look.trim else nil
	local s = d:FindFirstChildOfClass("SurfaceAppearance")
	if v and s then
		s.Color = Color3.fromRGB(v, v + 1, v + 4)
	end
end

-- (31 Dec, owner: "in real life, from outside its super tinted like a 5% tint and from interior inside, its super clear") At 0.9
-- see-through every window was a hole. Now closed and near black, so it mirrors the sky; solid, because Roblox drew the far window
-- over the near one. From a seat seeOut makes it clear. (seven cars had windows and lamp covers in one mesh: split by tools/cars/GlassSplit31.luau)
local WINDOW = { Window = true, SeeThrough_black_glass = true, SeeThrough_ClearGlass = true, SeeThrough_ChironMI_Glass1 = true, SeeThrough_GLASS = true, SeeThrough_Bugatti_VeyronSuperSport = true } :: { [string]: boolean }
-- (1 Jan 2027) dark glass that has another name in the car's model: it keeps its look outside, from a seat it is clear too
local FILM = { bentz_gls = { Body_Trim6 = true } } :: { [string]: { [string]: boolean } }
local function darkGlass(d: BasePart, src: string)
	if not (WINDOW[src] or src:sub(1, 17) == "SeeThrough_Window" or (src == "SeeThrough_Bugatti_VeyronGrandSport" and d:GetAttribute("DoorSide"))) then
		return
	end
	local a = { d.Size.X, d.Size.Y, d.Size.Z }
	table.sort(a)
	if a[2] < 0.45 or d.Size.Y < 0.45 then
		return -- (a side marker or a strip; both markers of a car can be one wide piece)
	end
	d.Material = Enum.Material.SmoothPlastic
	d.MaterialVariant = GLASS
	d.Color = Color3.fromRGB(7, 8, 9)
	d.Transparency = 0
	d:SetAttribute("InsideClear", 0.97)
end
-- the camera is in this car's cabin (or left it)
function CarFinish.seeOut(model: Instance, on: boolean)
	for _, d in model:GetDescendants() do
		local clear = if d:IsA("BasePart") then d:GetAttribute("InsideClear") else nil
		if clear then
			(d :: BasePart).LocalTransparencyModifier = if on then clear :: number else 0
		end
	end
end

-- (31 Dec, against photos of an Aventador, a 911 and GT-Rs in Yangon: City Legends/2026-12-31 Cars against real Yangon supercars.md)
-- a real black car is never 0: it shows its surroundings. Dark gloss paint is lifted, everything else stays the player's colour
function CarFinish.tone(c: Color3): Color3
	local m = math.max(c.R, c.G, c.B)
	local add = (m ^ 4 + 0.1 ^ 4) ^ 0.25 - m
	return Color3.new(math.min(1, c.R + add), math.min(1, c.G + add), math.min(1, c.B + add))
end
-- bright trim was white from every side; real chrome is a dark mirror with a bright edge
local CHROME = { Body_Chrome = true, Body_Chrome2 = true, Body_Chrome_Pipe = true, Body_Chrome_Satin = true, Body_Exhaust = true, Body_Mirror = true, Body_Rail = true, Body_Steel = true }
local function darkChrome(d: BasePart, src: string) -- (by name: a running game may not read a SurfaceAppearance's maps)
	if CHROME[(src:gsub("_D[LR]%d?$", ""))] and d:FindFirstChildOfClass("SurfaceAppearance") and math.min(d.Color.R, d.Color.G, d.Color.B) > 0.5 then
		d.Color = d.Color:Lerp(Color3.new(), 0.5)
	end
end

local function coat(d: BasePart, id: string)
	d.Material = Enum.Material.SmoothPlastic
	d.MaterialVariant = CarFinish.VARIANT[CarFinish.FACTORY[id] or "gloss"]
	d.Reflectance = 0
	if not CarFinish.FACTORY[id] then
		d.Color = CarFinish.tone(d.Color)
	end
	d:SetAttribute("PbrPaint", true)
end

function CarFinish.apply(id: string, skin: Instance)
	contactShadow(skin) -- (every car since 26 Dec: phones draw no real shadows, so the others floated)
	nightShine(skin)
	for _, d in skin:GetDescendants() do
		if d:IsA("BasePart") then
			local src = tostring(d:GetAttribute("SrcName") or "")
			darkGlass(d, src)
			if FILM[id] and FILM[id][src] then
				d:SetAttribute("InsideClear", 0.97)
			end
			darkChrome(d, src)
		end
	end
	if not CarFinish.NEW[id] then
		return
	end
	local full = CarFinish.CARS[id]
	if full then
		cabinLight(skin)
	end
	for _, d in skin:GetDescendants() do
		if not d:IsA("BasePart") then
			continue
		end
		local src = d:GetAttribute("SrcName")
		if type(src) ~= "string" then
			continue
		end
		local low = src:lower()
		if low:find("carbon", 1, true) and not low:find("cabin", 1, true) and d:IsA("MeshPart") and d.TextureID ~= "" then
			d.Color = CARBON_TINT
			d.Reflectance = 0
		end
		if PLAIN_PAINT[src] then
			coat(d, id)
		end
		if not full and src:sub(1, 19) ~= "SeeThrough_Lens_Red" and src ~= "SeeThrough_LampCover" then
			continue
		end
		if src:sub(1, 10) == "Body_Paint" then
			coat(d, id)
		elseif src:sub(1, 16) == "SeeThrough_Lens_" or src == "SeeThrough_LampCover" then -- (31 Dec: LampCover = cut out of the window mesh, GlassSplit31)
			local kind = if src == "SeeThrough_LampCover" then "Clear" else src:sub(17):match("^%a+") or ""
			local lens = if kind == "Red" and CarFinish.CLEAR_TAIL[id] then STRIP else LENS[kind]
			if lens then
				bare(d)
				d.Color = lens.color
				d.Material = Enum.Material.SmoothPlastic
				d.MaterialVariant = GLASS
				d.Transparency = lens.transparency
				d.Reflectance = 0
				d.CastShadow = false
				if d:GetAttribute("OwnLens") then -- (27 Dec) with the lamps off Driving puts these back: this look, not the raw grey part
					d:SetAttribute("OwnLens", lens.transparency)
					d:SetAttribute("LensColour", lens.color)
					d:SetAttribute("LensMaterial", "SmoothPlastic")
				end
			end
		elseif src:sub(1, 17) == "SeeThrough_Window" then
			d.MaterialVariant = GLASS -- (the small ones; darkGlass did the windows)
		end
		if CarFinish.LOOK[id] then
			dress(CarFinish.LOOK[id], d, src)
		end
	end
end

return CarFinish
