--!strict
--[[
	Outfits (shared, 2 Jan 2027): real 3D gear worn over the work clothes, first the patrol of our made-up "MM Police" (after the
	owner's clip of the Burmese roleplayers). Shirt and trousers: server/WorkWear, which calls this and takes it off again.
		Outfits.wear(character, rank)   the gear of this rank from ReplicatedStorage.WorkKit.Outfit37
		Outfits.remove(character)       gear off, his own hat and hair back
		Outfits.pieces(character, rank) the pieces alone, for the driver in a car (client/DriverBody seats him by hand)
	Works on R15 and R6. Each piece grows with the body part it sits on. Nothing is saved.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Outfits = {}

-- from this rank on he wears these
Outfits.Gear = {
	[1] = { "Hat", "Belt", "Vest" },
	[3] = { "Hat", "Belt", "Vest", "LegHolster", "Glasses" },
	[5] = { "Hat", "Belt", "Vest", "LegHolster", "Glasses", "Scarf" },
} :: { [number]: { string } }

-- on = the body part; centre = from that part's middle to the middle of the mesh's box (studs, standard block body, -Z = front); size = the mesh
Outfits.Pieces = {
	Hat = { on = "Head", centre = Vector3.new(0.1172, 0.4216, 0), size = Vector3.new(2.2856, 0.6705, 2.26) }, -- 918 triangles
	Glasses = { on = "Head", centre = Vector3.new(0, 0.0375, -0.0661), size = Vector3.new(1.4804, 0.305, 1.3722) }, -- 386 triangles
	Scarf = { on = "Torso", centre = Vector3.new(-0.0014, 0.9458, -0.0002), size = Vector3.new(1.4842, 0.4917, 1.4909) }, -- 304 triangles
	Vest = { on = "Torso", centre = Vector3.new(0.0697, 0.4002, -0.0801), size = Vector3.new(2.2853, 2.0804, 1.6901) }, -- 2482 triangles
	Belt = { on = "Waist", centre = Vector3.new(0, -0.1361, 0.0082), size = Vector3.new(2.212, 0.6278, 1.7012) }, -- 1290 triangles
	LegHolster = { on = "RightLeg", centre = Vector3.new(0.1249, 0.531, -0.0191), size = Vector3.new(1.4432, 1.147, 1.2317) }, -- 626 triangles
} :: { [string]: { on: string, centre: Vector3, size: Vector3 } }

type Worn = { folder: Folder, hidden: { [BasePart]: number }, decals: { [Decal]: number } }
local worn: { [Model]: Worn } = setmetatable({}, { __mode = "k" }) :: any

local function part(body: Model, name: string): BasePart?
	local p = body:FindFirstChild(name)
	return if p and p:IsA("BasePart") then p else nil
end
local function attY(p: BasePart, name: string, other: number): number
	local a = p:FindFirstChild(name)
	return if a and a:IsA("Attachment") then a.Position.Y else other
end
local function lim(v: number): number
	return math.clamp(v, 0.6, 1.8)
end

-- how big his head looks next to the standard 1.2 block
local function headScale(head: BasePart): Vector3
	if head:IsA("MeshPart") then
		return Vector3.new(lim(head.Size.X / 1.2), lim(head.Size.Y / 1.2), lim(head.Size.Z / 1.2))
	end
	local m = head:FindFirstChildOfClass("SpecialMesh")
	local k = if m and m.MeshType == Enum.MeshType.Head then lim(head.Size.Y * m.Scale.Y / 1.2) else lim(head.Size.Y)
	return Vector3.new(k, k, k)
end

-- the body part a place means on this body, the middle of the block body's part seen from it, and the scale
local function seat(body: Model, on: string): (BasePart?, Vector3, Vector3)
	if on == "Head" then
		local head = part(body, "Head")
		return head, Vector3.zero, if head then headScale(head) else Vector3.one
	end
	local upper = part(body, "UpperTorso")
	if not upper then -- R6
		local torso = part(body, "Torso")
		local s = if torso then Vector3.new(lim(torso.Size.X / 2), lim(torso.Size.Y / 2), lim(torso.Size.Z)) else Vector3.one
		if on == "RightLeg" then
			local leg = part(body, "Right Leg")
			return leg, Vector3.zero, if leg then Vector3.new(lim(leg.Size.X), lim(leg.Size.Y / 2), lim(leg.Size.Z)) else s
		end
		return torso, if on == "Waist" then Vector3.new(0, -0.8 * s.Y, 0) else Vector3.zero, s
	end
	local tall = lim(upper.Size.Y / 1.6)
	if on == "Torso" then -- the block torso's middle is 0.6 over the waist joint
		return upper, Vector3.new(0, attY(upper, "WaistRigAttachment", -0.8 * tall) + 0.6 * tall, 0), Vector3.new(lim(upper.Size.X / 2), tall, lim(upper.Size.Z))
	elseif on == "Waist" then
		local lower = part(body, "LowerTorso")
		return lower, Vector3.zero, if lower then Vector3.new(lim(lower.Size.X / 2), tall, lim(lower.Size.Z)) else Vector3.one
	end
	local leg = part(body, "RightUpperLeg") -- the block leg's middle is 1 under the hip joint
	return leg, if leg then Vector3.new(0, attY(leg, "RightHipRigAttachment", 0.421 * tall) - tall, 0) else Vector3.zero, if leg then Vector3.new(lim(leg.Size.X), tall, lim(leg.Size.Z)) else Vector3.one
end

-- would this hair come through the crown of the hat? (its box, seen from the head; under the brim everything may stay)
local function through(handle: BasePart, head: BasePart, s: Vector3): boolean
	local at, h = head.CFrame:ToObjectSpace(handle.CFrame), handle.Size / 2
	local r, u, l = at.RightVector, at.UpVector, at.LookVector
	local function reach(x: number, y: number, z: number): number
		return math.abs(x) * h.X + math.abs(y) * h.Y + math.abs(z) * h.Z
	end
	local top = at.Y + reach(r.Y, u.Y, l.Y)
	if top < 0.2 * s.Y then
		return false
	end
	return top > 0.7 * s.Y or math.abs(at.X) + reach(r.X, u.X, l.X) > 0.7 * s.X or math.abs(at.Z) + reach(r.Z, u.Z, l.Z) > 0.7 * s.Z
end

local function hide(w: Worn, accessory: Accessory)
	for _, x in accessory:GetDescendants() do
		if x:IsA("BasePart") then
			w.hidden[x] = x.Transparency
			x.Transparency = 1
		elseif x:IsA("Decal") then
			w.decals[x] = x.Transparency
			x.Transparency = 1
		end
	end
end

function Outfits.remove(character: Model)
	local w = worn[character]
	worn[character] = nil
	if not w then
		return
	end
	w.folder:Destroy()
	for p, t in w.hidden do
		p.Transparency = t
	end
	for d, t in w.decals do
		d.Transparency = t
	end
end

export type Piece = { part: MeshPart, to: BasePart, at: CFrame }
-- the gear of this rank as loose pieces: what it is, the body part it sits on, and where from there. nil = none for this rank
function Outfits.pieces(character: Model, rank: number): { Piece }?
	local root = ReplicatedStorage:FindFirstChild("WorkKit")
	local kit = root and root:FindFirstChild("Outfit37")
	local gear: { string }? = nil
	for r = rank, 1, -1 do
		gear = gear or Outfits.Gear[r]
	end
	if not gear or not kit then
		return nil
	end
	local list: { Piece } = {}
	for _, id in gear do
		local src, P = kit:FindFirstChild(id), Outfits.Pieces[id]
		local to, mid, s = seat(character, P.on)
		if src and src:IsA("MeshPart") and to then
			local c = src:Clone()
			c.Name, c.Size = id, P.size * s
			c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery, c.Massless = false, false, false, false, true
			c.CastShadow = id == "Hat" or id == "Vest"
			-- (the importer turns a mesh round: its front is +Z)
			table.insert(list, { part = c, to = to, at = CFrame.new(mid + P.centre * s) * CFrame.Angles(0, math.pi, 0) })
		end
	end
	return list
end

-- true = it is on
function Outfits.wear(character: Model, rank: number): boolean
	local list = Outfits.pieces(character, rank)
	if not list then
		return false
	end
	Outfits.remove(character)
	local folder = Instance.new("Folder")
	folder.Name = "Outfit37"
	local w: Worn = { folder = folder, hidden = {}, decals = {} }
	worn[character] = w
	local hat = false
	for _, x in list do
		x.part.CFrame = x.to.CFrame * x.at
		local j = Instance.new("Weld")
		j.Part0, j.Part1, j.C0 = x.to, x.part, x.at
		j.Parent = x.part
		x.part.Parent = folder
		hat = hat or x.part.Name == "Hat"
	end
	folder.Parent = character
	local head = part(character, "Head")
	if hat and head then
		local s = headScale(head)
		for _, x in character:GetChildren() do
			if x:IsA("Accessory") then
				local handle = x:FindFirstChild("Handle")
				if x.AccessoryType == Enum.AccessoryType.Hat or (x.AccessoryType == Enum.AccessoryType.Hair and handle and handle:IsA("BasePart") and through(handle, head, s)) then
					hide(w, x)
				end
			end
		end
	end
	return true
end

return Outfits
