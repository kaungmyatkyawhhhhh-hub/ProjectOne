--[[
	The working lamps of the newest models (owner, 2026-11-06: "make proper working headlights", "the
	headlight and taillight NEEDS to work in its proper place"; 2026-11-07: "only do the hyper cars for
	now"). Each car in CARS has lamp shells in ReplicatedStorage.CarModels (LampFx_<role><L/R>, cut from
	the model's own lamp pieces by tools/lamps): HeadCore (projectors, LED strips), HeadGlass (the
	cover), TurnF, TurnR, Rev, and Tail where the model's own lens isn't a part of its own. Every other
	car keeps the old lights exactly: nothing here touches them.

	Beams: DRL (the strips glow with the engine on, DAY_STRIP), low, high, off; Auto follows DayCycle and tunnels.
	A SpotLight stops at 60 studs, so high beam adds one more light further up the road.
	Real lights only on the player's car and the nearest few (Config.Lamps.NearCars); the rest glow.
	The driver's game sends the beam to the others through the "Beam" attribute (CarSignals).
]]

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local Config = require(Shared:WaitForChild("Config"))

local LampLife = require(script.Parent:WaitForChild("LampLife")) -- (27 Dec 2026) bulbs fade, LEDs snap, unlock show, extra lamps
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local WorldFx = require(script.Parent:WaitForChild("WorldFx"))

local L = Config.Lamps
local AMBER = Color3.fromRGB(255, 108, 0) -- (24 Dec: 255,140,16 came out yellow on a lit Neon lens)
local WHITE = Color3.fromRGB(255, 252, 244)

local CarLamps = {}

CarLamps.wet = 0 -- how wet it is (Driving.wet, set by Weather; Driving passes it on)

