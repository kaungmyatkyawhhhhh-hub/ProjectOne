-- NKWorld.Models: every moving model, built from primitives. Front of a rig is -Z, y = 0 is the ground.
-- A rig is a flat list of anchored parts; pose() writes part CFrames into a batch for BulkMoveTo.
-- Real sizes next to a 5-stud player: Hunters 5.5 to 7 (without hats), Gloop 4, Zip 3.5, Chonk 7, boss 21.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("NK"):WaitForChild("Config"))

local Models = {}
Models.HIDE = CFrame.new(0, -200, 0)

local rgb, V3, CF, ANG, rad = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles, math.rad
local WHITE, ICE, GOLD, INK = rgb(255, 255, 255), rgb(70, 170, 255), rgb(255, 204, 64), rgb(24, 18, 34)
local CREAM, HIT, STEEL = rgb(255, 232, 186), rgb(255, 246, 220), rgb(112, 122, 150)
local UP = ANG(0, 0, rad(90)) -- cylinder standing up
local FWD = ANG(0, rad(90), 0) -- cylinder along Z
local MESH = { Egg = Enum.MeshType.Sphere, Head = Enum.MeshType.Head }
local SHAPE = { Orb = Enum.PartType.Ball, Cyl = Enum.PartType.Cylinder, Wedge = Enum.PartType.Wedge }

-- shape: "Box" | "Egg" (ellipsoid) | "Head" (upright rounded drum, always round: X = Z) | "Orb" (round, may glow) | "Cyl" | "Wedge"
-- opt: g group, neon, t transparency, shadow, sq squashes, core, keep = never tinted by a hit (eyes, teeth)
local function add(rig: any, shape: string, size: Vector3, cf: CFrame, color: Color3, opt: any?)
	opt = opt or {}
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = if opt.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.CastShadow = opt.shadow == true
	p.Size, p.Color = size, color
	p.Transparency = opt.t or 0
	if MESH[shape] then
		local m = Instance.new("SpecialMesh")
		m.MeshType = MESH[shape]
		m.Parent = p
	elseif SHAPE[shape] then
		p.Shape = SHAPE[shape]
	end
	p.CFrame = Models.HIDE
	p.Parent = rig.model
	table.insert(rig.parts, p)
	table.insert(rig.offs, cf)
	table.insert(rig.sizes, size)
	table.insert(rig.colors, color)
	table.insert(rig.groups, opt.g or "")
	table.insert(rig.neon, opt.neon == true)
	table.insert(rig.squash, opt.sq == true)
	table.insert(rig.keep, opt.keep == true)
	if opt.core then
		rig.core, rig.coreColor = p, color
	end
	return p
end

-- a square bar from a to b
local function bar(rig: any, a: Vector3, b: Vector3, w: number, color: Color3, opt: any?, at: CFrame?)
	local d = b - a
	local up = if math.abs(d.Unit.Y) > 0.95 then V3(0, 0, 1) else V3(0, 1, 0)
	local cf = CFrame.lookAt((a + b) / 2, b, up)
	return add(rig, "Box", V3(w, w, d.Magnitude), if at then at * cf else cf, color, opt)
end

local builders: { [string]: (any, number) -> () } = {}

------------------------------------------------------------------ MONSTERS (at most 9 parts each)

-- a drip of bubblegum with odd eyes and its tongue out
function builders.Gloop(r)
	local c, dark = rgb(255, 104, 178), rgb(206, 48, 136)
	add(r, "Egg", V3(3.9, 3.7, 3.7), CF(0, 1.95, 0), c, { sq = true })
	add(r, "Egg", V3(4.15, 1.9, 3.95), CF(0, 0.9, 0.05), dark, { sq = true })
	add(r, "Egg", V3(1.05, 2.5, 1.05), CF(0.6, 4.2, 0.35) * ANG(rad(-18), 0, rad(-38)), c, { g = "tip", core = true })
	add(r, "Egg", V3(1.7, 1.9, 0.9), CF(-0.75, 2.6, -1.5), WHITE, { g = "eyes", keep = true })
	add(r, "Egg", V3(1.25, 1.4, 0.8), CF(0.8, 2.45, -1.55), WHITE, { g = "eyes", keep = true })
	add(r, "Egg", V3(0.75, 0.95, 0.4), CF(-0.6, 2.5, -1.86), INK, { g = "eyes", keep = true })
	add(r, "Egg", V3(0.6, 0.75, 0.4), CF(0.7, 2.4, -1.84), INK, { g = "eyes", keep = true })
	add(r, "Egg", V3(1.6, 0.75, 0.6), CF(0.05, 1.35, -1.68), rgb(92, 14, 62), { keep = true })
	add(r, "Egg", V3(0.8, 0.95, 0.5), CF(0.25, 1.0, -1.95) * ANG(rad(-20), 0, rad(8)), rgb(255, 176, 214))
	r.height = 4.8
	r.joints = { tip = V3(0, 3.1, 0.3), eyes = V3(0, 2.5, -1) }
end

