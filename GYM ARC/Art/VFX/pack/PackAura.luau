-- PackAura (ReplicatedStorage.Shared.VFX.PackAura), 25 Dec 2026. Client only. A few layers of the bought VFX pack on top of
-- an aura's own look (AuraVFX / LoadedAura stay as they are; mesh parts stay the main thing). Same handle as they have:
--   PackAura.Build(character, look, main, hot, { others }) -> :SetPower(0..1) / :SetLOD(0, 1, 2) / :Burst() / :Destroy()
-- AuraClient keeps it in the entry's `prestige` slot. The ladder: a higher tier has more layers and more pieces.
-- Everything is born between the feet and the shoulders and drawn BEHIND the body: face, clothes and hands stay clear.
-- Far away or "Others' Auras" off: nothing. Phones: half for you, none for others (AuraClient). Reduced Motion: none.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local PackAura = {}
local C = Color3.fromRGB

-- the pieces (picture, flipbook grid, how it moves), numbers from the pack; size in studs on a body 5 studs tall
local K = {
	dots   = { tex = 10953167939, life = { 0.6, 1.2 }, speed = { 1, 4 }, spread = 25, size = { { 0, 0.5 }, { 1, 0 } }, le = 1, br = 2 },
	embers = { tex = 87442265401764, life = { 0.7, 1.2 }, speed = { 2.5, 5 }, spread = 14, size = { { 0, 0 }, { 0.3, 0.7 }, { 1, 0 } }, le = 1, br = 2 },
	star   = { tex = 13768810492, life = { 0.8, 1.3 }, speed = { 1.5, 3.5 }, spread = 30, size = { { 0, 0 }, { 0.4, 0.95 }, { 1, 0 } }, le = 1, br = 2.5 },
	glint  = { tex = 15580440964, life = { 0.35, 0.6 }, speed = { 0, 0.5 }, spread = 180, size = { { 0, 0 }, { 0.4, 1.3 }, { 1, 0 } }, le = 1, br = 2 },
	cube   = { tex = 9470888178, life = { 1, 1.5 }, speed = { 2, 4 }, spread = 20, spin = 60, size = { { 0, 0 }, { 0.3, 0.42 }, { 1, 0 } }, le = 0.6, br = 1.6 },
	smoke  = { tex = 12585595946, grid = 4, life = { 0.8, 1.2 }, speed = { 1, 2 }, spread = 15, spinAt = 180, size = { { 0, 1.4 }, { 1, 2.8 } }, fade = { { 0, 1 }, { 0.3, 0.4 }, { 1, 1 } }, le = 0.8, br = 1.2 },
	bolt   = { tex = 18833071284, grid = 4, life = { 0.3, 0.6 }, speed = { 0, 0 }, spinAt = 180, lock = true, size = { { 0, 2.4 }, { 1, 2.6 } }, le = 1, br = 3 },
	ring   = { tex = 13780092154, grid = 4, life = { 0.35, 0.7 }, speed = { 0, 0 }, spinAt = 180, lock = true, size = { { 0, 3 }, { 1, 3.2 } }, le = 1, br = 2 },
	coin   = { tex = 95651694133348, grid = 4, life = { 1, 1.5 }, speed = { 3, 5 }, spread = 12, size = { { 0, 0 }, { 0.2, 0.55 }, { 0.8, 0.5 }, { 1, 0 } }, le = 0, br = 1.6 },
	ray    = { tex = 11200374925, life = { 0.5, 0.8 }, speed = { 6, 11 }, spread = 4, along = true, size = { { 0, 0.4 }, { 0.4, 1.9 }, { 1, 0 } }, fade = { { 0, 0.6 }, { 0.4, 0.1 }, { 1, 1 } }, le = 1, br = 2.5 },
}
PackAura.Kinds = K

-- { piece, per second at full power, colour ("main", "hot" or its own), size x }
PackAura.Looks = {
	ember         = { { "embers", 9, "main", 1.5 }, { "smoke", 3, C(255, 110, 40) } },
	frost         = { { "star", 8, "hot", 1.2 }, { "smoke", 3, C(120, 190, 255) } },
	storm         = { { "bolt", 6, "hot", 1.2 }, { "dots", 9, "main" } },
	toxic         = { { "smoke", 6, "main", 1.1 }, { "dots", 9, "hot" } },
	shadow        = { { "ring", 5, C(120, 90, 190) }, { "smoke", 6, C(70, 50, 110) }, { "dots", 9, "hot" } },
	golden        = { { "coin", 4, C(255, 205, 70), 0.75 }, { "smoke", 7, "main", 1.1 }, { "glint", 7, "hot" }, { "dots", 3, "hot" } },
	forged        = { { "bolt", 7, "hot" }, { "smoke", 7, C(255, 110, 30), 1.2 }, { "embers", 12, C(255, 150, 60), 1.4 }, { "glint", 5, "hot" } },
	gemstone      = { { "cube", 9, "main", 1.3 }, { "cube", 6, C(110, 215, 255), 1.1 }, { "smoke", 6, "main" }, { "star", 9, "hot" } },
	elemental     = { { "smoke", 8, C(255, 100, 30), 1.3 }, { "smoke", 6, C(60, 130, 255), 1.3 }, { "bolt", 6, C(150, 220, 255), 1.2 }, { "embers", 12, C(255, 150, 60), 1.3 }, { "star", 8, C(170, 230, 255) } },
	living_legend = { { "ray", 14, "main", 1.2 }, { "smoke", 7, "main", 1.3 }, { "star", 10, "hot", 1.2 }, { "glint", 6, "hot", 1.2 }, { "dots", 6, "main" } },
	diamond_star  = { { "ring", 6, "main", 1.1 }, { "cube", 9, "hot", 1.3 }, { "ray", 9, "main" }, { "star", 10, "hot", 1.2 }, { "smoke", 5, C(180, 140, 255) } },
}