-- the models with shells (a trim on another car's model counts through Cars.modelOf)
CarLamps.CARS = {
	lexis_lfa = true, lexis_lfa_circuit = true,
	lambrini_lp570 = true, lambrini_lp560 = true, lambrini_huracan = true, lambrini_performante = true, lambrini_sto = true,
	lambrini_sterrato = true, lambrini_lp640 = true, lambrini_lp670 = true, lambrini_urusp = true, lambrini_countach = true,
	ferrara_california = true, ferrara_458spider = true, ferrara_458speciale = true,
	dearb_focus_rs = true, bentz_s680 = true, bentz_gls = true,
	lambrini_lp700 = true, lambrini_lp750 = true, lambrini_revuelto = true, lambrini_svj = true, lambrini_svj63 = true,
	bugotti_veyron = true, bugotti_veyron_sport = true, bugotti_veyron_top = true,
	bugotti_chiron = true, bugotti_chiron_pursport = true, bugotti_chiron_supersport = true,
	audy_r8 = true, -- (its shells cut from the 2010 model's own lamps, 2026-11-09)
	audy_r8_lw = true, -- (the 2011 model's own lamps, 2026-11-09)
	audy_r8_4s = true, -- (the 2016 model's own lamps, 2026-11-09)
	bnw_m5_e60 = true, -- (the 2009 model's own lamps, 2026-11-10)
	bentlee_bentayga = true, -- (the 2018 model's own lamps, 2026-11-10)
	nisun_gtr = true, -- (the 2013 model's own lamps, 2026-11-10)
	bnw_m5_f90 = true, -- (the 2022 model's own lamps, 2026-11-10)
	bnw_m4_f82 = true, -- (the 2018 model's own lamps, 2026-11-12)
	porsha_gt3 = true, -- (the 2019 model's own lamps, 2026-11-13)
	bnw_m3_e92 = true, -- (the 2011 model's own lamps, 2026-11-13)
	toyoka_chaser = true, -- (the JZX100 model's own lamps, re-converted 2026-11-14)
	toyoka_supra_mk4 = true, -- (the 1994 SZ-R model's own lamps, 2026-11-14)
	nisun_r34 = true, -- (the ARjun.JS model's own lamps, 2026-11-21)
	toyoka_ae86 = true, -- (the 1985 model's own lamps, the pop-ups raised for good, 2026-11-14)
	ronin_cp9a_champ = true, -- (the 1999 champion's edition model's own lamps, 2026-11-14)
	ronin_cp9a = true, -- (the 1999 model's own lamps, 2026-11-14)
	pleiad_gc8 = true, -- (the 1998 wide-body model's own lamps, 2026-11-15)
	ronin_ct9a = true, ronin_cz4a = true, pleiad_gdb = true, pleiad_zc6 = true, -- (the models' own lamps, imported 2026-12-07)
	bentlee_contgt = true, astin_dbx = true, bentz_sl65bs = true, bnw_330i_g20 = true, -- (shells cut in Studio from the models' own lamps, tools/lamps/lampfx_studio.py, 2026-11-21)
	bentz_sls = true, ferrara_599 = true, mclaran_12c = true, nisun_350z = true, -- (the same, 2026-11-21)
	bentz_cls63s = true, bentz_cla45 = true, bentz_g63 = true, lexis_lx570 = true, bnw_m3_f80 = true, -- (the new models' own lamps, 2026-12-28; names: tools/newcar/lamp_names.json)
	fire_pumper = true, fire_rescue = true, fire_ladder = true, -- (2 Jan 2027, the models' own lamps)
	police_hilux = true, police_mark2 = true, police_crown = true,
} :: { [string]: boolean }

-- (28 Dec 2026) the cars whose inner lamp (LampFx_HeadCore) is only the daytime strip, looked at one by one against real
-- photos: these glow by day with the engine on. On every other car the inner lamp is the whole bowl with its lenses, and by
-- day it showed as a flat white plate (S680, Bentayga, R8, every BMW, the Chirons ...): there the lamp stays as the model has
-- it, chrome and dark glass, until low beam. It was a list of cars that must NOT glow, so every new car came in with white
-- lamps; now a car glows only when somebody has put it here (tools/cars/test_lamps.py).
CarLamps.DAY_STRIP = {
	lambrini_huracan = true, lambrini_performante = true, lambrini_sto = true, lambrini_sterrato = true,
	lambrini_lp700 = true, lambrini_lp750 = true, lambrini_svj = true, lambrini_svj63 = true, lambrini_revuelto = true,
	bentz_gls = true, bentz_cls63s = true, bentz_cla45 = true, bentz_g63 = true,
	bentz_s680 = true, -- (1 Jan 2027: its bar and three cubes shine by themselves now, SKIN below; no white plate any more)
} :: { [string]: boolean }

-- the real car's lamps by model and year: warm halogen, cool xenon, white LED (shells and beams)
local HALOGEN, XENON, LED = Color3.fromRGB(255, 214, 160), Color3.fromRGB(240, 246, 255), Color3.fromRGB(228, 238, 255)
CarLamps.TINT = {
	toyoka_ae86 = HALOGEN, toyoka_chaser = HALOGEN, toyoka_supra_mk4 = HALOGEN, ronin_cp9a = HALOGEN, ronin_cp9a_champ = HALOGEN,
	pleiad_gc8 = HALOGEN, ronin_ct9a = XENON, ronin_cz4a = XENON, pleiad_gdb = XENON, pleiad_zc6 = XENON, -- (2026-12-07: the 22B halogen; Evo IX / X, GD STI, BRZ HID)
	lambrini_countach = HALOGEN, fire_pumper = HALOGEN, fire_rescue = HALOGEN, fire_ladder = HALOGEN,
	police_hilux = HALOGEN, police_mark2 = HALOGEN, police_crown = HALOGEN,
	audy_r8 = XENON, audy_r8_lw = XENON, nisun_gtr = XENON, nisun_r34 = XENON, -- (the BNR34: HID low beams)
	bnw_m5_e60 = XENON, bnw_m3_e92 = XENON,
	lambrini_lp560 = XENON, lambrini_lp570 = XENON, lambrini_lp640 = XENON, lambrini_lp670 = XENON, lambrini_lp700 = XENON,
	lambrini_lp750 = XENON, ferrara_458spider = XENON, ferrara_458speciale = XENON, ferrara_california = XENON,
	bugotti_veyron = XENON, bugotti_veyron_sport = XENON, bugotti_veyron_top = XENON,
	lexis_lfa = XENON, lexis_lfa_circuit = XENON, bentz_cla45 = XENON, bentz_g63 = XENON, dearb_focus_rs = XENON,
	audy_r8_4s = LED, bnw_m4_f82 = LED, bnw_m3_f80 = LED, bnw_m5_f90 = LED,
	bugotti_chiron = LED, bugotti_chiron_pursport = LED, bugotti_chiron_supersport = LED,
	lambrini_huracan = LED, lambrini_performante = LED, lambrini_sto = LED, lambrini_sterrato = LED, lambrini_svj = LED,
	lambrini_svj63 = LED, lambrini_revuelto = LED, lambrini_urusp = LED,
	bentlee_bentayga = LED, bentz_gls = LED, bentz_s680 = LED, bentz_cls63s = LED, lexis_lx570 = LED, porsha_gt3 = LED,
	bentlee_contgt = XENON, bentz_sl65bs = XENON, astin_dbx = LED, bnw_330i_g20 = LED,
	bentz_sls = XENON, ferrara_599 = XENON, mclaran_12c = XENON, nisun_350z = XENON,
} :: { [string]: Color3 }

-- the lamp colours a car has before Customs: the box car's SpotLight as built, and Customs' own white
local STOCK = { Color3.fromRGB(232, 240, 255), Color3.fromRGB(table.unpack(Config.Customs.Headlights.white)) }

-- (1 Jan 2027, owner: "most of the car headlights look different from real life") a lamp part with the attribute LampLit carries a
-- picture of what shines (EmissiveMask): the bulb and its bowl, or the day strip. The glow takes the lamp's own picture, so the shape
-- stays readable when it is lit, where one white Neon plate lay over it. Strength by beam; tools/cars/HeadLamps35.luau puts them in
local SKIN = { off = 0, drl = 1.5, low = 5, high = 8 }

-- the beam a model shows for the beam its driver has (id: the model's, Cars.modelOf)
function CarLamps.shown(id: string, beam: string): string
	return if beam == "drl" and not CarLamps.DAY_STRIP[id] then "off" else beam
end

-- do the headlamps join in when the owner unlocks the car? The day strips always, a whole lamp (LampLife.WAKE) only in the dark
function CarLamps.greets(id: string): boolean
	return CarLamps.DAY_STRIP[id] == true or (LampLife.WAKE[id] == true and CarLamps.night() > L.AutoOn)
end

-- a model's lamp colour: its real one, unless the player bought a Customs colour (src: the box car's light)
function CarLamps.colourOf(id: string, src: Color3?): Color3
	local tint = CarLamps.TINT[id]
	if tint and src then
		for _, stock in STOCK do
			if math.abs(src.R - stock.R) + math.abs(src.G - stock.G) + math.abs(src.B - stock.B) < 0.01 then
				return tint
			end
		end
		return src
	end
	return tint or src or WHITE
end

function CarLamps.has(id: string?): boolean
	return id ~= nil and CarLamps.CARS[Cars.modelOf(id)] == true
end

function CarLamps.hasModel(model: Model): boolean
	return CarLamps.has(model:GetAttribute("CarId") :: string?)
end

type Lamp = { [string]: BasePart }
type Car = {
	model: Model,
	root: BasePart,
	parts: Lamp,
	skins: { SurfaceAppearance }, -- lamp pictures that shine by themselves (SKIN)
	day: boolean, -- its picture has a real daytime light (attribute LampDay on the part): it shines by day, as DAY_STRIP does
	id: string, -- the model's id (Cars.modelOf): DAY_STRIP and TINT go by it
	beam: string?,
	left: boolean?,
	right: boolean?,
	rev: boolean?,
	lit: boolean?,
	glass: number, -- how see-through the cover is on low beam
	colour: Color3,
	source: Light?, -- the box car's SpotLight: Customs colours it, so its colour is the car's
	spots: { low: { SpotLight }, high: { SpotLight }, haze: { Beam }, glare: { ImageLabel } }?,
	halos: { ImageLabel }?, -- (2026-12-08) the soft bloom in front of each lit headlight
	near: boolean,
	own: boolean,
}

local cars: { [Model]: Car } = setmetatable({}, { __mode = "k" }) :: any
local tried: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

local own: { model: Model?, beam: string, blinker: string, phase: boolean, rev: boolean } =
	{ model = nil, beam = "off", blinker = "", phase = false, rev = false }

local function build(model: Model): Car?
	local root = model.PrimaryPart
	if not root then
		return nil
	end
	local parts: Lamp = {}
	local skins: { SurfaceAppearance } = {}
	local day = false
	local source: Light? = nil
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local src = d:GetAttribute("SrcName")
			if type(src) == "string" and src:sub(1, 7) == "LampFx_" then
				LampLife.add(parts, src:sub(8), d)
			end
			local sa = if d:GetAttribute("LampLit") then d:FindFirstChildOfClass("SurfaceAppearance") else nil
			if sa then
				sa.EmissiveStrength = 0
				table.insert(skins, sa)
				day = day or d:GetAttribute("LampDay") == true
			end
		elseif d:IsA("SpotLight") and d.Name ~= "LampBeam" and d.Name ~= "TailRoadGlow" then -- (24 Dec: the tail lamps' red road light was taken for the headlight: red headlights)
			d.Enabled = false
			source = source or d
		end
	end
	if not (parts.HeadCoreL or parts.HeadGlassL) then
		return nil
	end
	local id = Cars.modelOf(model:GetAttribute("CarId") :: string)
	return {
		model = model,
		root = root,
		parts = parts,
		skins = skins,
		day = day,
		id = id,
		glass = L.Glass[id] or L.LowGlass,
		colour = CarLamps.colourOf(id, if source then source.Color else nil),
		source = source,
		near = false,
		own = false,
	}
end

local function set(c: Car, name: string, transparency: number, colour: Color3?)
	for _, side in { "L", "R" } do
		local p = c.parts[name .. side]
		if p then
			LampLife.paint(c, name .. side, p, transparency, colour)
		end
	end
end

-- (24 Dec) people and lamp posts in the beams burned out to pure white: from lamp height a beam only grazes the road, so it
-- needed 9 (18 where both meet), and anything standing up got all of it. From BEAM_UP studs higher and turned further down
-- the road is as bright with 1.4 (same road in the test pictures, faces and clothes stay readable)
local BEAM_UP = 9
local BEAM = { low = { tilt = -30, b = 1.4 }, high = { tilt = -20, b = 2 }, reach = { up = 11, tilt = -14, b = 1.5 } }

-- the real lights: made the first time a car needs them
local function makeSpots(c: Car)
	local spots = { low = {}, high = {}, haze = {}, glare = {} }
	c.spots = spots
	local root = c.root
	local function spot(at: Attachment, range: number, angle: number, brightness: number): SpotLight
		local s = Instance.new("SpotLight")
		s.Name = "LampBeam"
		s.Face = Enum.NormalId.Front
		s.Range = range
		s.Angle = angle
		s.Brightness = brightness
		s.Color = c.colour
		s.Shadows = false
		s.Enabled = false
		s.Parent = at
		return s
	end
	for _, side in { "L", "R" } do
		local lamp = c.parts["HeadGlass" .. side] or c.parts["HeadCore" .. side]
		local pos = root.CFrame:PointToObjectSpace(lamp.Position)
		local x = pos.X
		-- (from just ahead of the nose, level with the lamp: from the lamp itself it lights the bonnet)
		local length = (c.model:GetAttribute("Length") :: number?) or math.abs(pos.Z * 2)
		local origin = Vector3.new(x, pos.Y - 0.2, -(length / 2 + L.NoseGap))
		local function aim(name: string, tilt: number, out: number): Attachment
			local at = Instance.new("Attachment")
			at.Name = name
			at.CFrame = CFrame.new(origin + Vector3.new(0, BEAM_UP, 0)) * CFrame.Angles(0, -math.rad(out) * math.sign(x), 0) * CFrame.Angles(math.rad(tilt), 0, 0)
			at.Parent = root
			return at
		end
		table.insert(spots.low, spot(aim("LampLow", BEAM.low.tilt, L.LowOut), L.LowRange, L.LowAngle, BEAM.low.b))
		table.insert(spots.high, spot(aim("LampHigh", BEAM.high.tilt, L.HighOut), L.HighRange, L.HighAngle, BEAM.high.b))
		-- the soft cone in rain and mist
		local a0 = Instance.new("Attachment")
		a0.Name = "LampHaze"
		a0.Position = pos
		a0.Parent = root
		local a1 = Instance.new("Attachment")
		a1.Name = "LampHazeEnd"
		a1.Position = pos + Vector3.new(x * 0.4, -1.2, -L.HazeLength)
		a1.Parent = root
		local b = Instance.new("Beam")
		b.Name = "LampBeam"
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Texture = L.HazeTexture
		b.TextureMode = Enum.TextureMode.Stretch
		b.FaceCamera = true
		b.LightEmission = 1
		b.LightInfluence = 0
		b.Width0 = 1
		b.Width1 = L.HazeWidth
		b.Segments = 2
		b.Color = ColorSequence.new(c.colour)
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.4, 0.92), NumberSequenceKeypoint.new(1, 1) })
		b.Enabled = false
		b.Parent = root
		table.insert(spots.haze, b)
		-- the glare from a car facing you
		if not c.own then
			local g = Instance.new("BillboardGui")
			g.Name = "LampGlare"
			g.Adornee = a0
			g.Size = UDim2.fromOffset(L.GlareSize, L.GlareSize)
			g.LightInfluence = 0
			g.MaxDistance = L.GlareDistance
			g.Parent = a0
			local i = Instance.new("ImageLabel")
			i.BackgroundTransparency = 1
			i.Size = UDim2.fromScale(1, 1)
			i.Image = L.GlareImage
			i.ImageTransparency = 1
			i.ImageColor3 = c.colour
			i.Parent = g
			table.insert(spots.glare, i)
		end
	end
	-- high beam's reach: a SpotLight's range ends at 60 studs
	local reach = Instance.new("Attachment")
	reach.Name = "LampReach"
	reach.CFrame = CFrame.new(0, BEAM.reach.up, -L.ReachAhead) * CFrame.Angles(math.rad(BEAM.reach.tilt), 0, 0)
	reach.Parent = root
	table.insert(spots.high, spot(reach, L.ReachRange, L.ReachAngle, BEAM.reach.b))
end

local function hazy(): boolean
	local h = Lighting.ClockTime
	return CarLamps.wet > 0.3 or (LookFx.state.Fog == "Thick" and h > 4.5 and h < 9)
end

local function colourNow(c: Car): Color3
	local src = c.source
	if src and src.Parent then
		c.colour = CarLamps.colourOf(c.id, src.Color)
	end
	return c.colour
end

-- (owner, 2026-12-08: "the headlights looks so bad", the glow on the car) the lit lamp used to be the whole cover as one flat
-- white Neon slab (a sticker, its cut edge showing). Now the cover stays nearly clear, the inner lamp glows a little
-- softer, and a soft bloom (the street lamps' glow picture) lies over each headlight: from the front it reads as a real lit
-- lamp, from the side it thins out, from behind it can't be seen (haloFacing)
-- (27 Dec: it was a flat plate in front of the lamp, and the bonnet and the lens cut through it with a hard black edge. Now
-- it faces you and lies HaloAhead studs nearer to you than the lamp)
local function makeHalos(c: Car)
	local halos = {}
	c.halos = halos
	for _, side in { "L", "R" } do
		local ref = (if #c.skins > 0 then c.parts["HeadLow" .. side] else nil) or c.parts["HeadGlass" .. side] or c.parts["HeadCore" .. side]
		if ref then
			local s = ref.Size
			local d = math.clamp(math.max(s.X, s.Y, s.Z) * L.HaloScale, L.HaloMin, L.HaloMax)
			local g = Instance.new("BillboardGui")
			g.Name = "LampHalo"
			g.Adornee = ref
			g.Size = UDim2.fromScale(d, d) -- (studs)
			g.LightInfluence = 0
			g.Brightness = L.HaloBrightness
			g.MaxDistance = L.HaloDistance
			g.Enabled = false
			local i = Instance.new("ImageLabel")
			i.BackgroundTransparency = 1
			i.Size = UDim2.fromScale(1, 1)
			i.Image = L.HaloImage
			i.ImageTransparency = 1
			i.Parent = g
			-- (27 Dec, three judges: "a white glow laid over the picture, no burnt-out core") the lamp's own hot spot
			local core = i:Clone()
			core.Name = "Core"
			core.AnchorPoint, core.Position, core.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.34, 0.34)
			core.Parent = i
			g.Parent = ref
			table.insert(halos, i)
		end
	end
end

local function applyBeam(c: Car, beam: string)
	beam = LampLife.popBeam(c, if c.day then beam else CarLamps.shown(c.id, beam))
	if c.beam == beam then
		return
	end
	c.beam = beam
	local colour = colourNow(c)
	-- (a model with no separate inner lamp: its cover is the lamp, so it glows more)
	-- (owner, 2026-12-24: "lights are glitching") the inner lamp is opaque and only darker when dim, and a cover that has an
	-- inner lamp behind it stays off: two see-through skins in front of each other swap order as the camera moves
	local coverOnly = c.parts.HeadCoreL == nil and #c.skins == 0
	for _, sa in c.skins do
		sa.EmissiveStrength = SKIN[beam] or 0
		sa.EmissiveTint = colour
	end
	local function core(lit: number)
		set(c, "HeadCore", 0, Color3.new(colour.R * lit, colour.G * lit, colour.B * lit))
	end
	if beam == "off" then
		set(c, "HeadCore", 1)
		set(c, "HeadGlass", 1)
	elseif beam == "drl" then
		core(L.DrlCoreLit)
		set(c, "HeadGlass", if coverOnly then L.DrlGlass else 1, colour)
	elseif beam == "low" then
		core(L.LowCoreLit)
		set(c, "HeadGlass", if coverOnly then L.CoverOnlyGlass else 1, colour)
	else
		core(1)
		set(c, "HeadGlass", if coverOnly then L.CoverOnlyGlass * L.HighGlass else 1, colour)
	end
	local lit = beam == "low" or beam == "high"
	-- (28 Dec) LampFx_HeadLow: the low beam's own lens on a car whose HeadCore is only the day strip (G63, CLS): dark by day
	local k = if beam == "high" then 1 else L.LowCoreLit
	set(c, "HeadLow", if lit then 0 else 1, Color3.new(colour.R * k, colour.G * k, colour.B * k))
	if lit and not c.halos then
		makeHalos(c)
	end
	local halos: { ImageLabel } = c.halos or {}
	for _, i in halos do
		i.ImageColor3 = colour
		local g = i.Parent :: BillboardGui
		g.Enabled = lit
	end
	-- (tail and brake lamps, yours and other players': Driving, 2026-11-21)
end

local function applyTurn(c: Car, left: boolean, right: boolean)
	if c.left == left and c.right == right then
		return
	end
	c.left, c.right = left, right
	for side, on in { L = left, R = right } do
		for _, name in { "TurnF", "TurnR", "MirrorTurn" } do
			LampLife.turn(c, name .. side, on, AMBER)
		end
	end
end

local function applyRev(c: Car, on: boolean)
	if c.rev ~= on then
		c.rev = on
		set(c, "Rev", if on then 0 else 1, WHITE)
	end
end

-- the bloom is as strong as the lamp points at you: full from the front, a breath of it from the side, none from behind
local function haloFacing(c: Car, cam: Vector3)
	local to = cam - c.root.Position
	local facing = if to.Magnitude > 1 then c.root.CFrame.LookVector:Dot(to.Unit) else 0
	local strength = math.clamp((facing - 0.05) / 0.6, 0, 1) * (1 - (if c.beam == "high" then L.HaloHigh else L.HaloLow))
	for _, i in c.halos or {} do
		-- (28 Dec) nearer along the line from the lamp to your eye: straight ahead of the camera it slid half a metre off the lamp
		local g = i.Parent :: BillboardGui
		local lamp = (g.Adornee :: BasePart).Position
		g.StudsOffsetWorldSpace = (cam - lamp) * math.min(L.HaloAhead / math.max((cam - lamp).Magnitude, 0.1), 0.3)
		i.ImageTransparency = 1 - strength * 0.6
		;(i :: any).Core.ImageTransparency = 1 - math.min(1, strength * 1.5)
	end
end

local function lightsFor(c: Car, cam: Vector3)
	local beam = c.beam
	if c.halos and (beam == "low" or beam == "high") then
		haloFacing(c, cam)
	end
	local on = c.near and (beam == "low" or beam == "high")
	if on and not c.spots then
		makeSpots(c)
	end
	local spots = c.spots
	if not spots then
		return
	end
	local shadows = c.own and WorldFx.qualityScale() >= L.ShadowQuality
	local colour = colourNow(c)
	for _, s in spots.low do
		s.Enabled = on and beam == "low"
		s.Shadows = shadows
		s.Color = colour
	end
	for _, s in spots.high do
		s.Enabled = on and beam == "high"
		s.Color = colour
	end
	local haze = on and WorldFx.qualityScale() > 0.6 and hazy()
	for _, b in spots.haze do
		b.Enabled = haze
	end
	if #spots.glare > 0 then
		local toCam = cam - c.root.Position
		local facing = if toCam.Magnitude > 1 then c.root.CFrame.LookVector:Dot(toCam.Unit) else 0
		local strength = if on and facing > 0.55 then (facing - 0.55) / 0.45 else 0
		strength *= if beam == "high" then 0.85 else 0.45
		for _, i in spots.glare do
			i.ImageTransparency = 1 - strength
		end
	end
end

local folder: Instance? = nil
local tick12, tick2 = 0, 0

local function refreshNear(cam: Vector3)
	local list: { { c: Car, d: number } } = {}
	for model, c in cars do
		if model.Parent then
			local beam = c.beam
			if not c.own and (beam == "low" or beam == "high") then
				local to = c.root.Position - cam
				-- (behind the camera: its light can't be seen)
				local ahead = workspace.CurrentCamera ~= nil and workspace.CurrentCamera.CFrame.LookVector:Dot(to) > -30
				if ahead and to.Magnitude < L.NearDistance then
					table.insert(list, { c = c, d = to.Magnitude })
				end
			end
			c.near = c.own
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	local q = WorldFx.qualityScale()
	local n = if q <= 0.6 then 0 elseif q < 1 then L.NearCars // 2 elseif q > 1.1 then L.NearCars * 2 else L.NearCars
	for i = 1, math.min(n, #list) do
		list[i].c.near = true
	end
end

local function step(dt: number)
	tick12 += dt
	if tick12 < 1 / 12 then
		return
	end
	tick12 = 0
	folder = folder or workspace:FindFirstChild("PlayerCars")
	if not folder then
		return
	end
	local now = os.clock()
	local phase = (now % 0.8) < 0.4
	local cam = if workspace.CurrentCamera then workspace.CurrentCamera.CFrame.Position else Vector3.zero
	for _, model in (folder :: Instance):GetChildren() do
		if model:IsA("Model") and CarLamps.hasModel(model) then
			local c = cars[model]
			if not c and now - (tried[model] or 0) > 1 then
				tried[model] = now
				c = build(model) :: any
				if c then
					cars[model] = c
					set(c, "TurnF", 1, AMBER)
					set(c, "TurnR", 1, AMBER)
					set(c, "Rev", 1, WHITE)
				end
			end
			if c then
				local mine = model == own.model
				if c.own ~= mine then
					-- (owner, 2026-11-21: headlights and taillights without bugs, like the real cars): the driver got in or out, so every lamp is set afresh
					c.own = mine
					c.beam, c.left, c.right, c.rev = nil, nil, nil, nil
				end
				if mine then
					applyBeam(c, own.beam)
					local b = own.blinker
					applyTurn(c, own.phase and (b == "L" or b == "H"), own.phase and (b == "R" or b == "H"))
					applyRev(c, own.rev)
				elseif not LampLife.show(c, 1 / 12, colourNow(c):Lerp(Color3.new(), 1 - L.DrlCoreLit), CarLamps.greets(c.id)) then
					local b = (model:GetAttribute("Blinker") :: string?) or ""
					applyBeam(c, (model:GetAttribute("Beam") :: string?) or "off")
					applyTurn(c, phase and (b == "L" or b == "H"), phase and (b == "R" or b == "H"))
					applyRev(c, model:GetAttribute("Rev") == true) -- (other players see reverse lamps, 2026-11-21)
				end
			end
		end
	end
	tick2 += 1
	if tick2 >= 6 then
		tick2 = 0
		refreshNear(cam)
	end
	for model, c in cars do
		if model.Parent then
			if c.own then
				c.near = true
			end
			lightsFor(c, cam)
			LampLife.step(c, cam, c.near, CarLamps.night(), CarLamps.wet)
		end
	end
end

---------------------------------------------------------------------
-- the driver: Auto / Low / High / Off, hold or double-tap to flash
---------------------------------------------------------------------
CarLamps.mode = "auto"
local ORDER = { auto = "low", low = "high", high = "off", off = "auto" }
local pressedAt: number? = nil
local flashUntil = 0
local lastTap = 0
local lastMode = "auto"
local dusk = false

-- how much of the night it is, as DayCycle.night (DayCycle needs Weather, which needs Driving, so not
-- from here: Lighting.ClockTime is what DayCycle set)
local function nightNow(): number
	local h = Lighting.ClockTime
	local function ramp(a: number, b: number): number
		local t = math.clamp((h - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	return if h < 12 then 1 - ramp(5.6, 7.6) else ramp(17.8, 19.9)
end
CarLamps.night = nightNow -- (2026-11-26) Driving's tail glow on the road

function CarLamps.reset()
	CarLamps.mode = "auto"
	pressedAt = nil
	flashUntil = 0
end

function CarLamps.press()
	pressedAt = os.clock()
end

-- a release: the new mode if it changed
function CarLamps.release(): string?
	local at = pressedAt
	pressedAt = nil
	if not at then
		return nil
	end
	local now = os.clock()
	if now - at >= L.HoldFlash then
		return nil
	end
	if now - lastTap < L.DoubleTap then
		-- the second tap: the first one's change is taken back, and it flashes
		lastTap = 0
		CarLamps.mode = lastMode
		flashUntil = now + L.FlashTime
		return CarLamps.mode
	end
	lastTap = now
	lastMode = CarLamps.mode
	CarLamps.mode = ORDER[CarLamps.mode]
	return CarLamps.mode
end

function CarLamps.beamFor(engineOn: boolean, inTunnel: boolean): string
	if not engineOn then
		return "off"
	end
	local now = os.clock()
	if now < flashUntil or (pressedAt ~= nil and now - pressedAt >= L.HoldFlash) then
		return "high"
	end
	local mode = CarLamps.mode
	if mode == "off" then
		return "off"
	elseif mode == "low" or mode == "high" then
		return mode
	end
	local night = nightNow()
	if night > L.AutoOn then
		dusk = true
	elseif night < L.AutoOff then
		dusk = false
	end
	return if dusk or inTunnel then "low" else "drl"
end

-- every frame from Driving: the player's car
function CarLamps.drive(model: Model?, beam: string, blinker: string, phase: boolean, rev: boolean)
	own.model = model
	own.beam = beam
	own.blinker = blinker
	own.phase = phase
	own.rev = rev
end

RunService.Heartbeat:Connect(step)

return CarLamps
