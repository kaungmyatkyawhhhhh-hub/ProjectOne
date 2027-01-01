--[[
	TrolleyRoom (client, 1 Jan 2027): what moves in "The last shutter": the six steel shutters and their lamps, the blocks of money with
	their price, the red case, the way he leans into the trolley or slides under a shutter. It only draws and blocks his own way:
	TrolleyClient tells it what is true, server/Trolley decides. The room itself is a part of the map (tools/yangon/CentralBank33.luau).
	The cameras' circles and the lines on the floor too (Room.eyes).
	Used pieces: ReplicatedStorage.HandKit (Bundle, Dye, Lamp). Everything here goes with Room.stop().
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local D = require(Shared:WaitForChild("TrolleyData"))
local Money = require(Shared:WaitForChild("Money"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local Room = {}

local RED, GREEN, AMBER, GOLD = Color3.fromRGB(255, 52, 42), Color3.fromRGB(86, 255, 140), Color3.fromRGB(255, 178, 60), Color3.fromRGB(255, 214, 120)
local THICK = 0.35
local me: any = nil

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = me.folder
	return p
end

local function kit(name: string, cf: CFrame, k: number, size: Vector3, color: Color3): BasePart
	local box = ReplicatedStorage:FindFirstChild("HandKit")
	local from = box and box:FindFirstChild(name)
	if not from then
		return part(name, size * k, cf, color, Enum.Material.Metal)
	end
	local p = from:Clone()
	p.PivotOffset = CFrame.new(p.PivotOffset.Position * k) * p.PivotOffset.Rotation
	p.Size *= k
	p:PivotTo(cf)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Parent = me.folder
	return p
end

-- the room's own frame: x along the street, y up, back of the frame = toward the street
local FRAME = CFrame.fromMatrix(D.Origin, D.Along, Vector3.yAxis, -D.In)
local function at(x: number, y: number, z: number): CFrame
	return FRAME * CFrame.new(x, y, -z)
end
local TURN = CFrame.Angles(0, math.pi / 2, 0)

-- a shutter: leaf, lamp, and where it hangs. shut = the opening of this wall that is never free
local function shutter(line: number, x: number, z: number, half: number, byX: boolean, shut: boolean): any
	local cf = at(x, 0, z) * (if byX then TURN else CFrame.identity)
	local leaf = part("Shutter", Vector3.new(half * 2, D.High, THICK), cf * CFrame.new(0, D.High / 2, 0), Color3.fromRGB(176, 180, 178), Enum.Material.Metal)
	leaf.MaterialVariant = "YgnRollerShutter"
	leaf.CanCollide = shut
	local lamps = {}
	for _, s in { -1, 1 } do -- (a lamp on both sides of the wall)
		local l = part("Lamp", Vector3.new(half * 1.2, 0.35, 0.25), cf * CFrame.new(0, D.High + 0.9, s * 1.05), if shut then RED else GREEN, Enum.Material.Neon)
		table.insert(lamps, l)
	end
	return { line = line, cf = cf, half = half, leaf = leaf, lamps = lamps, shut = shut, byX = byX, x = x, z = z, gap = D.High }
end

local function price(p: BasePart, b: any)
	local g = Instance.new("BillboardGui")
	g.Name, g.Size, g.StudsOffsetWorldSpace, g.MaxDistance, g.LightInfluence = "Price", UDim2.fromScale(4.4, 1.5), Vector3.new(0, 2.3, 0), 60, 0
	g.Adornee, g.Parent = p, me.folder
	local t = Pack.text(Money.cash(b.pay), 40, 6, { Name = "Sum", TextColor3 = if b.red then Color3.fromRGB(255, 120, 100) elseif b.pay > 600 then GOLD else Pack.WHITE, Parent = g })
	t.TextScaled = true
	return g
end

function Room.start(plan: any, had: { [number]: boolean })
	Room.stop()
	local folder = Instance.new("Folder")
	folder.Name = "Trolley"
	me = { plan = plan, folder = folder, doors = {}, blocks = {}, eyes = {}, lean = 0 }
	folder.Parent = workspace.CurrentCamera
	for line = 0, 5 do
		local x, z, half, byX = D.gate(plan, line)
		table.insert(me.doors, shutter(line, x, z, half, byX, false))
		if line > 0 and line < 5 then
			table.insert(me.doors, shutter(line, x, if z == D.Rows[1] then D.Rows[2] else D.Rows[1], half, byX, true))
		end
	end
	for _, e in plan.eyes do
		if e.kind == "cam" then
			local p = part("Seen", Vector3.new(0.04, D.See * 2, D.See * 2), at(e.lo, 0.14, e.z), RED, Enum.Material.Neon)
			p.Shape = Enum.PartType.Cylinder
			p.Transparency = 0.5
			local x = (e.lo + e.hi) / 2
			local body = part("Camera", Vector3.new(0.8, 0.8, 1.7), at(x, D.Room.high - 1.2, e.z), Color3.fromRGB(44, 48, 54), Enum.Material.Metal)
			local eye = part("Lens", Vector3.new(0.5, 0.5, 0.2), body.CFrame, RED, Enum.Material.Neon)
			local l = Instance.new("SpotLight")
			l.Color, l.Range, l.Brightness, l.Face, l.Shadows = RED, 30, 5, Enum.NormalId.Front, false
			l.Angle = math.deg(2 * math.atan(D.See / (D.Room.high - 1)))
			l.Parent = eye
			table.insert(me.eyes, { e = e, p = p, body = body, eye = eye, l = l })
		else
			local long = e.hi - e.lo
			local p = part("Line", Vector3.new(0.18, 0.18, long), at(e.x, D.LineHigh - 0.5, (e.lo + e.hi) / 2), RED, Enum.Material.Neon)
			for _, z in { e.lo + 0.35, e.hi - 0.35 } do
				part("Post", Vector3.new(0.5, D.LineHigh + 0.3, 0.5), at(e.x, (D.LineHigh + 0.3) / 2, z), Color3.fromRGB(44, 48, 54), Enum.Material.Metal)
			end
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Shadows = RED, 10, 2, false
			l.Parent = p
			table.insert(me.eyes, { e = e, p = p, l = l, on = false })
		end
	end
	for i, b in plan.blocks do
		if not had[i] then
			local turn = CFrame.Angles(0, (i * 2.4) % 6.28, 0)
			local parts = {}
			if b.red then
				table.insert(parts, kit("Dye", at(b.x, 0.9, b.z) * turn, 2, Vector3.new(2.3, 0.8, 1.1), RED))
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness, l.Shadows = RED, 14, 2.4, false
				l.Parent = parts[1]
			else
				for k = 0, 2 do
					table.insert(parts, kit("Bundle", at(b.x, 0.36 + 0.66 * k, b.z) * turn * CFrame.Angles(0, 0.16 * (k - 1), 0), 1.25, Vector3.new(2.28, 0.53, 1.06), Color3.fromRGB(118, 150, 104)))
				end
			end
			me.blocks[i] = { parts = parts, tag = price(parts[#parts], b) }
		end
	end
end

-- t = s since the alarm (nil: silence); cart = he pushes the trolley. Says what just happened: { line, "starts" | "down" }
function Room.shutters(t: number?, cart: boolean): { any }
	local news = {}
	for _, d in me.doors do
		if d.shut then
			continue
		end
		local gap = D.gap(me.plan, d.line, t)
		local starts = if t then D.falls(me.plan, d.line) - t else math.huge
		if gap ~= d.gap then
			if d.gap == D.High then
				table.insert(news, { d.line, "starts", d.cf.Position })
			end
			if gap <= 0 then
				table.insert(news, { d.line, "down", d.cf.Position })
			end
			d.gap = gap
		end
		local long = math.max(0.3, D.High - gap)
		d.leaf.Size = Vector3.new(d.half * 2, long, THICK)
		d.leaf.CFrame = d.cf * CFrame.new(0, D.High - long / 2, 0)
		d.leaf.CanCollide = gap < (if cart then D.WithCart else D.Slide)
		-- green = open, amber blinks = it comes down or is about to, red = shut
		local color = if gap < D.Slide then RED elseif starts < 3 then (if os.clock() * 4 % 1 < 0.55 then AMBER else Color3.fromRGB(70, 52, 30)) else GREEN
		for _, l in d.lamps do
			l.Color = color
		end
	end
	return news
end

-- t = s since the run began; calm = he was just seen: they are pale for him. Says which room's line begins to burn
function Room.eyes(t: number, calm: boolean): number?
	local burns = nil
	for _, v in me.eyes do
		local e = v.e
		if e.kind == "cam" then
			local x = D.looks(e, t)
			v.p.CFrame = at(x, 0.14, e.z) * CFrame.Angles(0, 0, math.pi / 2)
			v.p.Transparency = if calm then 0.85 else 0.5
			v.body.CFrame = CFrame.lookAt(v.body.Position, at(x, 0, e.z).Position)
			v.eye.CFrame = v.body.CFrame * CFrame.new(0, 0, -0.96)
		else
			local on, soon = D.burns(e, t)
			if on and not v.on then
				burns = e.room
			end
			v.on = on
			v.p.Transparency = if calm then 0.85 elseif on then 0 elseif soon < D.Warn and soon * 10 % 1 < 0.5 then 0.45 else 1
			v.l.Enabled = on
		end
	end
	return burns
end

function Room.took(i: number, root: BasePart?)
	local b = me and me.blocks[i]
	if not b then
		return
	end
	me.blocks[i] = nil
	b.tag:Destroy()
	for _, p in b.parts do
		local from = p.CFrame
		task.spawn(function()
			local t0 = os.clock()
			while p.Parent and root and root.Parent do
				local k = (os.clock() - t0) / 0.28
				if k >= 1 then
					break
				end
				p.CFrame = from:Lerp(root.CFrame * CFrame.new(0, 0.6, -5), k) + Vector3.new(0, 3 * math.sin(math.pi * k), 0)
				task.wait()
			end
			p:Destroy()
		end)
	end
end

-- he leans into the trolley, and goes under a shutter that is half down: bent over it, or without it on his back
local function joint(character: Model): Motor6D?
	local low = character:FindFirstChild("LowerTorso")
	local root = character:FindFirstChild("HumanoidRootPart")
	local j = (low and low:FindFirstChild("Root")) or (root and root:FindFirstChild("RootJoint"))
	return if j and j:IsA("Motor6D") then j else nil
end

local function rest()
	if me and me.joint and me.joint.Parent then
		me.joint.C0 = me.c0
	end
	if me then
		me.joint = nil
	end
end

function Room.pose(dt: number, cart: boolean): boolean -- true: he begins to slide
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not character or not root then
		return false
	end
	if not me.joint or not me.joint:IsDescendantOf(character) then
		rest()
		me.joint = joint(character)
		me.c0 = me.joint and me.joint.C0
		if not me.joint then
			return false
		end
	end
	local x, z = D.own(root.Position)
	local gap = math.huge
	for _, d in me.doors do
		if not d.shut and (if d.byX then math.abs(x - d.x) < 3 and math.abs(z - d.z) < d.half else math.abs(z - d.z) < 3 and math.abs(x - d.x) < d.half) then
			gap = d.gap
		end
	end
	local want = if cart then (if gap < 6.2 then 0.9 else 0.16) elseif gap < 5.6 then 1.45 else 0
	local began = not cart and want > 1 and me.lean < 0.5 and not me.slid
	me.slid = want > 1
	me.lean += (want - me.lean) * math.min(1, dt * 12)
	local a = me.lean
	local flat = math.max(0, a - 0.9) / 0.55 -- (on his back: down to the floor)
	me.joint.C0 = CFrame.new(0, -1.9 * flat - 0.5 * math.min(1, a), 0) * CFrame.Angles(if cart then -a else a, 0, 0) * me.c0
	return began
end

function Room.stop()
	if me then
		rest()
		me.folder:Destroy()
		me = nil
	end
end

return Room