local function baseOf(look: string): string return string.match(look, "^(.-)@") or look end
function PackAura.Has(look: any): boolean
	return type(look) == "string" and PackAura.Looks[baseOf(look)] ~= nil
end

local function keys(list, scale: number)
	local k = {}
	for _, p in ipairs(list) do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2] * scale)) end
	return NumberSequence.new(k)
end
local OPEN = { { 0, 1 }, { 0.2, 0 }, { 0.75, 0.1 }, { 1, 1 } }

local Handle = {}
Handle.__index = Handle

function PackAura.Build(character: Model, look: string, main: Color3, hot: Color3, opts: { others: boolean? }?)
	local layers = PackAura.Looks[baseOf(look)]
	local root = character:FindFirstChild("HumanoidRootPart")
	if not layers or not root then return nil end
	local tinted = string.find(look, "@", 1, true) ~= nil -- (a STYLE colour: every layer takes it)
	local others = opts ~= nil and opts.others == true
	local ext = character:GetExtentsSize()
	local s = math.clamp(ext.Y / 5, 0.6, 1.9)
	local box = Instance.new("Part")
	box.Name = "PackAura"
	box.Transparency = 1
	box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow, box.Massless = false, false, false, false, true
	box.Size = Vector3.new(math.clamp(ext.X * 0.8, 1, 5 * s) + 1.2, ext.Y * 0.62, math.clamp(ext.Z * 0.8, 1, 3 * s) + 0.8)
	box.CFrame = root.CFrame * CFrame.new(0, -ext.Y * 0.12, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = root, box
	weld.Parent = box
	local folder = workspace:FindFirstChild("AuraLocal")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "AuraLocal"
		folder.Parent = workspace
	end
	box.Parent = folder

	local share = if others then 0.5 else 1
	local okL, LowEnd = pcall(require, Shared.LowEnd)
	local low = okL and LowEnd.IsLowEnd()
	if low then share *= 0.5 end
	local behind = -(math.clamp(ext.Z, 1, 3 * s) + 0.7)
	local self = setmetatable({ box = box, layers = {}, power = 0, lod = 0, share = share }, Handle)
	for i, L in ipairs(layers) do
		local k = K[L[1]]
		local color = if L[3] == "main" or tinted and L[3] ~= "hot" then main elseif L[3] == "hot" then hot else L[3]
		local e = Instance.new("ParticleEmitter")
		e.Name = L[1]
		e.Rate = 0
		e.Texture = "rbxassetid://" .. string.format("%d", k.tex)
		e.LightInfluence, e.LightEmission, e.Brightness = 0, k.le, k.br
		e.Color = ColorSequence.new(color)
		e.Size = keys(k.size, s * (L[4] or 1))
		e.Transparency = keys(k.fade or OPEN, 1)
		e.Lifetime = NumberRange.new(k.life[1], k.life[2])
		e.Speed = NumberRange.new(k.speed[1] * s, k.speed[2] * s)
		e.SpreadAngle = Vector2.new(k.spread or 0, k.spread or 0)
		e.EmissionDirection = Enum.NormalId.Top
		e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		e.LockedToPart = k.lock == true
		if k.spinAt then e.Rotation = NumberRange.new(-k.spinAt, k.spinAt) end
		if k.spin then e.RotSpeed = NumberRange.new(-k.spin, k.spin) end
		if k.along then
			e.Orientation = Enum.ParticleOrientation.VelocityParallel
			e.Rotation = NumberRange.new(90)
		end
		if k.grid == 4 then
			e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		end
		e.ZOffset = behind - i * 0.05
		if low then e:SetAttribute("MobileRate", L[2]) end -- (already halved here: MobilePerfClient must not halve it again)
		e.Parent = box
		table.insert(self.layers, { e = e, full = L[2] })
	end
	self:SetPower(0.15)
	return self
end

function Handle:_apply()
	local okT, Theme = pcall(require, Shared.UI.Theme)
	local calm = okT and Theme.ReducedMotion and Theme.ReducedMotion() or false
	local k = (0.45 + 0.55 * self.power) * self.share * (if self.lod == 1 then 0.4 else 1)
	for i, L in ipairs(self.layers) do
		local on = not calm and (self.lod == 0 or self.lod == 1 and i <= 2)
		L.e.Rate = if on then L.full * k else 0
	end
end
function Handle:SetPower(p: number)
	self.power = math.clamp(p, 0, 1)
	self:_apply()
end
function Handle:SetLOD(lod: number)
	if lod == self.lod then return end
	self.lod = lod
	self:_apply()
end
function Handle:Burst()
	for _, L in ipairs(self.layers) do if L.e.Rate > 0 then L.e:Emit(2) end end
end
function Handle:Destroy()
	self.box:Destroy()
end

return PackAura