-- one-eyed comet in running shoes
function builders.Zip(r)
	local c = rgb(255, 222, 60)
	add(r, "Egg", V3(2.7, 2.5, 3.1), CF(0, 2.3, 0), c, { sq = true })
	add(r, "Egg", V3(1.9, 1.7, 2.3), CF(0, 2.5, 1.6), rgb(255, 160, 40), { g = "t1", core = true })
	add(r, "Egg", V3(1.1, 1, 2.2), CF(0, 2.7, 3.1), rgb(255, 104, 48), { neon = true, g = "t2" })
	add(r, "Egg", V3(1.9, 1.9, 0.9), CF(0, 2.6, -1.25), WHITE, { keep = true })
	add(r, "Egg", V3(0.9, 1.05, 0.4), CF(0, 2.55, -1.6), INK, { keep = true })
	add(r, "Box", V3(1.9, 0.38, 0.6), CF(0.05, 3.5, -1.3) * ANG(rad(20), 0, rad(-12)), rgb(150, 74, 20), { keep = true })
	add(r, "Egg", V3(1.1, 0.5, 0.5), CF(0, 1.45, -1.25), rgb(110, 30, 30), { keep = true })
	add(r, "Egg", V3(1, 1.1, 1.8), CF(-0.75, 0.55, -0.2), rgb(236, 60, 70), { g = "footL" })
	add(r, "Egg", V3(1, 1.1, 1.8), CF(0.75, 0.55, -0.2), rgb(236, 60, 70), { g = "footR" })
	r.height = 4.2
	r.joints = { footL = V3(-0.75, 1.5, 0), footR = V3(0.75, 1.5, 0) }
end

-- a walking marshmallow block with one grumpy eyebrow and one tooth
function builders.Chonk(r)
	local c, light = rgb(142, 92, 236), rgb(200, 168, 255)
	add(r, "Head", V3(7, 6, 7), CF(0, 3.1, 0), c, { sq = true })
	add(r, "Egg", V3(5.2, 3.4, 2.4), CF(0, 1.9, -2.7), light, { core = true })
	add(r, "Egg", V3(1.5, 2.6, 1.5), CF(-2.5, 6.5, 0.3) * ANG(0, 0, rad(28)), CREAM, { g = "horns" })
	add(r, "Egg", V3(1.5, 2.6, 1.5), CF(2.5, 6.5, 0.3) * ANG(0, 0, rad(-28)), CREAM, { g = "horns" })
	add(r, "Egg", V3(4.4, 2.1, 1.2), CF(0, 4.25, -3.2), WHITE, { keep = true })
	add(r, "Egg", V3(0.95, 1.2, 0.5), CF(-0.75, 4.15, -3.72), INK, { keep = true })
	add(r, "Egg", V3(0.95, 1.2, 0.5), CF(0.75, 4.15, -3.72), INK, { keep = true })
	add(r, "Box", V3(4.8, 0.75, 1), CF(0, 5.2, -3.35) * ANG(rad(8), 0, rad(-7)), rgb(70, 34, 140), { g = "brow", keep = true })
	add(r, "Box", V3(1, 1.1, 0.4), CF(0.7, 2.7, -3.85) * ANG(0, 0, rad(6)), WHITE, { keep = true })
	r.height = 7.8
	r.joints = { brow = V3(0, 5.2, -3.3), horns = V3(0, 5.5, 0) }
end

