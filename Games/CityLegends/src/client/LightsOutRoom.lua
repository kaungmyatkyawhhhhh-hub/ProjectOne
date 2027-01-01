--[[
	LightsOutRoom (client, 31 Dec 2026): what Lights Out looks like in the bank's hall: its lamps go off and on, beams, the cameras'
	light on the floor, trays of money, the two locks, the grille over the front door, the lamps that show the way in the dark.
	It only draws: LightsOutClient tells it what is true. Everything here is this player's own and goes with Room.stop().
	Used pieces: ReplicatedStorage.HandKit (Ring, Lamp, Heap), workspace.LightsOutGrille1 / 2 (server/LightsOut makes them).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local D = require(Shared:WaitForChild("LightsOutData"))

local Room = {}

local RED, GREEN, AMBER = Color3.fromRGB(255, 48, 40), Color3.fromRGB(70, 255, 130), Color3.fromRGB(255, 178, 60)
local HIGH = 21 -- the ceiling over the floor
local me: any = nil

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = me.folder
	return p
end

local function kit(name: string, cf: CFrame, k: number): BasePart
	local box = ReplicatedStorage:FindFirstChild("HandKit")
	local from = box and box:FindFirstChild(name)
	if not from then
		return part(name, Vector3.one * k, cf, AMBER, Enum.Material.Metal)
	end
	local p = from:Clone()
	p.PivotOffset = CFrame.new(p.PivotOffset.Position * k) * p.PivotOffset.Rotation
	p.Size *= k
	p:PivotTo(cf)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Parent = me.folder
	return p
end

local function glow(parent: Instance, color: Color3, range: number, bright: number): PointLight
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, bright, false
	l.Parent = parent
	return l
end

-- x, y over the floor, z of the bank's frame
local function at(x: number, y: number, z: number): CFrame
	return me.frame * CFrame.new(x, y + D.FloorY, z)
end

-- the hall's own lamps: brightness, not Enabled (client/WorldFx switches that by distance)
local function lamps()
	local city = workspace:FindFirstChild("City") or workspace
	local model = city:FindFirstChild("LegendsReserveBank", true)
	for _, o in if model then model:GetDescendants() else {} do
		local host = if o:IsA("Light") then o.Parent else o
		if host and host:IsA("BasePart") then
			local x, z = D.own(me.origin, me.look, host.Position)
			if D.inside(x, z) then
				if o:IsA("Light") and o.Color.B > 0.5 then -- (not the red ones of the alarm)
					table.insert(me.lights, { o = o, was = o.Brightness })
				elseif o:IsA("BasePart") and o.Material == Enum.Material.Neon then
					table.insert(me.discs, { o = o, color = o.Color })
				end
			end
		end
	end
end

function Room.power(k: number) -- 0 dark, 1 light; between: the lamps flicker
	if not me or me.k == k then
		return
	end
	me.k = k
	for _, l in me.lights do
		l.o.Brightness = l.was * k
	end
	for _, d in me.discs do
		d.o.Material = if k > 0.3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		d.o.Color = d.color:Lerp(Color3.fromRGB(58, 60, 66), 1 - k)
	end
	for _, l in me.exits do
		l.Brightness = 1.5 - 0.9 * k
	end
	me.torch.Brightness = 1.1 * (1 - k)
end

-- by day the sky fills the hall through its glass front: the lamps alone make nothing dark. So the picture itself goes dark,
-- like eyes that have not got used to it; the trays and the green lamps are brighter then, to stay clear.
function Room.eyes(inside: boolean, dt: number)
	local want = if inside then 1 - me.k else 0
	me.dim += (want - me.dim) * math.min(1, dt * 14)
	local d = me.dim
	me.shade.Enabled = d > 0.01
	me.shade.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(74, 92, 128), d)
	me.shade.Contrast = 0.12 * d
	for _, tray in me.trays do
		tray.light.Brightness = 1.4 + 5 * d
	end
end

-- light = they bite; soft = the cough: a short look at where they will be
function Room.movers(t: number, light: boolean, soft: boolean)
	for i, m in me.plan.movers do
		local v = me.movers[i]
		local p = D.at(m, t)
		if m.kind == "beam" then
			v.p.Transparency = if light then 0 elseif soft then 0.75 else 1
			v.l.Enabled = light
			local mid = (m.from + m.to) / 2
			v.p.CFrame = if m.along == "x" then at(p, D.BeamHigh - 0.4, mid) else at(mid, D.BeamHigh - 0.4, p) * CFrame.Angles(0, math.pi / 2, 0)
		else
			v.p.Transparency = if light then 0.55 elseif soft then 0.85 else 1
			v.l.Enabled = light
			local x, z = if m.along == "x" then p else m.from, if m.along == "x" then m.from else p
			v.p.CFrame = at(x, 0.12 + i * 0.05, z) * CFrame.Angles(0, 0, math.pi / 2)
			v.eye.CFrame = CFrame.lookAt(at(x * 0.7, HIGH - 1, z).Position, at(x, 0, z).Position)
		end
	end
end

-- the two leaves of the grille, gap = half the opening
function Room.grille(gap: number)
	for side = 1, 2 do
		local leaf = me.leaves[side]
		if not leaf or not leaf.Parent then
			leaf = workspace:FindFirstChild("LightsOutGrille" .. side)
			me.leaves[side] = leaf
		end
		if leaf then
			local s = if side == 1 then -1 else 1
			local shown = D.Door - gap
			leaf.Size = Vector3.new(math.max(0.1, shown), leaf.Size.Y, leaf.Size.Z)
			leaf.CFrame = at(s * (gap + shown / 2), leaf.Size.Y / 2, D.Hall.z0 + 0.6)
			leaf.Transparency = if shown < 0.1 then 1 else 0
			leaf.CanCollide = shown > 0.1
		end
	end
end

function Room.locks(key: number?, open: boolean)
	for i, l in me.keys do
		local color = if open or key == i then GREEN else AMBER
		l.lamp.Color, l.light.Color = color, color
	end
end

function Room.lift(on: boolean)
	me.liftLamp.Color = if on then GREEN else RED
	me.liftLight.Color = me.liftLamp.Color
end

function Room.took(i: number, to: BasePart?)
	local tray = me.trays[i]
	if tray and not tray.gone then
		tray.gone = os.clock()
		tray.to = to
	end
end

-- every frame: what was taken flies into the bag, the rest turns slowly
function Room.step(root: BasePart?)
	if root then
		me.torchPart.Position = root.Position + Vector3.new(0, 3, 0)
	end
	local here = workspace.CurrentCamera.CFrame.Position
	for _, tray in me.trays do
		if tray.gone then
			local k = math.min(1, (os.clock() - tray.gone) / 0.3)
			if tray.to and tray.p.Parent then
				tray.p.CFrame = tray.home:Lerp(tray.to.CFrame, k * k)
			end
			tray.p.Transparency = if k >= 1 then 1 else 0
			tray.light.Enabled = k < 1
		else
			tray.p.CFrame = tray.home * CFrame.Angles(0, os.clock() * 0.9, 0)
			tray.light.Enabled = (tray.home.Position - here).Magnitude < 46 -- (24 of them: a cheap phone)
		end
	end
end

function Room.start(plan: any, origin: Vector3, look: Vector3)
	Room.stop()
	local folder = Instance.new("Folder")
	folder.Name = "LightsOut"
	me = { plan = plan, origin = origin, look = look, frame = CFrame.lookAt(origin, origin + look), folder = folder, lights = {}, discs = {}, exits = {}, movers = {}, trays = {}, keys = {}, leaves = {}, k = 1 }
	folder.Parent = workspace.CurrentCamera
	lamps()
	-- never too dark to see: green lamps low on the walls, and a little light round the player
	for _, p in { { -32, -10 }, { 32, -20 }, { -30, 25 }, { 30, 25 }, { 0, 47 } } do
		local lamp = part("ExitLamp", Vector3.new(0.6, 0.35, 0.6), at(p[1], 8, p[2]), GREEN, Enum.Material.Neon)
		table.insert(me.exits, glow(lamp, Color3.fromRGB(150, 255, 200), 34, 0.6))
	end
	me.dim = 0
	me.shade = Instance.new("ColorCorrectionEffect")
	me.shade.Name, me.shade.Enabled, me.shade.Parent = "LightsOutShade", false, folder.Parent
	me.torchPart = part("Torch", Vector3.one * 0.1, at(0, 4, 0), RED, Enum.Material.SmoothPlastic)
	me.torchPart.Transparency = 1
	me.torch = glow(me.torchPart, Color3.fromRGB(196, 214, 255), 24, 0)
	for i, m in plan.movers do
		if m.kind == "beam" then
			local p = part("Beam", Vector3.new(0.22, 0.22, m.to - m.from), at(0, 1, 0), RED, Enum.Material.Neon)
			me.movers[i] = { p = p, l = glow(p, RED, 9, 1.6) }
		else
			local p = part("Seen", Vector3.new(0.04, D.See * 2, D.See * 2), at(0, 1, 0), RED, Enum.Material.Neon)
			p.Shape = Enum.PartType.Cylinder
			local eye = part("Eye", Vector3.new(0.3, 0.3, 0.3), at(0, HIGH, 0), RED, Enum.Material.Neon)
			local l = Instance.new("SpotLight")
			l.Color, l.Range, l.Brightness, l.Face = RED, 34, 6, Enum.NormalId.Front
			l.Angle = math.deg(2 * math.atan(D.See / HIGH))
			l.Parent = eye
			me.movers[i] = { p = p, l = l, eye = eye }
		end
	end
	for i, t in plan.trays do
		local home = at(t.x, 1.1, t.z)
		local p = kit("Heap", home, 0.7)
		me.trays[i] = { p = p, home = home, light = glow(p, Color3.fromRGB(255, 214, 120), 10, 1.4) }
	end
	for i, k in D.Keys do
		local cf = at(k.x, 5, 26.2) * CFrame.Angles(0, math.pi, 0)
		kit("Ring", cf, 1.3)
		local lamp = kit("Lamp", cf * CFrame.new(0, 2.4, 0.4), 2.4)
		me.keys[i] = { lamp = lamp, light = glow(lamp, AMBER, 16, 2) }
	end
	me.liftLamp = kit("Lamp", at(33, 11, D.Lift.z) * CFrame.Angles(0, -math.pi / 2, 0), 2.4)
	me.liftLight = glow(me.liftLamp, RED, 18, 1.6)
	Room.locks(nil, false)
	Room.lift(false)
end

function Room.stop()
	if not me then
		return
	end
	Room.power(1)
	Room.grille(D.Door)
	me.shade:Destroy()
	me.folder:Destroy()
	me = nil
end

return Room
