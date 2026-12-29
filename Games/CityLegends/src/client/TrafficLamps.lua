--[[
	TrafficLamps (29 Dec 2026, owner: "Ok sure traffic cars can have lights if it makes night look more real"; before that
	none, 2 Nov). Third version (owner on the first: "The lights are so bad": it hung in front of the nose, was a streak from
	the side and painted red patches on the road). Real night photos: the lens shines, hardly any halo, no colour on dry road.
	  * our own four cars (most of the traffic): their lenses shine in the shared picture itself (SurfaceAppearance "NightLamps"
	    on the Detail mesh, mask tools/traffic_cars/lamp_mask.py): exact shape from every side, no parts, no extra draws
	  * the others: one small round light on each lens, at the depth measured on that car
	  * over a head lamp: a soft glare, strong only when it points at you. Brakes: a brighter red
	No real light, nothing on the road. Parked cars never get any. Numbers: LOOK. Places: AT, OTHERS (how: the note
	"City Legends/2026-12-29 Lights at night.md").
]]
local Lighting = game:GetService("Lighting")
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any

local TrafficLamps = {}

local LOOK = {
	Disc = "rbxassetid://107241777854453", -- a lens: a disc with a thin rim (tools/traffic_lamps_art.py)
	Glare = "rbxassetid://140034993581442", -- a bright point that dies off softly (same tool)
	Dusk = 18.3, Dawn = 6.3, -- o'clock: the drivers switch on and off (the sun's own time: DayCycle can't be asked, it needs Driving, which needs Traffic)
	Far = 420, FarLow = 220, -- studs from the camera
	Cars = 24, CarsLow = 9,
	Lens = 5, -- how strong the four cars' own lenses shine
	Glare0 = 0.9, Glare1 = 3.4, -- studs: the glare from the side, and pointing at you
	HeadDisc = 0.8, TailDisc = 0.62, -- studs: the lens of the other cars
	Lift = 0.12, -- studs towards the camera, so the lens doesn't cut it
	White = Color3.fromRGB(255, 247, 232),
	Red = Color3.fromRGB(196, 16, 10),
	Brake = Color3.fromRGB(255, 44, 30),
}
TrafficLamps.LOOK = LOOK

-- our four: the low beam's reflector and the red lens, studs from the car's middle (x out, y up, z front / back)
local AT: { [string]: { number } } = {
	probox = { 1.47, -0.55, 5.98, 2.16, 0.19, 5.85 },
	hiace = { 1.76, -0.89, 6.92, 2.5, -0.18, 6.9 },
	carry = { 1.54, -0.76, 4.8, 1.8, -1.23, 4.96 },
	ybs = { 2.25, -1.84, 16.22, 3.33, -0.87, 16.2 },
}
-- the others: shares of the car's width, height and length from the middle
local OTHERS: { [string]: { number } } = {
	suzaki_swift = { 0.341, -0.032, 0.43, 0.341, 0.061, 0.46 },
	toyoka_belta = { 0.268, -0.047, 0.44, 0.299, 0.034, 0.465 },
	toyoka_camri = { 0.296, -0.023, 0.44, 0.285, 0.106, 0.465 },
	toyoka_crown = { 0.301, -0.012, 0.44, 0.288, 0.081, 0.465 },
	toyoka_chaser = { 0.262, -0.04, 0.456, 0.3, 0.066, 0.477 },
	toyoka_alfard = { 0.309, 0.029, 0.45, 0.38, 0.05, 0.47 },
	toyoka_lc200 = { 0.326, 0.025, 0.44, 0.302, 0.091, 0.465 },
	byt_seal = { 0.277, -0.032, 0.43, 0.299, 0.118, 0.465 },
	toyoka_lc300 = { 0.339, 0.044, 0.44, 0.27, 0.121, 0.475 },
	lexis_lx700 = { 0.285, 0.055, 0.44, 0.308, 0.111, 0.48 },
	bugotti_chiron = { 0.32, 0, 0.42, 0.34, 0.075, 0.432 },
	nisun_gtr = { 0.352, 0.037, 0.397, 0.297, 0.131, 0.456 },
	nisun_r34 = { 0.3, -0.03, 0.444, 0.3, 0.12, 0.469 },
	ferrara_599 = { 0.334, 0, 0.407, 0.316, 0.163, 0.447 },
	ferrara_california = { 0.33, 0.03, 0.399, 0.295, 0.189, 0.461 },
	lambrini_huracan = { 0.29, -0.006, 0.384, 0.279, 0.157, 0.453 },
	lambrini_lp570 = { 0.314, 0.013, 0.386, 0.268, 0.182, 0.457 },
}

type Lamp = { gui: BillboardGui, disc: ImageLabel?, glare: ImageLabel, head: boolean, size: number? }
type Set = { root: BasePart, lamps: { Lamp }, lens: { any }, own: boolean, on: boolean, lit: boolean?, brake: boolean? }

local function picture(gui: BillboardGui, image: string): ImageLabel
	local p = Instance.new("ImageLabel")
	p.BackgroundTransparency = 1
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Position = UDim2.fromScale(0.5, 0.5)
	p.Size = UDim2.fromScale(1, 1)
	p.Image = image
	p.Parent = gui
	return p