-- "The Do-Not-Disturber": the motel guest nobody dares to wake. A big soft mint sleepyhead with the room's lampshade for a hat,
-- coral slippers, and the door hanger still in his hand. Droopy-eyed and buck-toothed: more grumpy than evil. 40 parts.
function builders.Boss(r)
	local fur, deep, pale = rgb(78, 214, 170), rgb(30, 140, 118), rgb(170, 246, 212)
	local coral, shade = rgb(255, 92, 78), rgb(255, 214, 122)
	add(r, "Egg", V3(9.8, 9.5, 7.6), CF(0, 8.6, 0.2), fur, { sq = true, shadow = true })
	add(r, "Egg", V3(11.4, 7, 8.8), CF(0, 4.8, 0.2), deep, { shadow = true })
	add(r, "Egg", V3(7.6, 7.6, 3), CF(0, 6.4, -3.3), CREAM, { core = true })
	-- head
	add(r, "Egg", V3(8, 6.2, 6.4), CF(0, 13.2, -1.5), fur, { g = "head", shadow = true })
	add(r, "Egg", V3(6, 3.2, 2.6), CF(0, 11.8, -4), CREAM, { g = "head" })
	add(r, "Egg", V3(4, 1.7, 1), CF(0, 11, -4.95), rgb(110, 26, 52), { g = "head", keep = true })
	add(r, "Box", V3(1.15, 1.45, 0.5), CF(-0.64, 11.25, -5.45) * ANG(0, 0, rad(4)), WHITE, { g = "head", keep = true })
	add(r, "Box", V3(1.15, 1.15, 0.5), CF(0.64, 11.4, -5.45) * ANG(0, 0, rad(-5)), WHITE, { g = "head", keep = true })
	add(r, "Egg", V3(1.9, 1.3, 1.3), CF(0, 12.8, -5.35), coral, { g = "head" })
	add(r, "Egg", V3(2.9, 2.9, 1.7), CF(-1.75, 14.2, -4.15), WHITE, { g = "head", keep = true })
	add(r, "Egg", V3(2.3, 2.3, 1.6), CF(1.7, 14.05, -4.25), WHITE, { g = "head", keep = true })
	add(r, "Egg", V3(1.1, 1.3, 0.6), CF(-1.3, 14, -4.95), INK, { g = "head", keep = true })
	add(r, "Egg", V3(0.95, 1.1, 0.6), CF(1.3, 13.9, -4.98), INK, { g = "head", keep = true })
	add(r, "Box", V3(3.3, 0.9, 1.1), CF(-1.95, 15.75, -4.75) * ANG(rad(10), 0, rad(-14)), deep, { g = "brow" })
	add(r, "Box", V3(2.9, 0.9, 1.1), CF(1.85, 15.2, -4.5) * ANG(rad(10), 0, rad(18)), deep, { g = "brow" })
	add(r, "Egg", V3(3.2, 2.2, 2.3), CF(-1.75, 15, -4.15) * ANG(0, 0, rad(-6)), fur, { g = "head" }) -- one eyelid still asleep
	-- cheek tufts
	for _, s in { -1, 1 } do
		add(r, "Wedge", V3(1, 2.6, 2.4), CF(4 * s, 12.2, -1.6) * ANG(0, rad(-90 * s), 0) * ANG(rad(-35), 0, 0), pale, { g = "head" })
	end
	-- the lampshade, pushed back so his face stays free
	local hat = CF(0, 16, 0.6) * ANG(rad(20), 0, rad(-10))
	for i, d in { 10.2, 8.8, 7.2, 5.6 } do
		add(r, "Cyl", V3(if i == 1 then 0.8 else 1.5, d, d), hat * CF(0, ({ -0.3, 0.7, 2.1, 3.5 })[i], 0) * UP, if i == 1 then coral else shade:Lerp(WHITE, (i - 2) * 0.14), { g = "head", shadow = i == 1 })
	end
	-- arms: shoulder over the body, darker forearm, pale paw
	for _, s in { -1, 1 } do
		local g = if s < 0 then "armL" else "armR"
		add(r, "Egg", V3(5, 5.4, 5.2), CF(5 * s, 10.4, 0) * ANG(0, 0, rad(16 * s)), fur, { g = g, shadow = true })
		add(r, "Egg", V3(3.6, 7, 3.8), CF(6.5 * s, 7, -0.4) * ANG(rad(8), 0, rad(8 * s)), deep, { g = g })
		add(r, "Egg", V3(3.8, 3.2, 3.8), CF(6.9 * s, 3.9, -0.9), pale, { g = g })
	end
	add(r, "Egg", V3(1.3, 2.5, 1.5), CF(-7.8, 2.7, -1.6) * ANG(rad(14), 0, rad(-14)), pale, { g = "armL" })
	add(r, "Egg", V3(1.3, 2.5, 1.5), CF(-6.4, 2.5, -2) * ANG(rad(14), 0, rad(6)), pale, { g = "armL" })
	add(r, "Egg", V3(2.4, 1.3, 1.5), CF(7.5, 4.75, -3.3), pale, { g = "armR" })
	-- the door hanger: a tall card with a round top and a hole
	local card = CF(7.9, 4, -2.9) * ANG(rad(-6), rad(-8), rad(-8))
	local plate = add(r, "Box", V3(4.8, 5.4, 0.4), card * CF(0, -0.6, 0), coral, { g = "sign" })
	add(r, "Cyl", V3(0.4, 4.8, 4.8), card * CF(0, 2.1, 0) * FWD, coral, { g = "sign" })
	add(r, "Cyl", V3(0.46, 2.3, 2.3), card * CF(0, 2.6, 0) * FWD, INK, { g = "sign", keep = true })
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0.4
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency, label.TextScaled = UDim2.fromScale(0.9, 0.62), 1, true
	label.Position = UDim2.fromScale(0.05, 0.32)
	label.Font, label.TextColor3, label.Text = Enum.Font.FredokaOne, WHITE, "DO NOT\nDISTURB"
	label.Parent = gui
	gui.Parent = plate
	-- legs and very big slippers with pom-poms
	for _, s in { -1, 1 } do
		local g = if s < 0 then "legL" else "legR"
		add(r, "Egg", V3(4.2, 5, 4.4), CF(2.7 * s, 2.7, 0), deep, { g = g })
		add(r, "Egg", V3(4.8, 2.5, 7.4), CF(2.8 * s, 1.1, -2), coral, { g = g })
		add(r, "Orb", V3(2, 2, 2), CF(2.8 * s, 2.4, -4.3), CREAM, { g = g })
	end
	r.height, r.base = 21, 1.12
	r.fallback = { sign = "armR", brow = "head" }
	r.joints = { head = V3(0, 11, 0), armL = V3(-4.8, 11.5, 0), armR = V3(4.8, 11.5, 0), legL = V3(-2.4, 5, 0), legR = V3(2.4, 5, 0), sign = V3(7.4, 4.8, -3), brow = V3(0, 15.3, -4.4) }
end

------------------------------------------------------------------ HUNTERS: kids on a night camp, with toys

