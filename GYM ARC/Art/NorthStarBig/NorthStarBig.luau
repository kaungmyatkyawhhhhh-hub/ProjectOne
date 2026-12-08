-- NorthStarBig (ModuleScript, ReplicatedStorage.Shared.VFX.NorthStarBig). CLIENT ONLY. 8 Dec 2026, worker lift-fx.
-- Owner on the North Star aura: "Bigger and flashier" (Blade Ball's limiteds: a huge silhouette that reads across the map).
-- An ADD-ON on top of worker north-star's clean v5 light aura (NorthStarFX, v3145): NorthStarFX.Build calls
-- NorthStarBig.Attach(character, opts, handle) and forwards SetLOD / Destroy. Nothing in NorthStarFX's own layers changes.
--   WINGS     6 STAR BLADES fanned behind the upper back (~3x body width), crescent energy blades with a star notch, each a
--             gold body + white-hot edge + ice notch rim (low-poly Blender meshes, Neon, see-through), swaying on phase-offset
--             timing keys; a big soft halo + slowly turning 8-point flare behind them (the "star crown").
--   VORTEXES  2 spiral discs at the hips (red arms, gold edges, ice/white eye), counter-rotating, a soft bloom behind each.
--   BURST     h:Burst(power) (LiftKits.NorthStar calls it on reps / crits): the blades flare open and brighten.
-- Meshes: ReplicatedStorage.GymAssets.NorthStarBig (asset 106547922437151; vault Art/NorthStarBig, roblox-3d-model-from-sheet:
-- Gemini sheet + build_spec + IoU gates .87-.98). Each piece Model's parts sit round the world origin (install normalises).
-- Budget: yours 6 blades (18 parts) + 2 vortexes (8 parts) + 3 cards, moved with one BulkMoveTo per frame. Phone / others:
-- 4 blades, no vortex blooms. Crowded: only the 2 nearest OTHER wearers (within 90 studs) show it. Reduced Motion: half speed.
-- LOD (from NorthStarFX): 0 all, 1+ off.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NorthStarBig = {}
NorthStarBig.__index = NorthStarBig

local C = Color3.fromHex
local GOLD, RED, ICE, WHITE = C("#FFD45A"), C("#E0263A"), C("#A8E6FF"), Color3.new(1, 1, 1)
-- per colour region: colour + base transparency (light, never solid; owner 8 Dec: "the neon material is so bright")
local LOOK = { gold = { GOLD, 0.7 }, white = { WHITE, 0.5 }, ice = { ICE, 0.7 }, red = { RED, 0.62 } } -- (Play 8 Dec: 0.3-0.55 read as solid yellow)
local IMG = { halo = "rbxassetid://100313864898946", flare = "rbxassetid://73381503218353", bloom = "rbxassetid://88882361217312" }
local SPEC = {
	wingUp = 1.1, wingBack = 0.75, r0 = 0.55, bladeScale = 1.0, sweepBack = 0.22,
	fan6 = { -108, -68, -30, 30, 68, 108 }, fan4 = { -95, -42, 42, 95 },
	sway = 7, swayRate = 1.3, vortexX = 2.7, vortexUp = 0.1, vortexScale = 0.85, vortexSpin = 1.7,
	haloSize = 10, flareSize = 7.5, maxOthers = 2, othersRange = 90,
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
	for i, phi in (if reduced then SPEC.fan4 else SPEC.fan6) do
		local pc = NorthStarBig.Piece("Blade", rig)
		if pc then table.insert(blades, { pc = pc, phi = math.rad(phi), ph = i * 0.9 }) end
	end
	local vortexes = {}
	for _, side in { -1, 1 } do
		local pc = NorthStarBig.Piece("Vortex", rig)
		if pc then
			local glow = nil
			if not reduced then
				local a, _, l = card("NSB_VortexBloom", rig, IMG.bloom, RED, 4.2 * kb, 0.55)
				glow = { a = a, l = l }
			end
			table.insert(vortexes, { pc = pc, side = side, glow = glow })
		end
	end
	local haloA, _, haloL = card("NSB_Halo", rig, IMG.halo, GOLD, SPEC.haloSize * kb, 0.62)
	local flareA, _, flareL = card("NSB_Crown", rig, IMG.flare, Color3.fromRGB(255, 236, 190), SPEC.flareSize * kb, 0.4)
	self._blades, self._vortexes, self._cards = blades, vortexes, { haloA, flareA }
	self._cardL = { haloL, flareL }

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
		local near = if self._others or not cam then 1 else math.clamp(((cam.CFrame.Position - root.Position).Magnitude - 6) / 12, 0.5, 1)
		for _, bl in blades do
			local phi = bl.phi + math.rad(SPEC.sway) * math.sin(t * SPEC.swayRate + bl.ph) * (if bl.phi < 0 then -1 else 1) + bl.phi * 0.12 * b
			local d = Vector3.new(math.sin(phi), math.cos(phi), 0)
			local s = SPEC.bladeScale * kb * (1 + 0.12 * b)
			local reach = SPEC.r0 * kb + 1.6 * s
			-- the imported blade has its root (star notch) at -X and the tip at +X (the glb import mirrors X): X points out
			local x = d
			local z = Vector3.new(0, 0, 1)
			local y = z:Cross(x)
			if bl.phi < 0 then y, z = -y, -z end -- mirrored side: the hook curls the same way on both wings
			local pos = d * reach + Vector3.new(0, 0, SPEC.sweepBack * reach)
			local cf = origin * CFrame.fromMatrix(pos, x, y, z)
			bl.pc.pose(cf, s, math.min(1, pulse + 0.6 * b) * near, cfs)
		end
		for _, v in vortexes do
			local n = Vector3.new(v.side * 0.87, 0, 0.5) -- faces out to the side and a little back (the usual camera)
			local pos = Vector3.new(v.side * SPEC.vortexX * kb, (SPEC.vortexUp + 0.15 * math.sin(t * 1.6 + v.side)) * kb, 0.2 * kb)
			local look = CFrame.lookAt(pos, pos + n) * CFrame.Angles(0, 0, v.side * t * SPEC.vortexSpin)
			local cf = base * look
			v.pc.pose(cf, SPEC.vortexScale * kb * (1 + 0.1 * b), (0.9 + 0.1 * math.sin(t * 3 + v.side)) * near, cfs)
			if v.glow then
				v.glow.a.CFrame = cf
				v.glow.l.ImageTransparency = 0.55 - 0.2 * b
			end
		end
		workspace:BulkMoveTo(allParts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		haloA.CFrame = origin * CFrame.new(0, 0.4 * kb, 0.3 * kb)
		flareA.CFrame = haloA.CFrame
		haloL.ImageTransparency = 0.64 - 0.1 * (pulse - 0.85) / 0.15 - 0.25 * b
		flareL.Rotation = (t * 12) % 360
		flareL.ImageTransparency = 0.45 - 0.3 * b
		flareA.BillboardGui.Size = UDim2.fromScale(SPEC.flareSize * kb * (1 + 0.35 * b), SPEC.flareSize * kb * (1 + 0.35 * b))
	end))
	self:SetLOD(ns and ns._lod or 0)
	return self
end

function NorthStarBig:SetLOD(level: number)
	self._lod = level
end

-- power 0..1: a rep ~0.5, a crit 1
function NorthStarBig:Burst(power: number?)
	if self._calm then power = (power or 1) * 0.5 end
	self._burstAt, self._burstPow = os.clock(), math.clamp(power or 1, 0, 1)
end

function NorthStarBig:Destroy()
	for _, c in self._conns do c:Disconnect() end
	others[self] = nil
	if byChar[self._char] == self then byChar[self._char] = nil end
	if self._rig then self._rig:Destroy() end
end

return NorthStarBig