end

function TrafficLamps.make(model: Model): Set?
	local root = model.PrimaryPart
	local id = model:GetAttribute("TrafficId") :: any
	local own, row = true, AT[id]
	local X, Y, Z = 1, 1, 1
	if not row then
		own, row = false, OTHERS[id]
		X, Y, Z = model:GetAttribute("Width") :: any, model:GetAttribute("Height") :: any, model:GetAttribute("Length") :: any
	end
	if not (root and row and X and Y and Z) then
		return nil
	end
	local set: Set = { root = root, lamps = {}, lens = {}, own = own, on = false }
	for _, d in model:GetDescendants() do
		if d:IsA("SurfaceAppearance") and d.Name == "NightLamps" then
			table.insert(set.lens, d)
		end
	end
	-- (the root looks along -Z, its middle is the box's middle)
	for i = 1, 4 do
		local head = i <= 2
		local side = if i % 2 == 0 then 1 else -1
		local at = Instance.new("Attachment")
		at.Name = if head then "LampHead" else "LampTail"
		at.Position = if head then Vector3.new(row[1] * X * side, row[2] * Y, -row[3] * Z) else Vector3.new(row[4] * X * side, row[5] * Y, row[6] * Z)
		local g = Instance.new("BillboardGui")
		g.Name = at.Name
		g.Adornee = at
		g.StudsOffset = Vector3.new(0, 0, LOOK.Lift)
		g.LightInfluence = 0
		g.Brightness = 1.5
		g.ResetOnSpawn = false
		g.Enabled = false
		local disc = if own then nil else picture(g, LOOK.Disc)
		local glare = picture(g, LOOK.Glare)
		g.Parent = at
		at.Parent = root
		set.lamps[i] = { gui = g, disc = disc, glare = glare, head = head }
	end
	return set
end

local function light(set: Set, lit: boolean)
	if set.lit ~= lit then
		set.lit = lit
		for _, sa in set.lens do
			sa.EmissiveStrength = if lit then LOOK.Lens else 0
		end
	end
end

local function show(set: Set, on: boolean, eye: Vector3, brake: boolean)
	set.on = on
	if not on then
		for _, l in set.lamps do
			l.gui.Enabled = false
		end
		return
	end
	local cf = set.root.CFrame
	for _, l in set.lamps do
		-- (each lamp by its own line to the camera: beside a long bus the middle's would be wrong)
		local at = (l.gui.Adornee :: Attachment).WorldPosition
		local c = cf.LookVector:Dot((eye - at).Unit) * (if l.head then 1 else -1)
		local seen = c > 0.12 and (l.head or l.disc ~= nil or brake)
		l.gui.Enabled = seen
		if seen then
			local fade = math.clamp((c - 0.12) / 0.3, 0, 1)
			local lens = if l.head then LOOK.HeadDisc else LOOK.TailDisc
			local glare = if l.head then LOOK.Glare0 + (LOOK.Glare1 - LOOK.Glare0) * c ^ 6 elseif brake then 1.9 else 1
			glare = math.floor(glare * 10 + 0.5) / 10
			if glare ~= l.size then
				l.size = glare
				l.gui.Size = UDim2.fromScale(glare, glare)
				if l.disc then
					-- (the disc is 0.42 of its picture)
					local s = lens / 0.42 / glare
					l.disc.Size = UDim2.fromScale(s, s)
				end
			end
			local colour = if l.head then LOOK.White elseif brake then LOOK.Brake else LOOK.Red
			l.glare.ImageColor3 = colour
			l.glare.ImageTransparency = 1 - fade * (if l.head then 0.35 + 0.6 * c * c elseif brake then 0.75 else 0.3)
			if l.disc then
				l.disc.ImageColor3, l.disc.ImageTransparency = colour, 1 - fade
			end
		end
	end
end

local wait_, near = 0, {} :: { any }
-- cars = Traffic.cars (camDist, braking, lamps)
function TrafficLamps.step(cars: { any }, dt: number)
	wait_ -= dt
	if wait_ > 0 then
		return
	end
	wait_ = 0.1
	local hour = Lighting.ClockTime
	local dark = hour > LOOK.Dusk or hour < LOOK.Dawn
	local far, most = if LowEnd.on then LOOK.FarLow else LOOK.Far, if LowEnd.on then LOOK.CarsLow else LOOK.Cars
	local eye = workspace.CurrentCamera.CFrame.Position
	table.clear(near)
	for _, npc in cars do
		local set: Set? = npc.lamps
		if set then
			light(set, dark)
		end
		if set and dark and (npc.camDist or 0) < far then
			table.insert(near, npc)
		elseif set and set.on then
			show(set, false, eye, false)
		end
	end
	if #near > most then
		table.sort(near, function(a, b)
			return (a.camDist or 0) < (b.camDist or 0)
		end)
	end
	for i, npc in near do
		if i <= most then
			show(npc.lamps, true, eye, npc.braking == true)
		elseif npc.lamps.on then
			show(npc.lamps, false, eye, false)
		end
	end
end

return TrafficLamps