-- shared body, like a minifigure: legs, shoes, square torso, large head and a real face
local function kid(r: any, o: any)
	local w = o.wide or 2
	for _, s in { -1, 1 } do
		add(r, "Box", V3(w * 0.46, 1.2, 1.05), CF(w * 0.25 * s, 1.05, 0), o.pants, { g = "legs" })
		add(r, "Box", V3(w * 0.48, 0.55, 1.45), CF(w * 0.25 * s, 0.28, -0.16), o.shoes, { g = "legs" })
	end
	add(r, "Box", V3(w, 2, 1.2), CF(0, 2.6, 0), o.main)
	local function face(shape: string, size: Vector3, x: number, y: number, z: number, roll: number, color: Color3)
		add(r, shape, size, CF(x, y, z) * ANG(0, rad(-x * 34), rad(roll)), color, { g = "head", keep = true })
	end
	add(r, "Head", V3(2.6, 2.3, 2.6), CF(0, 4.7, 0), o.skin, { g = "head" })
	for _, s in { -1, 1 } do
		face("Egg", V3(0.46, 0.68, 0.24), 0.5 * s, 4.75, -1.2, 0, INK)
		face("Egg", V3(0.17, 0.2, 0.1), 0.5 * s - 0.09, 4.9, -1.33, 0, WHITE)
		face("Box", V3(0.66, 0.17, 0.16), 0.52 * s, 5.27, -1.22, (o.brow or 0) * s + (o.cock or 0), o.hair)
	end
	if o.mouth == "grin" then
		face("Egg", V3(1, 0.52, 0.2), 0, 4.12, -1.24, 0, rgb(110, 30, 44))
		face("Box", V3(0.62, 0.17, 0.12), 0, 4.24, -1.32, 0, WHITE)
	elseif o.mouth == "oh" then
		face("Egg", V3(0.42, 0.5, 0.2), 0, 4.1, -1.26, 0, rgb(110, 30, 44))
	else -- a crooked smile
		face("Box", V3(0.52, 0.15, 0.14), -0.1, 4.12, -1.28, 0, rgb(110, 30, 44))
		face("Box", V3(0.34, 0.15, 0.14), 0.26, 4.2, -1.25, 32, rgb(110, 30, 44))
	end
	r.joints = { head = V3(0, 3.6, 0), armL = V3(-w / 2 - 0.3, 3.3, 0), armR = V3(w / 2 + 0.3, 3.3, 0), legs = V3(0, 1.6, 0) }
end

local function arm(r: any, side: number, w: number, hand: Vector3, sleeve: Color3, skin: Color3, g: string)
	local from = V3((w / 2 + 0.3) * side, 3.35, 0)
	bar(r, from - (hand - from).Unit * 0.25, hand, 0.78, sleeve, { g = g })
	add(r, "Orb", V3(0.85, 0.85, 0.85), CF(hand), skin, { g = g })
end

-- propeller cap and a gumball popper: 1, 2, then 3 trumpets. Level 3 flies on soda bottles.
function builders.Scout(r, lv)
	local c = Config.Hunters.Scout.Color
	local dark, skin, yellow = c:Lerp(INK, 0.45), rgb(255, 208, 164), rgb(255, 222, 70)
	kid(r, { main = c, pants = dark, shoes = CREAM, skin = skin, hair = rgb(110, 62, 34), brow = 5, mouth = "grin" })
	add(r, "Egg", V3(2.9, 2.1, 2.9), CF(0, 5.6, 0.12), c, { g = "head" })
	add(r, "Egg", V3(2.2, 0.32, 1.9), CF(0, 5.6, -1.4) * ANG(rad(-8), 0, 0), yellow, { g = "head" })
	bar(r, V3(0, 6.5, 0.1), V3(0, 7.2, 0.1), 0.26, STEEL, { g = "head" })
	local span = 2.8 + lv * 0.8
	for i = 1, if lv == 3 then 2 else 1 do
		add(r, "Box", V3(span, 0.16, 0.7), CF(0, 7.2, 0.1) * ANG(0, rad(20 + i * 90), 0) * ANG(rad(12), 0, 0), if lv >= 2 then GOLD else yellow, { g = "spin" })
	end
	add(r, "Orb", V3(0.6, 0.6, 0.6), CF(0, 7.3, 0.1), rgb(255, 86, 86), { g = "spin" })
	-- the popper
	local at = CF(1.45, 2.65, -1.7)
	local globe = 1.7 + lv * 0.25
	add(r, "Box", V3(0.75 + lv * 0.3, 0.8, 2), at, if lv == 3 then GOLD else yellow, { g = "gun" })
	add(r, "Orb", V3(globe, globe, globe), at * CF(0.35, 0.3 + globe / 2, 0.15), rgb(196, 246, 255), { g = "gun" })
	for i, col in { rgb(255, 86, 120), rgb(110, 240, 90), rgb(255, 170, 50) } do
		local a = i * 2.1 + 0.6
		add(r, "Orb", V3(0.72, 0.72, 0.72), at * CF(0.35, 0.3 + globe / 2, 0.15) * CF(V3(math.cos(a) * 0.7, math.sin(a) * 0.7, -0.75).Unit * (globe / 2 - 0.2)), col, { g = "gun" })
	end
	for i = 1, lv do
		local x = (i - (lv + 1) / 2) * 0.95
		add(r, "Cyl", V3(1.5, 0.55, 0.55), at * CF(x, 0, -1.6) * FWD, dark, { g = "gun" })
		add(r, "Cyl", V3(0.4, 0.95, 0.95), at * CF(x, 0, -2.45) * FWD, rgb(150, 255, 110), { neon = true, g = "gun" })
	end
	arm(r, 1, 2, V3(1.6, 2.35, -1.1), c, skin, "gun")
	arm(r, -1, 2, V3(0.75, 2.3, -1.9), c, skin, "gun")
	r.muzzle = V3(1.45, 2.65, -4.4)
	if lv == 2 then
		add(r, "Box", V3(1.7, 1.7, 0.9), CF(0, 2.8, 1), yellow)
		add(r, "Cyl", V3(2.3, 0.95, 0.95), CF(0, 4, 1.1), rgb(255, 86, 86))
	elseif lv == 3 then
		for _, s in { -1, 1 } do
			add(r, "Cyl", V3(2.4, 1.15, 1.15), CF(0.75 * s, 3, 1.3) * UP, rgb(255, 86, 86))
			add(r, "Egg", V3(1.15, 1.5, 1.15), CF(0.75 * s, 4.2, 1.3), WHITE)
			add(r, "Egg", V3(0.95, 2.1, 0.95), CF(0.75 * s, 1.1, 1.3), rgb(255, 190, 60), { neon = true, g = "flame" })
		end
		for i, off in r.offs do -- up in the air
			r.offs[i] = off + V3(0, 1, 0)
		end
		for k, v in r.joints do
			r.joints[k] = v + V3(0, 1, 0)
		end
		r.muzzle += V3(0, 1, 0)
	end
