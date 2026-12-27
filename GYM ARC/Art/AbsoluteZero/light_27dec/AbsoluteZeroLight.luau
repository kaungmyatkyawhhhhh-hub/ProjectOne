-- AbsoluteZeroLight (27 Dec 2026). CLIENT ONLY. The limited set after North Star, as light alone: no part you can see, no mesh, nothing on the
-- floor, no lamp (owner, 26 Dec: "auras ... just light and effects"). Every other aura rises; this one is cold: it sinks, and it stops.
-- Build(character, look, { others }) -> :SetPower(0..1) / :SetLOD(0 full, 1 no particles, 2 off) / :Burst(big) / :Destroy()
-- No script runs per frame: beams scroll and particles move in the engine, the slow sway is a tween.
-- Everything stands in the body's own middle and is DRAWN behind it (ZOffset), so face, hair and clothes stay clear from the front and the back.
-- Numbers come from looks.py (make_luau.py): change them there.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AZ = {}
AZ.__index = AZ
AZ.Looks = {
	wings = {
		{ kind = "b", name = "flow1L", tex = "rbxassetid://127491416628606", pts = { { -0.8, 6.4, 2.2 }, { -2, 12.4, 2.6 }, { -7, 17, 2.6 }, { -12.6, 12.6, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.39, tile = 10, br = 3.2, sway = { 0.35, 6, 0.45 } },
		{ kind = "b", name = "core1L", tex = "rbxassetid://11200374925", pts = { { -0.8, 6.4, 2.2 }, { -2, 12.4, 2.6 }, { -7, 17, 2.6 }, { -12.6, 12.6, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 6, 0.45 } },
		{ kind = "b", name = "flow2L", tex = "rbxassetid://127491416628606", pts = { { -0.8, 6.2, 2.2 }, { -2.4, 11, 2.6 }, { -7.4, 14, 2.6 }, { -11.6, 8.6, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.42, tile = 10, br = 3.2, sway = { 0.35, 6.7, 0.45 } },
		{ kind = "b", name = "core2L", tex = "rbxassetid://11200374925", pts = { { -0.8, 6.2, 2.2 }, { -2.4, 11, 2.6 }, { -7.4, 14, 2.6 }, { -11.6, 8.6, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 6.7, 0.45 } },
		{ kind = "b", name = "flow3L", tex = "rbxassetid://127491416628606", pts = { { -0.8, 6, 2.2 }, { -2.6, 9.6, 2.6 }, { -7, 11, 2.6 }, { -9.8, 5.2, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.45, tile = 10, br = 3.2, sway = { 0.35, 7.4, 0.45 } },
		{ kind = "b", name = "core3L", tex = "rbxassetid://11200374925", pts = { { -0.8, 6, 2.2 }, { -2.6, 9.6, 2.6 }, { -7, 11, 2.6 }, { -9.8, 5.2, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 7.4, 0.45 } },
		{ kind = "b", name = "core4L", tex = "rbxassetid://11200374925", pts = { { -0.8, 5.8, 2.2 }, { -2.6, 8, 2.6 }, { -5.8, 8.2, 2.6 }, { -7.2, 2.8, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 8.1, 0.45 } },
		{ kind = "b", name = "softL", tex = "rbxassetid://135372379751880", pts = { { -0.8, 6, 2.4 }, { -2.4, 12, 2.8 }, { -7.4, 14.5, 2.8 }, { -10.5, 8, 2.2 } }, width = { 3, 9 }, color = { { 40, 110, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.3, 0.35 }, { 0.6, 0.2 }, { 1, 1 } }, speed = 0.2, tile = 13, br = 3.5, sway = { 0.4, 8, 0.4 } },
		{ kind = "b", name = "flow1R", tex = "rbxassetid://127491416628606", pts = { { 0.8, 6.4, 2.2 }, { 2, 12.4, 2.6 }, { 7, 17, 2.6 }, { 12.6, 12.6, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.39, tile = 10, br = 3.2, sway = { 0.35, 6, 0.45 } },
		{ kind = "b", name = "core1R", tex = "rbxassetid://11200374925", pts = { { 0.8, 6.4, 2.2 }, { 2, 12.4, 2.6 }, { 7, 17, 2.6 }, { 12.6, 12.6, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 6, 0.45 } },
		{ kind = "b", name = "flow2R", tex = "rbxassetid://127491416628606", pts = { { 0.8, 6.2, 2.2 }, { 2.4, 11, 2.6 }, { 7.4, 14, 2.6 }, { 11.6, 8.6, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.42, tile = 10, br = 3.2, sway = { 0.35, 6.7, 0.45 } },
		{ kind = "b", name = "core2R", tex = "rbxassetid://11200374925", pts = { { 0.8, 6.2, 2.2 }, { 2.4, 11, 2.6 }, { 7.4, 14, 2.6 }, { 11.6, 8.6, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 6.7, 0.45 } },
		{ kind = "b", name = "flow3R", tex = "rbxassetid://127491416628606", pts = { { 0.8, 6, 2.2 }, { 2.6, 9.6, 2.6 }, { 7, 11, 2.6 }, { 9.8, 5.2, 2 } }, width = { 1.2, 4.2 }, color = { { 120, 205, 255 }, { 120, 205, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.55 }, { 0.45, 0.1 }, { 0.75, 0.25 }, { 1, 1 } }, speed = 0.45, tile = 10, br = 3.2, sway = { 0.35, 7.4, 0.45 } },
		{ kind = "b", name = "core3R", tex = "rbxassetid://11200374925", pts = { { 0.8, 6, 2.2 }, { 2.6, 9.6, 2.6 }, { 7, 11, 2.6 }, { 9.8, 5.2, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 7.4, 0.45 } },
		{ kind = "b", name = "core4R", tex = "rbxassetid://11200374925", pts = { { 0.8, 5.8, 2.2 }, { 2.6, 8, 2.6 }, { 5.8, 8.2, 2.6 }, { 7.2, 2.8, 2 } }, width = { 4.5, 4.5 }, color = { { 235, 248, 255 }, { 235, 248, 255 }, { 120, 205, 255 }, { 165, 95, 255 } }, alpha = { { 0, 0.5 }, { 0.3, 0 }, { 1, 0 } }, speed = 0, tile = 0, br = 3.5, sway = { 0.35, 8.1, 0.45 } },
		{ kind = "b", name = "softR", tex = "rbxassetid://135372379751880", pts = { { 0.8, 6, 2.4 }, { 2.4, 12, 2.8 }, { 7.4, 14.5, 2.8 }, { 10.5, 8, 2.2 } }, width = { 3, 9 }, color = { { 40, 110, 255 }, { 40, 110, 255 }, { 165, 95, 255 } }, alpha = { { 0, 1 }, { 0.3, 0.35 }, { 0.6, 0.2 }, { 1, 1 } }, speed = 0.2, tile = 13, br = 3.5, sway = { 0.4, 8, 0.4 } },
		{ kind = "p", name = "dust", tex = "rbxassetid://13768810492", at = "body", box = { 20, 9, 3 }, rate = 4, life = { 2.6, 4.2 }, size = { { 0, 0 }, { 0.12, 0.7 }, { 0.2, 0.32 }, { 0.8, 0.28 }, { 0.9, 0.65 }, { 1, 0 } }, alpha = { { 0, 1 }, { 0.1, 0 }, { 0.85, 0.05 }, { 1, 1 } }, color = { 235, 248, 255 }, speed = { 0, 0.05 }, br = 3, off = { 0, 4.1, 0 } },
	},
	crown = {
		{ kind = "b", name = "softM", tex = "rbxassetid://135372379751880", pts = { { 0, 4, 2 }, { 0, 7, 2 }, { 0, 10, 2 }, { 0, 15, 2 } }, width = { 6, 10 }, color = { { 120, 205, 255 }, { 40, 110, 255 }, { 130, 90, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.1 }, { 0.5, 0.2 }, { 1, 1 } }, speed = -0.12, tile = 15, br = 4, sway = { 0.8, 11 } },
		{ kind = "b", name = "softL", tex = "rbxassetid://135372379751880", pts = { { -1.5, 4, 2 }, { -4.5, 6, 2 }, { -6, 9, 2 }, { -9, 13, 2 } }, width = { 4, 9 }, color = { { 120, 205, 255 }, { 40, 110, 255 }, { 130, 90, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.1 }, { 0.5, 0.2 }, { 1, 1 } }, speed = -0.14, tile = 13, br = 4, sway = { 1, 8 } },
		{ kind = "b", name = "outL", tex = "rbxassetid://127491416628606", pts = { { -1.8, 4, 2.2 }, { -5.5, 5.6, 2.6 }, { -6, 8.6, 2.6 }, { -9.5, 12.8, 2.2 } }, width = { 2, 6 }, color = { { 235, 248, 255 }, { 120, 205, 255 }, { 40, 110, 255 } }, alpha = { { 0, 1 }, { 0.2, 0 }, { 0.6, 0 }, { 1, 1 } }, speed = -0.34, tile = 10, br = 4.5, sway = { 1, 7 } },
		{ kind = "b", name = "inL", tex = "rbxassetid://127491416628606", pts = { { -0.8, 4, 2.2 }, { -3, 6, 2.6 }, { -2.8, 9.5, 2.6 }, { -4.4, 15, 2.2 } }, width = { 2, 5.4 }, color = { { 235, 248, 255 }, { 120, 205, 255 }, { 130, 90, 255 } }, alpha = { { 0, 1 }, { 0.2, 0 }, { 0.6, 0 }, { 1, 1 } }, speed = -0.26, tile = 10, br = 4.5, sway = { 1, 9 } },
		{ kind = "b", name = "softR", tex = "rbxassetid://135372379751880", pts = { { 1.5, 4, 2 }, { 4.5, 6, 2 }, { 6, 9, 2 }, { 9, 13, 2 } }, width = { 4, 9 }, color = { { 120, 205, 255 }, { 40, 110, 255 }, { 130, 90, 255 } }, alpha = { { 0, 1 }, { 0.2, 0.1 }, { 0.5, 0.2 }, { 1, 1 } }, speed = -0.14, tile = 13, br = 4, sway = { 1, 10 } },
		{ kind = "b", name = "outR", tex = "rbxassetid://127491416628606", pts = { { 1.8, 4, 2.2 }, { 5.5, 5.6, 2.6 }, { 6, 8.6, 2.6 }, { 9.5, 12.8, 2.2 } }, width = { 2, 6 }, color = { { 235, 248, 255 }, { 120, 205, 255 }, { 40, 110, 255 } }, alpha = { { 0, 1 }, { 0.2, 0 }, { 0.6, 0 }, { 1, 1 } }, speed = -0.3, tile = 10, br = 4.5, sway = { 1, 8 } },
		{ kind = "b", name = "inR", tex = "rbxassetid://127491416628606", pts = { { 0.8, 4, 2.2 }, { 3, 6, 2.6 }, { 2.8, 9.5, 2.6 }, { 4.4, 15, 2.2 } }, width = { 2, 5.4 }, color = { { 235, 248, 255 }, { 120, 205, 255 }, { 130, 90, 255 } }, alpha = { { 0, 1 }, { 0.2, 0 }, { 0.6, 0 }, { 1, 1 } }, speed = -0.22, tile = 10, br = 4.5, sway = { 1, 10 } },
		{ kind = "p", name = "dust", tex = "rbxassetid://13768810492", at = "body", box = { 12, 9, 3 }, rate = 3, life = { 2.6, 4.2 }, size = { { 0, 0 }, { 0.12, 0.7 }, { 0.2, 0.32 }, { 0.8, 0.28 }, { 0.9, 0.65 }, { 1, 0 } }, alpha = { { 0, 1 }, { 0.1, 0 }, { 0.85, 0.05 }, { 1, 1 } }, color = { 235, 248, 255 }, speed = { 0, 0.05 }, br = 3 },
	},
}

AZ.At = { sh = { 2.7, 6.7, 0.3 }, back = { 0, 6, 1 }, body = { 0, 4.4, 0.3 }, head = { 0, 7.8, 0 }, feet = { 0, 0.3, 0 } }
local REF = { h = 8, w = 8.3 } -- the body looks.py was drawn on (full size)

local function seq(list, scale: number)
	local k = {}
	for _, p in ipairs(list) do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2] * scale)) end
	return NumberSequence.new(k)
end
local function rgb(c) -- one colour, or several from the start to the end of the light
	if type(c[1]) ~= "table" then return ColorSequence.new(Color3.fromRGB(c[1], c[2], c[3])) end
	local k = {}
	for i, q in ipairs(c) do table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#c - 1), Color3.fromRGB(q[1], q[2], q[3]))) end
	return ColorSequence.new(k)
end

local function measure(character: Model, root: BasePart): (number, number, number)
	local low, high, wide = math.huge, -math.huge, 0
	for _, p in ipairs(character:GetChildren()) do
		if p:IsA("BasePart") and p ~= root then
			local q = root.CFrame:PointToObjectSpace(p.Position)
			if string.find(p.Name, "Foot") then low = math.min(low, q.Y - p.Size.Y / 2) end
			if p.Name == "Head" then high = math.max(high, q.Y + p.Size.Y / 2) end
			if string.find(p.Name, "UpperArm") then wide = math.max(wide, math.abs(q.X) + p.Size.X / 2) end
		end
	end
	if low == math.huge or high == -math.huge then return -3, 5, 4 end
	return low, high - low, math.max(wide * 2, 2)
end

local function emitter(L, box: BasePart, sy: number, sz: number, z: number, sd: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name, e.Texture = L.name, L.tex
	e.LightInfluence, e.LightEmission, e.Brightness = 0, 1, L.br or 1
	e.Color, e.Size, e.Transparency = rgb(L.color), seq(L.size, sz), seq(L.alpha, 1)
	if L.squash then e.Squash = NumberSequence.new(L.squash) end
	e.Lifetime = NumberRange.new(L.life[1], L.life[2])
	local v = L.speed or { 0, 0 }
	e.Speed = NumberRange.new(v[1] * sy, v[2] * sy)
	e.SpreadAngle = Vector2.new(L.spread or 0, L.spread or 0)
	local a = L.accel
	if a then e.Acceleration = Vector3.new(a[1], a[2] * sy, a[3]) end
	e.Drag = L.drag or 0
	e.EmissionDirection = Enum.NormalId.Top
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	if L.rot then e.Rotation = NumberRange.new(-L.rot, L.rot) end
	if L.grid then
		e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	end
	e.ZOffset, e.Rate = z, 0
	e.Parent = box
	return e
end

function AZ.Has(look: any): boolean return AZ.Looks[look] ~= nil end

function AZ.Build(character: Model, look: string, opts: { others: boolean? }?)
	local def, root = AZ.Looks[look], character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not def or not root then return nil end
	local low, tall, wide = measure(character, root)
	local sx, sy = wide / REF.w, tall / REF.h
	sx = math.max(sx, sy * 0.8) -- (NOT looked at yet: on a small body the wings were narrow and looked like a fountain)
	local sz = (sx + sy) / 2
	local folder = workspace:FindFirstChild("AuraLocal") or Instance.new("Folder")
	folder.Name = "AuraLocal"
	folder.Parent = workspace
	local holder = Instance.new("Model")
	holder.Name = "AbsoluteZeroLight"
	local self = setmetatable({ holder = holder, emit = {}, beams = {}, tweens = {}, bursts = {}, power = 0.15, lod = 0, others = opts ~= nil and opts.others == true }, AZ)
	local okL, LowEnd = pcall(function() return (require :: any)(ReplicatedStorage.Shared.LowEnd) end)
	self.weak = okL and LowEnd.IsLowEnd() or false
	local torso = character:FindFirstChild("UpperTorso") :: BasePart?
	local behind = -((if torso then torso.Size.Z else 2) / 2 + 2.2 * sx) -- drawn this far behind where it stands
	local function at(p): Vector3 return Vector3.new(p[1] * sx, low + p[2] * sy, p[3] * sx * 0.35) end
	local function part(cf: CFrame, size: Vector3): BasePart
		local b = Instance.new("Part")
		b.Name, b.Transparency, b.Size = "AZ", 1, size
		b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow, b.Massless = false, false, false, false, true
		b.CFrame = root.CFrame * cf
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = root, b, b
		b.Parent = holder
		return b
	end
	local core = part(CFrame.new(), Vector3.one)
	for i, L in ipairs(def) do
		if L.kind == "p" then
			local A, o, bx = AZ.At[L.at], L.off or { 0, 0, 0 }, L.box
			for _, sd in ipairs(if L.at == "sh" then { -1, 1 } else { 1 }) do
				local d = L.dir or { 0, 1, 0 }
				local up = Vector3.new(d[1] * sd, d[2], d[3]).Unit
				local pos = at({ sd * (A[1] + o[1]), A[2] + o[2], A[3] + o[3] })
				local right = up:Cross(Vector3.zAxis).Unit
				-- (the box leans with the throw: its top looks where the particles go)
				local b = part(CFrame.fromMatrix(pos, right, up), Vector3.new(bx[1] * sx, bx[2] * sy, bx[3] * sx))
				local e = emitter(L, b, sy, sz, behind - i * 0.05, sd)
				if self.weak then e:SetAttribute("MobileRate", L.rate) end -- (halved here already: MobilePerfClient must not do it again)
				table.insert(self.emit, { e = e, full = L.rate })
			end
		else
			local p = L.pts
			local p0, p1, p2, p3 = at(p[1]), at(p[2]), at(p[3]), at(p[4])
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			local function aim(from: Vector3, to: Vector3, where: Vector3): CFrame
				local x = (to - from).Unit
				local z = x:Cross(Vector3.yAxis)
				z = if z.Magnitude < 0.05 then Vector3.zAxis else z.Unit
				return CFrame.fromMatrix(where, x, z:Cross(x), z)
			end
			a0.CFrame, a1.CFrame = aim(p0, p1, p0), aim(p2, p3, p3)
			a0.Parent, a1.Parent = core, core
			local b = Instance.new("Beam")
			b.Name, b.Texture = L.name, L.tex
			b.Attachment0, b.Attachment1 = a0, a1
			b.CurveSize0, b.CurveSize1 = (p1 - p0).Magnitude, (p3 - p2).Magnitude
			b.Width0, b.Width1 = L.width[1] * sz, L.width[2] * sz
			b.Segments, b.FaceCamera = if self.weak then 14 else 26, true
			if L.tile == 0 then -- (one picture from root to tip: the bright core of a feather)
				b.TextureMode, b.TextureLength, b.TextureSpeed = Enum.TextureMode.Stretch, 1, 0
			else
				b.TextureMode, b.TextureLength, b.TextureSpeed = Enum.TextureMode.Wrap, L.tile * sz, L.speed
			end
			b.LightInfluence, b.LightEmission, b.Brightness = 0, 1, L.br or 1
			b.Color, b.Transparency = rgb(L.color), seq(L.alpha, 1)
			b.ZOffset = behind - i * 0.05
			b.Parent = core
			table.insert(self.beams, { b = b, alpha = L.alpha })
			if L.sway then
				local info = TweenInfo.new(L.sway[2] / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
				local t = TweenService:Create(a1, info, { CFrame = a1.CFrame + Vector3.new(L.sway[1] * sx, (L.sway[3] or 0) * sy, 0) })
				a1.CFrame -= Vector3.new(L.sway[1] * sx, (L.sway[3] or 0) * sy, 0)
				t:Play()
				table.insert(self.tweens, t)
			end
		end
	end
	-- the rep: frost light flies out, stops dead in the air, hangs there, is gone
	local bb = part(CFrame.new(at({ 0, 5.2, 0 })), Vector3.new(3 * sx, 3 * sy, 1))
	for i, L in ipairs(AZ.Rep) do table.insert(self.bursts, { e = emitter(L, bb, sy, sz, behind - 1 - i * 0.05, 1), n = L.n, big = L.big }) end
	holder.Parent = folder
	self:_apply()
	return self
end

AZ.Rep = {
	{ name = "stop", tex = "rbxassetid://13768810492", life = { 1.1, 1.5 }, size = { { 0, 0.3 }, { 0.1, 1.1 }, { 0.75, 0.8 }, { 0.82, 1.3 }, { 1, 0 } }, alpha = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
		color = { 235, 248, 255 }, br = 2.5, speed = { 16, 34 }, spread = 180, drag = 9, n = 10, big = 22 },
	{ name = "veins", tex = "rbxassetid://7451831540", life = { 0.9, 1.2 }, size = { { 0, 1 }, { 0.1, 7 }, { 0.16, 8 }, { 1, 8.1 } }, alpha = { { 0, 0.2 }, { 0.1, 0.35 }, { 0.6, 0.6 }, { 1, 1 } },
		color = { 120, 205, 255 }, br = 1, rot = 180, n = 1, big = 2 },
}

function AZ:_apply()
	local okT, Theme = pcall(function() return (require :: any)(ReplicatedStorage.Shared.UI.Theme) end)
	local calm = okT and Theme.ReducedMotion and Theme.ReducedMotion() or false
	local k = (0.6 + 0.4 * self.power) * (if self.others then 0.5 else 1) * (if self.weak then 0.5 else 1)
	for _, x in ipairs(self.emit) do x.e.Rate = if calm or self.lod > 0 then 0 else x.full * k end
	for _, x in ipairs(self.beams) do x.b.Enabled = self.lod < 2 end
	self.calm = calm
end
function AZ:SetPower(p: number) self.power = math.clamp(p, 0, 1) self:_apply() end
function AZ:SetLOD(lod: number) if lod ~= self.lod then self.lod = lod self:_apply() end end
function AZ:Burst(big: boolean?)
	if self.lod > 0 or self.calm then return end
	for _, x in ipairs(self.bursts) do x.e:Emit(math.ceil((if big then x.big else x.n) * (if self.weak then 0.5 else 1))) end
end
function AZ:Destroy()
	for _, t in ipairs(self.tweens) do t:Cancel() end
	self.holder:Destroy()
end
return AZ
