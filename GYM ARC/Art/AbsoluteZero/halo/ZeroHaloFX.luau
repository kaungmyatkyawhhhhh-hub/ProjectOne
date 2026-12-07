-- ZeroHaloFX (ModuleScript, ReplicatedStorage.Shared.VFX.ZeroHaloFX). CLIENT ONLY. 8 Dec 2026, worker absolute-zero.
-- The ABSOLUTE ZERO HALO (limited wearable, Config/Limiteds "AbsoluteZeroHalo"): a jagged ice ring floating UPRIGHT behind
-- the head, face-on to the 3rd-person camera, so it reads across the gym (Blade Ball's back silhouettes sold best).
-- Mesh: Blender, from a sheet (vault GYM ARC/Art/AbsoluteZero/halo: sheet/, build_spec.json, build_halo.py, gate/GATE.md),
-- template ReplicatedStorage.GymAssets.AbsoluteZeroHaloVFX (11 MeshParts at the glb origin, ring face = +-Z).
-- Look: deep cyan see-through ice over a dim Neon core (depth, not milky), a white-hot inner rim, a Blender glow sprite behind.
-- Motion (never frozen): slow spin 12 deg/s, a 4.5 s breathe (+-2.5%), 3 chips orbit; CRITICAL rep = a 0.35 s flare (x1.22
-- and the core flashes) then it snaps back. Reduced Motion: half speed, no flare scale (the core still flashes).
-- LOD: past 60 studs only ring + long spikes + rim; past 140 nothing. Others: same look (it is the flex).
-- API: local h = ZeroHaloFX.Build(character, { others = bool }); h:Flare(); h:SetLOD(0..2); h:Destroy()
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local ZeroHaloFX = {}
ZeroHaloFX.__index = ZeroHaloFX
ZeroHaloFX.Glow = "rbxassetid://0" -- (set at install: Blender EEVEE ring glow, halo/render_glow.py)

local C = Color3.fromHex
local SP, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local LOOK = { -- piece -> { material, colour, transparency, lod (0 = always, 1 = near only) }
	AZH_Ring = { SP, C("#4FC3F7"), 0.32, 0 }, AZH_RingCore = { NEON, C("#8FE6FF"), 0.45, 1 },
	AZH_Rim = { NEON, C("#E8FCFF"), 0, 0 },
	AZH_SpikesLong = { SP, C("#4FC3F7"), 0.3, 0 }, AZH_SpikesLongCore = { NEON, C("#9BEBFF"), 0.4, 1 },
	AZH_SpikesShort = { SP, C("#4FC3F7"), 0.3, 1 }, AZH_SpikesShortCore = { NEON, C("#9BEBFF"), 0.45, 1 },
	AZH_Collars = { SP, C("#7ED6FA"), 0.25, 1 },
	AZH_Chip1 = { SP, C("#6FD3F7"), 0.2, 1 }, AZH_Chip2 = { SP, C("#6FD3F7"), 0.2, 1 }, AZH_Chip3 = { SP, C("#6FD3F7"), 0.2, 1 },
}
local SPEC = {
	ringR = 1.0,      -- ring outer radius in head widths
	up = 0.28,        -- centre above the head centre, in head heights
	back = 0.62,      -- behind the head centre, in head depths (+ half the ring depth)
	spin = 12, breathe = 0.025, breathePeriod = 4.5,
	chipR = 1.85, chipPeriod = 6.5, flare = 1.22, flareTime = 0.35,
}

local function reducedMotion(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion and Theme.ReducedMotion() or false
end
local function folder(): Folder
	local f = workspace:FindFirstChild("AuraLocal")
	if not f then f = Instance.new("Folder"); f.Name = "AuraLocal"; f.Parent = workspace end
	return f :: Folder
end
local function template(): Model?
	local a = ReplicatedStorage:FindFirstChild("GymAssets")
	return a and a:FindFirstChild("AbsoluteZeroHaloVFX") :: Model?
end

function ZeroHaloFX.Build(character: Model, opts)
	local head = character:FindFirstChild("Head") :: BasePart?
	local src = template()
	if not head or not src then return nil end
	opts = opts or {}
	local self = setmetatable({ _parts = {}, _lod = 0, _flareAt = -100, _calm = reducedMotion(), _t0 = os.clock() }, ZeroHaloFX)
	-- size from the visible head (buff rigs scale the head; a classic head is ~1.2 wide)
	local hs = head.Size
	local k = math.max(0.8, hs.X) * SPEC.ringR -- studs per spec unit (ring outer radius = 1 unit)
	self._k, self._head, self._hs = k, head, hs
	local model = Instance.new("Model")
	model.Name = "ZeroHalo_" .. character.Name
	local pivot = src:GetPivot()
	for _, p in ipairs(src:GetDescendants()) do
		if p:IsA("MeshPart") and LOOK[p.Name] then
			local look = LOOK[p.Name]
			local c = p:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
			c.Material, c.Color, c.Transparency = look[1], look[2], look[3]
			c.Size = p.Size * k
			c.DoubleSided = true
			c.Parent = model
			table.insert(self._parts, { part = c, rel = pivot:ToObjectSpace(p.CFrame), base = look[3], lod = look[4],
				chip = string.match(p.Name, "^AZH_Chip(%d)$"), size = c.Size })
		end
	end
	-- the Blender glow behind the ring (a camera-facing card would cover the face: this one is a flat plane-aligned decal-card)
	local glow = Instance.new("Part")
	glow.Name = "Glow"; glow.Anchored, glow.CanCollide, glow.CanQuery, glow.CanTouch, glow.CastShadow = true, false, false, false, false
	glow.Transparency, glow.Size = 1, Vector3.new(4.2 * k, 4.2 * k, 0.05)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.Brightness, sg.AlwaysOnTop = Enum.NormalId.Back, 0, 1.6, false
	sg.CanvasSize = Vector2.new(512, 512); sg.Parent = glow
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Size, img.Image, img.ImageColor3, img.ImageTransparency = 1, UDim2.fromScale(1, 1), ZeroHaloFX.Glow, C("#7FDBFF"), 0.25
	img.Parent = sg
	local sg2 = sg:Clone(); sg2.Face = Enum.NormalId.Front; sg2.Parent = glow
	glow.Parent = model
	self._glow, self._glowImgs = glow, { img, sg2:FindFirstChildOfClass("ImageLabel") }
	model.Parent = folder()
	self._model = model
	self._conn = RunService.RenderStepped:Connect(function() self:_step() end)
	self._anc = character.AncestryChanged:Connect(function(_, p) if not p then self:Destroy() end end)
	return self
end

function ZeroHaloFX:_step()
	local head = self._head
	if not head or not head.Parent then return self:Destroy() end
	local now = os.clock()
	local sp = self._calm and 0.5 or 1
	local t = (now - self._t0) * sp
	local k, hs = self._k, self._hs
	-- the flare (CRITICAL)
	local f = (now - self._flareAt) / SPEC.flareTime
	local flare = 0
	if f >= 0 and f < 1 then flare = math.sin(f * math.pi) end
	local scale = 1 + SPEC.breathe * math.sin(t * 2 * math.pi / SPEC.breathePeriod) + (self._calm and 0 or (SPEC.flare - 1) * flare)
	local at = head.CFrame * CFrame.new(0, hs.Y * SPEC.up, hs.Z * SPEC.back + 0.2 * k)
	local spin = CFrame.Angles(0, 0, math.rad(t * SPEC.spin))
	local ringCF = at * spin
	for _, e in ipairs(self._parts) do
		local p = e.part
		local show = e.lod <= (self._lod == 0 and 1 or 0) and self._lod < 2
		if not show then p.Transparency = 1; continue end
		if e.chip then
			local i = tonumber(e.chip)
			local a = t * 2 * math.pi / SPEC.chipPeriod + i * 2.1
			local r = SPEC.chipR * k * (0.92 + 0.08 * i)
			p.CFrame = at * CFrame.new(math.cos(a) * r, math.sin(a) * r * 0.9, -0.25 * k * math.sin(a * 0.5 + i))
				* CFrame.Angles(t * (0.7 + 0.2 * i), t * 1.1, a)
		else
			local rel = e.rel
			p.CFrame = ringCF * CFrame.new(rel.Position * k * scale) * rel.Rotation
			if scale ~= 1 then p.Size = e.size * scale end
		end
		p.Transparency = (string.find(p.Name, "Core") and math.max(0, e.base - 0.4 * flare)) or e.base
	end
	if self._glow then
		self._glow.CFrame = at * CFrame.new(0, 0, 0.35 * k)
		local gt = (self._lod >= 1) and 1 or (0.25 - 0.2 * flare)
		for _, im in ipairs(self._glowImgs) do if im then im.ImageTransparency = gt end end
	end
end

function ZeroHaloFX:Flare() self._flareAt = os.clock() end
function ZeroHaloFX:SetLOD(level: number) self._lod = level end
function ZeroHaloFX:Destroy()
	if self._conn then self._conn:Disconnect(); self._conn = nil end
	if self._anc then self._anc:Disconnect(); self._anc = nil end
	if self._model then self._model:Destroy(); self._model = nil end
	self._head = nil
end

return ZeroHaloFX