end

-- a small kid in a big raincoat with a huge firefly lantern on a crook
function builders.Lantern(r, lv)
	local c = Config.Hunters.Lantern.Color
	local dark, skin = c:Lerp(rgb(20, 24, 90), 0.55), rgb(168, 108, 72)
	local glow, trim = rgb(120, 220, 255), if lv >= 2 then GOLD else rgb(150, 96, 60)
	kid(r, { main = c, pants = dark, shoes = rgb(255, 214, 70), skin = skin, hair = rgb(40, 26, 30), brow = -14, mouth = "oh", wide = 1.8 })
	add(r, "Head", V3(3.3, 1.6, 3.3), CF(0, 1.65, 0.05), c)
	add(r, "Head", V3(2.5, 1.7, 2.5), CF(0, 2.75, 0.05), c)
	add(r, "Cyl", V3(0.26, 3.45, 3.45), CF(0, 1.1, 0.05) * UP, if lv == 3 then glow else dark, { neon = lv == 3 })
	add(r, "Egg", V3(3.5, 3.4, 3.1), CF(0, 4.9, 0.6), c, { g = "head" })
	add(r, "Egg", V3(1.5, 2.6, 1.5), CF(0, 6.7, 1.3) * ANG(rad(38), 0, 0), c, { g = "head" })
	-- crook and lamp
	local size = 1.6 + lv * 0.45
	local x = 1.9 + lv * 0.25
	local z = -1.6 - size * 0.55
	local top = 6.2 + lv * 0.7
	bar(r, V3(x, 0.1, -1), V3(x, top, -1), 0.36, trim, { g = "gun" })
	bar(r, V3(x, top - 0.1, -0.85), V3(x, top - 0.1, z - 0.15), 0.36, trim, { g = "gun" })
	local y = top - 0.9 - size / 2
	local orb = add(r, "Orb", V3(size, size, size), CF(x, y, z), glow, { neon = true, g = "lamp" })
	add(r, "Cyl", V3(0.4, size * 0.75, size * 0.75), CF(x, y + size * 0.48, z) * UP, dark, { g = "lamp" })
	add(r, "Cyl", V3(0.4, size * 0.9, size * 0.9), CF(x, y - size * 0.45, z) * UP, dark, { g = "lamp" })
	bar(r, V3(x, y + size * 0.5, z), V3(x, top - 0.1, z), 0.2, dark, { g = "lamp" })
	arm(r, 1, 1.8, V3(x, 3.1, -1), c, skin, "gun")
	arm(r, -1, 1.8, V3(-1.9, 2.3, -0.5), c, skin, "armL")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = glow, 12 + lv * 2, 0.5 + lv * 0.2, false
	l.Parent = orb
	if lv >= 2 then -- a second jar in the other hand, and a gold clasp
		add(r, "Orb", V3(1.15, 1.15, 1.15), CF(-2, 1.4, -0.6), glow, { neon = true, g = "armL" })
		add(r, "Cyl", V3(0.3, 0.85, 0.85), CF(-2, 1.95, -0.6) * UP, GOLD, { g = "armL" })
		add(r, "Box", V3(0.65, 0.65, 0.3), CF(0, 3.2, -1.25) * ANG(0, 0, rad(45)), GOLD)
	end
	if lv >= 3 then -- giant fireflies fly around
		for i = 0, 3 do
			local a = i * math.pi / 2 + 0.6
			add(r, "Orb", V3(0.75, 0.75, 0.75), CF(math.sin(a) * 3.3, 6.4 + (i % 2) * 1.1, math.cos(a) * 3.3), rgb(255, 236, 120), { neon = true, g = "halo" })
		end
	end
	r.fallback = { lamp = "gun" }
	r.joints.lamp = V3(x, top - 0.1, z)
	r.muzzle = V3(x, y, z - size / 2)
