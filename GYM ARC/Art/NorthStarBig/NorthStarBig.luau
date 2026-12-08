-- NorthStarBig (ModuleScript, ReplicatedStorage.Shared.VFX.NorthStarBig). CLIENT ONLY. 8 Dec 2026, worker lift-fx.
-- Owner on the North Star aura: "Bigger and flashier" (Blade Ball's limiteds: a huge silhouette that reads across the map).
-- An ADD-ON on top of worker north-star's clean v5 light aura (NorthStarFX, v3145): NorthStarFX.Build calls
-- NorthStarBig.Attach(character, opts, handle) and forwards SetLOD / Destroy. Nothing in NorthStarFX's own layers changes.
--   WINGS v2  6 thin STAR RAYS fanned behind the upper back (founder review 8 Dec: v1's broad blades read as lime paper
--             leaves with hard white outlines + grey notch squares, and walled off the body). Each ray = a dark-red spine
--             that hooks out into a glowing tip (gold body + white-hot core + a wide faint gold sheath = soft edge), built
--             from the gated spark-streak diamond mesh stretched per axis (tapers to points = fades at the tips). Gaps between
--             rays, empty hub, no idle halo; the crown flare shows only on bursts.
--   VORTEXES  2 small spiral discs at the hips (red arms, gold edges, warm white eye), spinning fast, faint bloom.
--   BURST     h:Burst(power) (LiftKits.NorthStar calls it on reps / crits): the blades flare open and brighten.
-- Meshes: ReplicatedStorage.GymAssets.NorthStarBig (asset 106547922437151; vault Art/NorthStarBig, roblox-3d-model-from-sheet:
-- Gemini sheet + build_spec + IoU gates .87-.98). Each piece Model's parts sit round the world origin (install normalises).
-- Budget: yours 6 rays (48 parts: 4 diamonds x 2) + 2 vortexes (8 parts) + 3 cards, moved with one BulkMoveTo per frame. Phone / others:
-- 4 blades, no vortex blooms. Crowded: only the 2 nearest OTHER wearers (within 90 studs) show it. Reduced Motion: half speed.
-- LOD (from NorthStarFX): 0 all, 1+ off.
--   CLAWS v3 (8 Dec, owner vs Blade Ball): when GymAssets.NorthStarBig.Claw exists the rays are replaced by sheet-built
--             Blender claws (asset 81583227787066, vault Art/NorthStarBig/claws_v3; 434 tris each, 6 parts) with tip
--             sparks, an edge Trail, a crackle Beam on bursts and one outline Highlight. Others: hidden past 60 studs.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NorthStarBig = {}
NorthStarBig.__index = NorthStarBig

-- HOOKS for other North Star pieces (8 Dec, founder: the serpent dragon by ns-gauntlets swaps in as the centrepiece).
--   NorthStarBig.OnRep:Connect(function(character, power) end)   -- every North Star rep (power ~0.55)
--   NorthStarBig.OnCrit:Connect(function(character) end)         -- every North Star critical
--   NorthStarBig.OnAttach:Connect(function(character, handle) end) / OnDetach:Connect(function(character) end)
--   NorthStarBig.Centre() -> "wings" | "dragon" (Config.LiftFX.northStarCentre); "dragon" = no claws are built here,
--   everything else (vortexes, crown flare, LiftKits.NorthStar bursts, north-star's ring / tip glows) stays.
-- Client only; fired for every wearer (you, others, the stand mannequin): check the character yourself.
local evRep, evCrit, evAttach, evDetach = Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent")
NorthStarBig.OnRep, NorthStarBig.OnCrit, NorthStarBig.OnAttach, NorthStarBig.OnDetach = evRep.Event, evCrit.Event, evAttach.Event, evDetach.Event
function NorthStarBig.FireRep(character: Model, power: number?) evRep:Fire(character, power or 0.55) end
function NorthStarBig.FireCrit(character: Model) evCrit:Fire(character) end
function NorthStarBig.Centre(): string
	local ok, cfg = pcall(function() return require(ReplicatedStorage.Shared.Config.LiftFX) end)
	local v = ok and type(cfg) == "table" and cfg.northStarCentre
	return if v == "dragon" then "dragon" else "wings"
end

local C = Color3.fromHex
local GOLD, RED, ICE, WHITE = C("#FFD45A"), C("#E0263A"), C("#FFF1C8"), Color3.new(1, 1, 1) -- "ice" = warm white (no lime/teal)
local SPINE = C("#A3162B") -- (Play 8 Dec: #6E0F1C vanished from behind, the claws read as loose shards)
-- per colour region: colour + base transparency (light, never solid; owner 8 Dec: "the neon material is so bright")
local LOOK = { gold = { GOLD, 0.7 }, white = { WHITE, 0.5 }, ice = { ICE, 0.7 }, red = { RED, 0.62 } } -- (Play 8 Dec: 0.3-0.55 read as solid yellow)
local IMG = { halo = "rbxassetid://100313864898946", flare = "rbxassetid://73381503218353", bloom = "rbxassetid://88882361217312" }
local SPEC = {
	wingUp = 1.0, wingBack = 0.75, r0 = 0.7, bladeScale = 0.6, sweepBack = 0.08, hook = 0.32, tip = 0.42,
	fan6 = { -104, -70, -38, 38, 70, 104 }, fan4 = { -92, -46, 46, 92 },
	sway = 7, swayRate = 1.3, vortexX = 2.5, vortexUp = 0.1, vortexScale = 0.42, vortexSpin = 4.2,
	flareSize = 7.5, maxOthers = 2, othersRange = 60, -- (claws v3: others' claws hide past 60 studs)
	clawScale = 0.85, clawSway = 4,
	backFade = 0.45, -- your own rays from behind (the play camera): at most this opaque x their base (founder: <= 50%)
}

local function lib(): Instance?
	local a = ReplicatedStorage:FindFirstChild("GymAssets")
	return a and a:FindFirstChild("NorthStarBig")
end

-- a piece (Blade / Ring / Vortex / Flash / Spark) as anchored see-through Neon parts; returns parts + pose(cf, scale, alpha)
function NorthStarBig.Piece(name: string, parent: Instance)
	local src = lib() and lib():FindFirstChild(name)
	if not src then return nil end
	local out = { parts = {}, rows = {} }
	for _, t in src:GetChildren() do
		if not t:IsA("BasePart") then continue end
		local col = string.match(t.Name, "_(%a+)$") or "gold"
		local look = LOOK[col] or LOOK.gold
		local p = t:Clone()
		p.Color, p.Material, p.Transparency = look[1], Enum.Material.Neon, 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
		p.Parent = parent
		table.insert(out.parts, p)
		table.insert(out.rows, { p = p, off = t.CFrame, size = t.Size, base = look[2] })
	end
	out.scale = -1
	-- sizes only change when the scale does (resizing every frame is costly); returns the part CFrames for BulkMoveTo
	function out.pose(cf: CFrame, scale: number, alpha: number, cfs: { CFrame }?)
		local resize = math.abs(scale - out.scale) > 0.004
		if resize then out.scale = scale end
		cfs = cfs or {}
		for _, r in out.rows do
			if resize then r.p.Size = r.size * scale end
			r.p.Transparency = 1 - (1 - r.base) * math.clamp(alpha, 0, 1)
			local o = r.off
			table.insert(cfs, cf * CFrame.new(o.Position * scale) * o.Rotation)
		end
		return cfs
	end
	return out
end

-- one STAR RAY from the gated spark-streak diamond, stretched per axis. The streak is TWO parts: NSB_Spark_gold = the
-- middle hexagon, NSB_Spark_ice = the two pointed ends (Play 8 Dec v2c: stretching only the ends gave floating arrowheads =
-- "confetti"). Each element clones both with one shared per-axis scale = one whole diamond (long, pointed both ends).
-- Ray frame: X out along the ray, Y across it, Z = the back axis (layers stack in Z, never coplanar: no flicker).
-- ELEMS: seg (spine from the hub / hook bent outward from the spine's end / tip bent further), centre along it,
-- length / width / thick, z, colour, base transparency
local ELEMS = {
	{ seg = "spine", c = 1.15, L = 3.2, W = 0.42, T = 0.05, z = -0.14, col = SPINE, tr = 0.1 },
	{ seg = "hook", c = 1.0, L = 2.7, W = 0.5, T = 0.05, z = -0.05, col = GOLD, tr = 0.4 },
	{ seg = "tip", c = 0.75, L = 2.6, W = 0.6, T = 0.04, z = 0.03, col = GOLD, tr = 0.3 },
	{ seg = "tip", c = 0.95, L = 1.7, W = 0.2, T = 0.04, z = 0.1, col = WHITE, tr = 0.1 },
}
local SPINE_L, HOOK_L = 2.3, 1.75 -- the hook starts this far along the spine, the tip this far along the hook
function NorthStarBig.Ray(parent: Instance)
	local src = lib() and lib():FindFirstChild("Spark")
	local tg, ti = src and src:FindFirstChild("NSB_Spark_gold"), src and src:FindFirstChild("NSB_Spark_ice")
	if not (tg and ti) then return nil end
	-- the whole diamond's extent (both parts share the origin) and which local axis is long / wide / thin
	local E = Vector3.new(math.max(tg.Size.X, ti.Size.X), math.max(tg.Size.Y, ti.Size.Y), math.max(tg.Size.Z, ti.Size.Z))
	local ax = { { "X", E.X }, { "Y", E.Y }, { "Z", E.Z } }
	table.sort(ax, function(a, b) return a[2] > b[2] end)
	local role = { [ax[1][1]] = "L", [ax[2][1]] = "W", [ax[3][1]] = "T" }
	local vec = { L = Vector3.xAxis, W = Vector3.yAxis, T = Vector3.zAxis }
	local rmap = CFrame.fromMatrix(Vector3.zero, vec[role.X], vec[role.Y]) -- Z = X x Y (a permutation can be left-handed; the diamond is symmetric)
	local out = { parts = {}, rows = {}, scale = -1 }
	for _, e in ELEMS do
		local dims = { L = e.L, W = e.W, T = e.T }
		local k = Vector3.new(dims[role.X] / E.X, dims[role.Y] / E.Y, dims[role.Z] / E.Z)
		for _, t in { tg, ti } do
			local p = t:Clone()
			p.Name = "NSB_Ray_" .. e.seg
			p.Color, p.Material, p.Transparency = e.col, Enum.Material.Neon, 1
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
			p.Parent = parent
			table.insert(out.parts, p)
			table.insert(out.rows, { p = p, e = e, size = t.Size * k })
		end
	end
	-- spineCF / hookCF / tipCF: ray frames at the hub point, the hook's start and the tip's start; s = scale
	function out.pose(spineCF: CFrame, hookCF: CFrame, tipCF: CFrame, s: number, alpha: number, cfs: { CFrame })
		local resize = math.abs(s - out.scale) > 0.004
		if resize then out.scale = s end
		for _, r in out.rows do
			if resize then r.p.Size = r.size * s end
			r.p.Transparency = 1 - (1 - r.e.tr) * math.clamp(alpha, 0, 1)
			local f = if r.e.seg == "spine" then spineCF elseif r.e.seg == "hook" then hookCF else tipCF
			table.insert(cfs, f * CFrame.new(r.e.c * s, 0, r.e.z * s) * rmap)
		end
	end
	return out
end

-- CLAWS v3 (8 Dec, owner vs Blade Ball: "sharp quality, not blurry ... the sharp tip spike with vfx"): the sheet-built Blender
-- claw (GymAssets.NorthStarBig.Claw: NSC_* MeshParts in the CLAW frame = root plate at the origin, X out along the claw, the
-- crescent blade hooks to -Y, Z = thickness). Matte crimson spine + gold collars, Neon gold blade with a white core edge.
-- VFX on the mesh: needle sparks off the tip, a thin Trail on the blade edge, a crackle Beam on rep/crit.
local CLAW_LOOK = {
	Spine = { SPINE, Enum.Material.SmoothPlastic, 0 },
	Ring = { C("#E9B23C"), Enum.Material.SmoothPlastic, 0 },
	Mount = { C("#8C5A14"), Enum.Material.SmoothPlastic, 0 },
	Blade = { GOLD, Enum.Material.Neon, 0.2 },
	Core = { WHITE, Enum.Material.Neon, 0 },
	Rim = { C("#9A6512"), Enum.Material.SmoothPlastic, 0 },
}
local CLAW_TIP, CLAW_EDGE, CLAW_MOUNT = Vector3.new(4.0, -1.12, 0), Vector3.new(3.93, -0.84, 0), Vector3.new(2.72, 0.32, 0)
local TEX = { spark = "rbxassetid://96761947742986", trail = "rbxassetid://84641977890341", crackle = "rbxassetid://86315865712785" }
local function nseq(...) local k, a = {}, { ... } for i = 1, #a, 2 do table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1])) end return NumberSequence.new(k) end
function NorthStarBig.Claw(parent: Instance, kb: number, sparkRate: number)
	local src = lib() and lib():FindFirstChild("Claw")
	if not src then return nil end
	local out = { parts = {}, rows = {}, scale = -1, claw = true, atts = {} }
	local bladeRow
	for _, t in src:GetChildren() do
		if not t:IsA("BasePart") then continue end
		local key = string.match(t.Name, "^NSC_(%a+)_")
		local look = key and CLAW_LOOK[key]
		if not look then continue end
		local p = t:Clone()
		p.Color, p.Material, p.Transparency = look[1], look[2], 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
		p.Parent = parent
		local row = { p = p, off = t.CFrame, size = t.Size, base = look[3] }
		if key == "Blade" then bladeRow = row end
		table.insert(out.parts, p)
		table.insert(out.rows, row)
	end
	if not bladeRow then return out end
	local function att(name: string, at: Vector3)
		local a = Instance.new("Attachment")
		a.Name, a.Parent = name, bladeRow.p
		table.insert(out.atts, { a = a, at = at })
		return a
	end
	local aTip, aEdge, aMount = att("Tip", CLAW_TIP), att("Edge", CLAW_EDGE), att("Mount", CLAW_MOUNT)
	local pe = Instance.new("ParticleEmitter")
	pe.Name, pe.Texture, pe.LightEmission, pe.LightInfluence = "TipSparks", TEX.spark, 1, 0
	pe.Color = ColorSequence.new(WHITE, GOLD)
	pe.Size = nseq(0, 0.3 * kb, 1, 0)
	pe.Transparency = nseq(0, 0, 0.7, 0.15, 1, 1)
	pe.Lifetime, pe.Speed = NumberRange.new(0.22, 0.42), NumberRange.new(1.5 * kb, 3.5 * kb)
	pe.SpreadAngle, pe.EmissionDirection, pe.Drag = Vector2.new(28, 28), Enum.NormalId.Right, 5
	pe.Rotation, pe.Rate, pe.ZOffset = NumberRange.new(-15, 15), sparkRate, 0.2
	pe.Parent = aTip
	local tr = Instance.new("Trail")
	tr.Name, tr.Attachment0, tr.Attachment1 = "EdgeTrail", aTip, aEdge
	tr.Texture, tr.TextureMode, tr.LightEmission, tr.LightInfluence = TEX.trail, Enum.TextureMode.Stretch, 1, 0
	tr.Color, tr.Transparency = ColorSequence.new(WHITE, GOLD), nseq(0, 0.25, 1, 1)
	tr.Lifetime, tr.MinLength, tr.WidthScale = 0.16, 0.02, nseq(0, 1, 1, 0.2)
	tr.Parent = bladeRow.p
	local bm = Instance.new("Beam")
	bm.Name, bm.Attachment0, bm.Attachment1 = "Crackle", aMount, aTip
	bm.Texture, bm.TextureMode, bm.TextureSpeed, bm.LightEmission, bm.LightInfluence = TEX.crackle, Enum.TextureMode.Wrap, 6, 1, 0
	bm.Color, bm.FaceCamera, bm.Segments, bm.Enabled = ColorSequence.new(WHITE, GOLD), true, 10, false
	bm.Parent = bladeRow.p
	out.pe, out.trail, out.beam = pe, tr, bm
	-- sizes (and the attachments riding the blade) only change when the scale does
	function out.pose(cf: CFrame, scale: number, alpha: number, cfs: { CFrame })
		local resize = math.abs(scale - out.scale) > 0.004
		if resize then
			out.scale = scale
			local inv = (CFrame.new(bladeRow.off.Position * scale) * bladeRow.off.Rotation):Inverse()
			for _, at in out.atts do at.a.CFrame = inv * CFrame.new(at.at * scale) end
			bm.Width0, bm.Width1, bm.TextureLength, bm.CurveSize0 = 0.3 * scale, 0.14 * scale, 1.1 * scale, 0.9 * scale
		end
		local al = math.clamp(alpha, 0, 1)
		for _, r in out.rows do
			if resize then r.p.Size = r.size * scale end
			r.p.Transparency = 1 - (1 - r.base) * al
			local o = r.off
			table.insert(cfs, cf * CFrame.new(o.Position * scale) * o.Rotation)
		end
	end
	return out
end

local function card(name: string, parent: Instance, img: string, col: Color3, size: number, transp: number)
	local a = Instance.new("Part")
	a.Name, a.Size, a.Transparency = name, Vector3.new(0.2, 0.2, 0.2), 1
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.CastShadow = true, false, false, false, false
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.MaxDistance = UDim2.fromScale(size, size), 0, 1.2, false, 200
	bb.Adornee, bb.Parent = a, a
	local l = Instance.new("ImageLabel")
	l.BackgroundTransparency, l.Image, l.ImageColor3, l.ImageTransparency = 1, img, col, transp
	l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	l.Parent = bb
	a.Parent = parent
	return a, bb, l
end

-- crowd rule: every others' handle registers; only the nearest SPEC.maxOthers within range show
local others, byChar = {}, setmetatable({}, { __mode = "k" })
local crowdAt = 0
local function crowd()
	local now = os.clock()
	if now - crowdAt < 1 then return end
	crowdAt = now
	local cam = workspace.CurrentCamera
	if not cam then return end
	local list = {}
	for h in others do
		local root = h._root
		if root and root.Parent then
			local d = (root.Position - cam.CFrame.Position).Magnitude
			table.insert(list, { h = h, d = d })
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	for i, e in list do e.h._crowdOff = i > SPEC.maxOthers or e.d > SPEC.othersRange end
end

function NorthStarBig.For(character: Model)
	return byChar[character]
end

function NorthStarBig.Attach(character: Model, opts, ns)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or not lib() then return nil end
	-- (the shop preview builds North Star on a body inside a ViewportFrame: the add-on is world parts, so it skips those)
	if not character:IsDescendantOf(workspace) then return nil end
	local share = ns and ns._share or 1
	-- height only (Play 8 Dec: NorthStarFX's _kb follows the WIDTH too, and wide muscle arms made it 2.6: wings filled the screen)
	local kb = math.clamp(character:GetExtentsSize().Y / 5, 0.7, 3) * (opts and opts.scale or 1)
	local self = setmetatable({ _root = root, _lod = 0, _others = ns and ns._others or false, _calm = ns and ns._calm or false,
		_burstAt = -100, _burstPow = 0, _crowdOff = false, _conns = {}, _char = character }, NorthStarBig)
	local rig = Instance.new("Model")
	rig.Name = "NorthStarBig"
	local folder = workspace:FindFirstChild("AuraLocal") or workspace
	rig.Parent = folder
	self._rig = rig
	local reduced = share < 1

	local blades = {}
	-- claws v3 (mesh) when installed, else the v2 star rays; the claws sit in their own model for one outline Highlight
	local useClaw = lib():FindFirstChild("Claw") ~= nil
	local clawM = Instance.new("Model")
	clawM.Name, clawM.Parent = "Claws", rig
	local sparkRate = if self._others or reduced then 3 else 5
	for i, phi in (if NorthStarBig.Centre() == "dragon" then {} elseif reduced then SPEC.fan4 else SPEC.fan6) do
		local pc = if useClaw then NorthStarBig.Claw(clawM, kb, sparkRate) else NorthStarBig.Ray(rig)
		if pc then table.insert(blades, { pc = pc, phi = math.rad(phi), ph = i * 0.9 }) end
	end
	local hl = nil
	if useClaw and #blades > 0 then
		hl = Instance.new("Highlight") -- crisp hairline silhouette (cheaper than an inverted-hull shell: 0 tris)
		hl.FillTransparency, hl.OutlineColor, hl.OutlineTransparency = 1, C("#FFF6D8"), 0.35
		hl.DepthMode, hl.Adornee, hl.Parent = Enum.HighlightDepthMode.Occluded, clawM, clawM
	end
	self._hl = hl
	local vortexes = {}
	for _, side in { -1, 1 } do
		local pc = NorthStarBig.Piece("Vortex", rig)
		if pc then
			local glow = nil
			if not reduced then
				local a, _, l = card("NSB_VortexBloom", rig, IMG.bloom, RED, 2.2 * kb, 0.72)
				glow = { a = a, l = l }
			end
			table.insert(vortexes, { pc = pc, side = side, glow = glow })
		end
	end
	-- no idle halo (founder 8 Dec: "less bloom"); the crown flare only shows on bursts
	local flareA, _, flareL = card("NSB_Crown", rig, IMG.flare, Color3.fromRGB(255, 236, 190), SPEC.flareSize * kb, 1)
	self._blades, self._vortexes, self._cards = blades, vortexes, { flareA }
	self._cardL = { flareL }

	if self._others then others[self] = true end
	byChar[character] = self

	local allParts = {}
	for _, b in blades do for _, p in b.pc.parts do table.insert(allParts, p) end end
	for _, v in vortexes do for _, p in v.pc.parts do table.insert(allParts, p) end end
	self._parts = allParts
	local shown = true
	local function show(on: boolean)
		if on == shown then return end
		shown = on
		if not on then for _, p in allParts do p.Transparency = 1 end end
		if hl then hl.Enabled = on end
		for _, bl in blades do
			if bl.pc.claw then bl.pc.pe.Enabled, bl.pc.trail.Enabled = on, on; if not on then bl.pc.beam.Enabled = false end end
		end
		for _, a in self._cards do a.BillboardGui.Enabled = on end
		for _, v in vortexes do if v.glow then v.glow.a.BillboardGui.Enabled = on end end
	end

	local t0 = os.clock()
	table.insert(self._conns, RunService.RenderStepped:Connect(function()
		if self._others then crowd() end
		local on = self._lod == 0 and not self._crowdOff and root.Parent ~= nil
		show(on)
		if not on then return end
		local rate = if self._calm then 0.5 else 1
		local t = (os.clock() - t0) * rate
		local since = os.clock() - self._burstAt
		local b = self._burstPow * math.max(0, 1 - since / 0.45) -- burst envelope: open + brighten, back in 0.45 s
		local base = root.CFrame
		local origin = base * CFrame.new(0, SPEC.wingUp * kb, SPEC.wingBack * kb)
		local cfs = {}
		local pulse = 0.85 + 0.15 * math.sin(t * 2.1)
		-- your own wings fade to half when the camera is close behind you (Play 8 Dec: at the play camera they walled off the view);
		-- everyone else sees them full
		local cam = workspace.CurrentCamera
		local near = 1
		if not self._others and cam then
			near = math.clamp(((cam.CFrame.Position - root.Position).Magnitude - 6) / 12, 0.5, 1)
			-- from behind (the play camera looks the way you face) your own rays drop to SPEC.backFade: the body stays clear
			local behind = math.clamp((cam.CFrame.LookVector:Dot(base.LookVector) - 0.1) / 0.5, 0, 1)
			near = math.min(near, 1 - (1 - SPEC.backFade) * behind)
		end
		local zb = Vector3.zAxis
		local function frame(at: Vector3, dir: Vector3)
			local x = dir.Unit
			local y = zb:Cross(x).Unit
			return origin * CFrame.fromMatrix(at, x, y, x:Cross(y))
		end
		local function pt(dir: Vector3, r: number) return Vector3.new(dir.X * r, dir.Y * r, SPEC.sweepBack * r) end
		if hl then
			local ot = math.floor((1 - 0.65 * near) * 10 + 0.5) / 10 -- quantised: no property write every frame
			if hl.OutlineTransparency ~= ot then hl.OutlineTransparency = ot end
		end
		for _, bl in blades do
			local sgn = if bl.phi < 0 then -1 else 1
			if bl.pc.claw then
				-- one whole claw from the hub; its blade hooks outward (left claws turn over on X: the mesh is symmetric in Z)
				local phi = bl.phi + math.rad(SPEC.clawSway) * math.sin(t * SPEC.swayRate + bl.ph) * sgn + bl.phi * 0.12 * b
				local d = Vector3.new(math.sin(phi), math.cos(phi), 0)
				local cf = frame(pt(d, SPEC.r0 * kb), Vector3.new(d.X, d.Y, SPEC.sweepBack))
				if sgn < 0 then cf = cf * CFrame.Angles(math.pi, 0, 0) end
				bl.pc.pose(cf, SPEC.clawScale * kb * (1 + 0.1 * b), math.min(1, pulse + 0.6 * b) * near, cfs)
				local bm = bl.pc.beam
				if b > 0.06 then
					bm.Enabled = true
					bm.Transparency = nseq(0, 1 - 0.95 * b, 0.5, 1 - b, 1, 1 - 0.95 * b)
				elseif bm.Enabled then
					bm.Enabled = false
				end
				continue
			end
			local phi = bl.phi + math.rad(SPEC.sway) * math.sin(t * SPEC.swayRate + bl.ph) * sgn + bl.phi * 0.12 * b
			local s = SPEC.bladeScale * kb * (1 + 0.12 * b)
			local d = Vector3.new(math.sin(phi), math.cos(phi), 0)
			-- a claw: the hook and then the tip bend further outward (they open on bursts)
			local phi2 = phi + sgn * SPEC.hook * (1 + 0.4 * b)
			local phi3 = phi2 + sgn * SPEC.tip * (1 + 0.4 * b)
			local d2 = Vector3.new(math.sin(phi2), math.cos(phi2), SPEC.sweepBack)
			local d3 = Vector3.new(math.sin(phi3), math.cos(phi3), SPEC.sweepBack)
			local r0 = SPEC.r0 * kb
			local a0 = pt(d, r0)
			local a1 = pt(d, r0 + SPINE_L * s)
			local a2 = a1 + d2.Unit * HOOK_L * s
			bl.pc.pose(frame(a0, a1 - a0), frame(a1, d2), frame(a2, d3), s, math.min(1, pulse + 0.6 * b) * near, cfs)
		end
		for _, v in vortexes do
			local n = Vector3.new(v.side * 0.87, 0, 0.5) -- faces out to the side and a little back (the usual camera)
			local pos = Vector3.new(v.side * SPEC.vortexX * kb, (SPEC.vortexUp + 0.15 * math.sin(t * 1.6 + v.side)) * kb, 0.2 * kb)
			local look = CFrame.lookAt(pos, pos + n) * CFrame.Angles(0, 0, v.side * t * SPEC.vortexSpin)
			local cf = base * look
			v.pc.pose(cf, SPEC.vortexScale * kb * (1 + 0.1 * b), (0.9 + 0.1 * math.sin(t * 3 + v.side)) * near, cfs)
			if v.glow then
				v.glow.a.CFrame = cf
				v.glow.l.ImageTransparency = 0.72 - 0.2 * b
			end
		end
		workspace:BulkMoveTo(allParts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		flareA.CFrame = origin * CFrame.new(0, 0.4 * kb, 0.3 * kb)
		flareL.Rotation = (t * 12) % 360
		flareL.ImageTransparency = 1 - 0.6 * b
		flareA.BillboardGui.Size = UDim2.fromScale(SPEC.flareSize * kb * (1 + 0.35 * b), SPEC.flareSize * kb * (1 + 0.35 * b))
	end))
	self:SetLOD(ns and ns._lod or 0)
	evAttach:Fire(character, self)
	return self
end

function NorthStarBig:SetLOD(level: number)
	self._lod = level
end

-- power 0..1: a rep ~0.5, a crit 1
function NorthStarBig:Burst(power: number?)
	if self._calm then power = (power or 1) * 0.5 end
	self._burstAt, self._burstPow = os.clock(), math.clamp(power or 1, 0, 1)
	-- claws v3: a spray of needle sparks off every tip (rep ~3, crit ~6)
	if self._lod == 0 and not self._crowdOff then
		for _, bl in self._blades or {} do
			if bl.pc.claw then bl.pc.pe:Emit(math.floor(1 + 5 * self._burstPow)) end
		end
	end
end

function NorthStarBig:Destroy()
	for _, c in self._conns do c:Disconnect() end
	others[self] = nil
	if byChar[self._char] == self then byChar[self._char] = nil end
	if self._rig then self._rig:Destroy() end
	evDetach:Fire(self._char)
end

return NorthStarBig