end

-- the wide one with a traffic cone for a hat and a marshmallow mortar; from level 2 the mortar has a face of its own
function builders.Boomer(r, lv)
	local c = Config.Hunters.Boomer.Color
	local dark, skin = c:Lerp(INK, 0.5), rgb(240, 182, 134)
	kid(r, { main = dark, pants = dark, shoes = INK:Lerp(STEEL, 0.4), skin = skin, hair = rgb(60, 34, 30), brow = 16, mouth = "grin", wide = 2.8 })
	add(r, "Box", V3(3.15, 0.75, 1.6), CF(0, 3.1, 0), c)
	add(r, "Box", V3(3.3, 0.85, 1.75), CF(0, 2.2, 0), c)
	local cone = CF(0, 5.75, 0.05) * ANG(rad(6), 0, rad(7))
	add(r, "Box", V3(2.85, 0.3, 2.85), cone, c, { g = "head" })
	for i, d in { 2.1, 1.6, 1.1 } do
		add(r, "Cyl", V3(0.75, d, d), cone * CF(0, i * 0.72 - 0.25, 0) * UP, if i == 2 then WHITE else c, { g = "head" })
	end
	add(r, "Cyl", V3(0.6, 0.65, 0.65), cone * CF(0, 2.5, 0) * UP, if lv == 1 then c else rgb(255, 236, 110), { neon = lv > 1, g = "head" })
	-- the mortar
	local w = 1.6 + lv * 0.5
	local long = 4.4 + lv * 0.5
	local gun = CF(1.6 + w / 2, 4.1 + w * 0.2, 0.1) * ANG(rad(14), 0, 0)
	local tip = -long / 2
	add(r, "Cyl", V3(long, w, w), gun * FWD, if lv == 3 then rgb(214, 70, 60) else STEEL, { g = "gun" })
	add(r, "Cyl", V3(0.7, w + 0.5, w + 0.5), gun * CF(0, 0, tip) * FWD, c, { g = "gun" })
	add(r, "Cyl", V3(0.12, w - 0.2, w - 0.2), gun * CF(0, 0, tip - 0.34) * FWD, if lv == 3 then rgb(255, 190, 70) else INK, { neon = lv == 3, g = "gun" })
	add(r, "Head", V3(w * 0.6, w * 0.5, w * 0.6), gun * CF(0, 0, tip - 0.4) * ANG(rad(90), 0, 0), CREAM, { g = "gun" })
	if lv >= 2 then
		for _, s in { -1, 1 } do
			local eye = gun * CF(w * 0.27 * s, w / 2 + 0.3, tip + 0.75)
			add(r, "Orb", V3(1, 1, 1) * (0.55 + lv * 0.2), eye, WHITE, { g = "gun", keep = true })
			add(r, "Orb", V3(1, 1, 1) * (0.28 + lv * 0.1), eye * CF(0, 0.05, -0.3 - lv * 0.07), INK, { g = "gun", keep = true })
		end
		add(r, "Cyl", V3(0.5, w + 0.3, w + 0.3), gun * CF(0, 0, long * 0.32) * FWD, GOLD, { g = "gun" })
	end
	if lv >= 3 then
		for i = -1, 1 do -- teeth
			add(r, "Wedge", V3(0.75, 0.9, 0.35), gun * CF(i * 0.85, w / 2 - 0.35 - math.abs(i) * 0.25, tip - 0.5) * ANG(0, 0, rad(180)), WHITE, { g = "gun", keep = true })
		end
		add(r, "Egg", V3(1.3, 1.9, 1.3), gun * CF(0, 0, long / 2 + 0.6) * ANG(rad(90), 0, 0), rgb(255, 190, 70), { neon = true, g = "gun" })
	end
	arm(r, 1, 2.8, V3(2.4, 3.2, -1.3), c, skin, "gun")
	-- a toasted marshmallow, ready to throw
	arm(r, -1, 2.8, V3(-2.5, 4.4, -0.9), c, skin, "armL")
	add(r, "Head", V3(1.1, 1.2, 1.1) * (0.9 + lv * 0.12), CF(-2.55, 5.3, -1), CREAM, { g = "armL" })
	add(r, "Orb", V3(0.42, 0.42, 0.42), CF(-2.55, 6.1, -1), rgb(255, 170, 60), { neon = true, g = "armL" })
	r.muzzle = (gun * CF(0, 0, tip - 0.8)).Position
end

-- big ponytail, star headband, and a bow that shoots plungers
function builders.Archer(r, lv)
	local c = Config.Hunters.Archer.Color
	local dark, skin, hair = c:Lerp(INK, 0.5), rgb(255, 214, 178), rgb(74, 40, 64)
	local wood, glow = rgb(214, 150, 84), rgb(255, 206, 80)
	kid(r, { main = c, pants = dark, shoes = CREAM, skin = skin, hair = hair, brow = -6, cock = 8, mouth = "smirk", wide = 1.9 })
	add(r, "Egg", V3(3, 2.7, 2.9), CF(0, 5.2, 0.45), hair, { g = "head" })
	add(r, "Cyl", V3(0.4, 2.85, 2.85), CF(0, 5.55, 0.08) * ANG(rad(-6), 0, 0) * UP, c, { g = "head" })
	add(r, "Box", V3(0.62, 0.62, 0.24), CF(0, 5.68, -1.42) * ANG(0, 0, rad(45)), glow, { neon = lv == 3, g = "head" })
	local len = 2.7 + lv * 0.5
	add(r, "Cyl", V3(0.45, 1, 1), CF(1.05, 6.3, 0.9) * ANG(0, 0, rad(-50)) * UP, if lv >= 2 then GOLD else c, { g = "tail" })
	local tail = CF(1, 6.25, 0.8) * ANG(rad(-14), 0, rad(38))
	add(r, "Egg", V3(1.7, len, 1.7), tail * CF(0.1, -len / 2 + 0.2, 0), hair, { g = "tail" })
	add(r, "Egg", V3(1.15, len * 0.75, 1.15), tail * CF(0.15, -len, 0) * ANG(0, 0, rad(-34)) * CF(0, -len * 0.16, 0), hair, { g = "tail" })
	-- the bow lies almost flat: seen from a walking camera its whole curve shows, and it never covers the face
	local k = 0.85 + lv * 0.15
	local hold = CF(0, 2.75, -2.4) * ANG(rad(6), 0, 0) * ANG(0, 0, rad(104))
	local limb = if lv == 1 then wood else GOLD
	local gun = { g = "gun" }
	for _, s in { -1, 1 } do
		bar(r, V3(0, 0, 0), V3(0, 1.35 * s, -0.05) * k, 0.45 + lv * 0.06, limb, gun, hold)
		bar(r, V3(0, 1.3 * s, -0.1) * k, V3(0, 2.5 * s, 1.1) * k, 0.34 + lv * 0.06, limb, gun, hold)
		bar(r, V3(0, 2.5 * s, 1.1) * k, V3(0, 0, 1.7), 0.14, if lv == 3 then glow else CREAM, { g = "gun", neon = lv == 3 }, hold)
		if lv >= 2 then
			add(r, "Orb", V3(1, 1, 1) * (0.35 + lv * 0.18), hold * CF(V3(0, 2.6 * s, 1.15) * k), glow, { neon = lv == 3, g = "gun" })
		end
	end
	for i = 1, if lv == 3 then 3 else 1 do
		local aim = hold * CF(0, 0, 1.6) * ANG(rad(({ 0, 15, -15 })[i]), 0, 0)
		bar(r, V3(0, 0, 0), V3(0, 0, -3.4), 0.22, wood, gun, aim)
		add(r, "Cyl", V3(0.35, 0.6, 0.6), aim * CF(0, 0, -3.45) * FWD, dark, gun)
		add(r, "Cyl", V3(0.35, 1.15, 1.15), aim * CF(0, 0, -3.75) * FWD, rgb(255, 122, 116), gun)
	end
	arm(r, -1, 1.9, V3(-0.25, 2.55, -2.2), c, skin, "gun")
	arm(r, 1, 1.9, V3(0.3, 2.65, -1), c, skin, "gun")
	if lv >= 2 then -- spare plungers on the back
		add(r, "Cyl", V3(2.2, 1.1, 1.1), CF(0.5, 2.9, 1.05) * ANG(0, 0, rad(65)), wood)
		for i = 0, 1 do
			local at = CF(1 + i * 0.7, 4.3 - i * 0.2, 1.1) * ANG(0, 0, rad(-25 - i * 18))
			bar(r, V3(0, -0.4, 0), V3(0, 0.9, 0), 0.2, CREAM, nil, at)
			add(r, "Cyl", V3(0.35, 0.9, 0.9), at * CF(0, 1, 0) * UP, rgb(255, 122, 116))
		end
	end
	r.muzzle = V3(0, 3, -5.2)
end

function Models.new(kind: string, level: number?, parent: Instance): any
	local model = Instance.new("Model")
	model.Name = kind
	local lv = level or 1
	local rig: any = {
		kind = kind, level = lv, model = model, parts = {}, offs = {}, sizes = {}, colors = {}, groups = {}, neon = {}, squash = {}, keep = {},
		height = 6, scale = 1, base = 1, sq = Vector3.one, mode = "none", coreOn = false, joints = {}, fallback = {},
	}
	builders[kind](rig, lv)
	if Config.Hunters[kind] then
		rig.base = ({ 0.82, 0.91, 1.02 })[lv] or 0.9
		rig.height = 7.6 * rig.base
	end
	Models.setScale(rig, 1)
	model.Parent = parent
	return rig
end

function Models.pivot(p: Vector3, a: CFrame): CFrame
	return CF(p) * a * CF(-p)
end

-- s = whole-body scale, sq = squash (only the body part changes size, the others just move)
function Models.setScale(rig: any, s: number, sq: Vector3?)
	local k = s * rig.base
	local q = sq or Vector3.one
	if rig.wrote and math.abs(rig.wrote - k) < 0.02 and (rig.wroteSq - q).Magnitude < 0.05 then
		rig.sq = q
		return
	end
	local all = rig.wrote ~= k
	rig.wrote, rig.wroteSq, rig.sq, rig.scale = k, q, q, k
	for i, p in rig.parts do
		if rig.squash[i] then
			p.Size = rig.sizes[i] * k * q
		elseif all then
			p.Size = rig.sizes[i] * k
		end
	end
end

function Models.pose(rig: any, root: CFrame, groups: { [string]: CFrame }?, P: { BasePart }, C: { CFrame })
	local v = rig.sq * rig.scale
	local names, fallback = rig.groups, rig.fallback
	for i, p in rig.parts do
		local off = rig.offs[i]
		local name = names[i]
		local g = groups and name ~= "" and (groups[name] or groups[fallback[name] or ""])
		if g then
			off = g * off
		end
		local pos = off.Position
		table.insert(P, p)
		table.insert(C, root * (off + (pos * v - pos)))
	end
	rig.shown = true
end

-- Optional life for the small groups (cap, tail, lamp, sign, brows, shoes). Call it after setting the main groups and before pose().
-- It never writes gun, halo, armR, legL, legR, tip, t1 or t2, and it leaves the boss's own head and arms alone.
function Models.idle(rig: any, t: number, groups: { [string]: CFrame }, seed: number?)
	local n = (seed or 0) * 1.7
	local j, kind = rig.joints, rig.kind
	local pivot = Models.pivot
	if Config.Hunters[kind] then
		local look = pivot(j.head, ANG(math.sin(t * 1.3 + n) * 0.05, math.sin(t * 0.7 + n) * 0.22, 0))
		groups.head = look
		groups.spin = look * ANG(0, t * 9, 0)
		groups.tail = look * pivot(V3(1, 6.3, 0.9), ANG(math.sin(t * 2.4 + n) * 0.09, math.sin(t * 1.7 + n) * 0.22, 0))
		groups.armL = pivot(j.armL, ANG(math.sin(t * 2.1 + n) * 0.12, 0, 0))
		groups.flame = CF(0, math.sin(t * 23 + n) * 0.14, 0)
		groups.lamp = if j.lamp then (groups.gun or CF()) * pivot(j.lamp, ANG(math.sin(t * 2 + n) * 0.1, 0, math.sin(t * 1.6 + n) * 0.14)) else nil
	elseif kind == "Boss" then
		groups.sign = (groups.armR or CF()) * pivot(j.sign, ANG(0, 0, math.sin(t * 2.6) * 0.12))
		groups.brow = (groups.head or CF()) * CF(0, math.max(0, math.sin(t * 1.4)) * 0.35, 0)
	elseif kind == "Gloop" then
		groups.eyes = CF(math.sin(t * 2.2 + n) * 0.1, math.sin(t * 5 + n) * 0.08, 0)
	elseif kind == "Zip" then
		groups.footL = pivot(j.footL, ANG(math.sin(t * 22 + n) * 0.9, 0, 0))
		groups.footR = pivot(j.footR, ANG(-math.sin(t * 22 + n) * 0.9, 0, 0))
	elseif kind == "Chonk" then
		groups.brow = CF(0, math.max(0, math.sin(t * 1.8 + n)) * 0.3, 0)
	end
end

function Models.hide(rig: any)
	if rig.shown == false then
		return
	end
	rig.shown = false
	for _, p in rig.parts do
		p.CFrame = Models.HIDE
	end
end

local function paint(rig: any, i: number)
	local p, c, mode = rig.parts[i], rig.colors[i], rig.mode
	if p == rig.core and rig.coreOn then
		c = rgb(255, 184, 50) -- the glowing weak spot keeps its colour
	elseif mode == "hit" then
		-- a warm flash; the boss only lights up a little and every face stays readable
		c = if rig.keep[i] then c else c:Lerp(HIT, if rig.kind == "Boss" then 0.3 else 0.7)
	elseif mode == "slow" then
		c = c:Lerp(ICE, if rig.keep[i] then 0.05 elseif rig.kind == "Boss" then 0.12 else 0.35) -- more turns yellow grey and hides who it is
	elseif mode == "dark" and not rig.neon[i] then
		c = c:Lerp(rgb(20, 18, 48), 0.55)
	end
	p.Color = c
end

-- mode: "none" | "hit" | "slow" | "dark"
function Models.tint(rig: any, mode: string)
	if rig.mode == mode then
		return
	end
	rig.mode = mode
	for i in rig.parts do
		paint(rig, i)
	end
end

-- the weak spot is a visible part of the body (Gloop's drip, Zip's tail, the bellies) that lights up
function Models.setCore(rig: any, on: boolean)
	if rig.core and rig.coreOn ~= on then
		rig.coreOn = on
		rig.core.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		paint(rig, table.find(rig.parts, rig.core) :: number)
	end
end

function Models.reset(rig: any)
	Models.tint(rig, "none")
	Models.setCore(rig, false)
	Models.setScale(rig, 1)
	Models.hide(rig)
end

return Models
