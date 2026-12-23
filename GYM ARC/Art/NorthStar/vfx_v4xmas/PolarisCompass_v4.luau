-- PolarisCompass (ModuleScript, ReplicatedStorage.Shared.VFX.PolarisCompass). CLIENT ONLY. 10 Dec 2026, worker north-star.
-- The North Star's back piece: the Polaris Compass (Blender, roblox-3d-model-from-sheet: Gemini sheets + build_spec, IoU gates
-- .85-.99; vault Art/NorthStar/vfx_v2) with Blade Ball-style light layers (study: vfx_v2/02 Blade Ball study.md). It replaces
-- the 2 spinning sprite stars + their trails of NorthStarFX v5 (founder, 10 Dec).
--   HERO    gold 8-ray star + ice gem core, 2 gyroscope rings (A gold + light studs, B thin gold + 12 red bands, 0.3 behind
--           the star). 1.9 studs off the back, 0.4 below the shoulder line: the serpent drapes ABOVE the top rays.
--   IDLE    slow rock + ring spin, soft gold glow card behind the star, a pulsing 4-point glint on the top ray, a few
--           4-point sparkles drifting off the rings, one wisp circling ring A.
--   LIFTING (a North Star rep in the last 1.5 s) the star grows 15% and turns; gold->white trails off the 4 long ray tips;
--           rings spin 3x; 2 wisps; more dust.
--   UNLEASH every 2.5 s while lifting (same clock as DragonAura): 0.3 s anticipation (core brightens, shards slide in), ONE
--           4-point flash + horizontal lens streak, a gold shockwave ring (0 -> 2.2x in 0.35 s), 8 shards fly out 1.8 studs
--           and back, lingering dust.
--   CRIT    the rings snap flat into a halo (60% see-through) for 0.8 s, a bigger flash + ring (2.5x, gone in 0.3 s), the floor
--           sigil fades in 0.15 s / out 0.6 s. Serpent: an energy wisp spirals up the body on the rear-up; the roar is a burst
--           at its head (flash + a mint/gold ring + dust) via DragonAura.OnRoar.
-- Budget: yours 14 parts + 16 shard parts, 4+2 trails, 1 emitter, 1 light. Others: 40% particles, no ray trails past 30 studs,
-- no light. Low graphics: half particles, no wisps. Max ~0.8 flashes/s (unleash 0.4/s + crit), rule < 3.
-- API: local c = PolarisCompass.Build(character, opts) -> c:SetLOD(0..2); c:Unleash(); c:Destroy()
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local PolarisCompass = {}
PolarisCompass.__index = PolarisCompass

local function id(n) return "rbxassetid://" .. n end
local IMG = { star4 = id(109841205107860), streak = id(110206968658556), bloom = id(88882361217312) }
local C = Color3.fromHex
local GOLD, LIGHT, ICE, WHITE, RED, MINT = C("#FFC94D"), C("#FFF3C4"), C("#CFEFFF"), Color3.new(1, 1, 1), C("#A81E2E"), Color3.fromRGB(150, 255, 210)
local S = {
	starH = 4.2, -- mesh units (the star is 4.2 tall in the glb)
	starFrac = 1.3 * 0.9 * 2 / 5, -- (v3, 23 Dec: the star leads, the rings are slim and darker)
	-- star height = 0.9 x torso height (torso = 2/5 of a 5-stud body)
	back = 1.9, down = 0.4, ringABack = 0.34, tiltA = 4, tiltB = 34, -- studs (x body scale)
	liftHold = 1.5, unleashEvery = 2.5, unleashFirst = 0.4, -- DragonAura: UNLEASH_LIFT, UNLEASH_EVERY, first one 0.4 s in
	ringA = 20, ringB = -26, liftSpin = 3, starTurn = 60, -- deg/s
	glowIdle = 0.38, glowLift = 0.3, -- glow card transparency (founder 10 Dec: idle a touch brighter)
	dustIdle = 2.5, dustLift = 4, -- per s, own aura
	othersShare = 0.4, nearDist = 30,
}
local TAU = 2 * math.pi

local function ease(x) return 1 - (1 - x) ^ 3 end
local function seq(...) local t, n = { ... }, select("#", ...) local ks = {} for i, v in t do table.insert(ks, NumberSequenceKeypoint.new((i - 1) / (n - 1), v)) end return NumberSequence.new(ks) end
local function cseq(...) local t, n = { ... }, select("#", ...) local ks = {} for i, v in t do table.insert(ks, ColorSequenceKeypoint.new((i - 1) / (n - 1), v)) end return ColorSequence.new(ks) end
local function template(): Model?
	local a = ReplicatedStorage:FindFirstChild("GymAssets")
	local m = a and a:FindFirstChild("PolarisCompass")
	return if m and m:IsA("Model") then m else nil
end
local function localFolder(): Folder
	local f = workspace:FindFirstChild("AuraLocal")
	if not f then f = Instance.new("Folder"); f.Name = "AuraLocal"; f.Parent = workspace end
	return f :: Folder
end
local function lowGraphics(): boolean
	local okL, LowEnd = pcall(require, Shared.LowEnd)
	if okL and LowEnd.IsLowEnd and LowEnd.IsLowEnd() then return true end
	local ok, gs = pcall(function() return UserSettings():GetService("UserGameSettings") end)
	if not ok or not gs then return false end
	local n = tonumber(string.match(tostring(gs.SavedQualityLevel), "%d+")) or 0
	return n > 0 and n <= 3
end
local function reducedMotion(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion and Theme.ReducedMotion() or false
end

-- piece looks: colour, material, base transparency
local LOOK = {
	NSC_StarMain = { GOLD, Enum.Material.SmoothPlastic }, NSC_StarLight = { LIGHT, Enum.Material.SmoothPlastic },
	NSC_Core = { C("#A6DBF7"), Enum.Material.SmoothPlastic }, NSC_CoreGlow = { WHITE, Enum.Material.Neon },
	NSC_RingA = { GOLD, Enum.Material.SmoothPlastic }, NSC_RingANotch = { LIGHT, Enum.Material.Neon }, -- v4: the wreath's string lights
	NSC_Wreath = { WHITE, Enum.Material.SmoothPlastic }, -- v4: fir wreath, colours live in the mesh
	NSC_RingB = { GOLD, Enum.Material.SmoothPlastic }, NSC_RingBNotch = { RED, Enum.Material.SmoothPlastic },
	NSC_Shard = { GOLD, Enum.Material.SmoothPlastic }, NSC_ShardCore = { WHITE, Enum.Material.Neon },
	NSC_Sigil = { GOLD, Enum.Material.Neon }, NSC_SigilN = { WHITE, Enum.Material.Neon },
}
local GROUP = {
	NSC_StarMain = "star", NSC_StarLight = "star", NSC_Core = "star", NSC_CoreGlow = "star",
	NSC_RingA = "ringA", NSC_RingANotch = "ringA", NSC_Wreath = "ringA", NSC_RingB = "ringB", NSC_RingBNotch = "ringB",
	NSC_Shard = "shard", NSC_ShardCore = "shard", NSC_Sigil = "sigil", NSC_SigilN = "sigil",
}

local function prep(p: BasePart, parent: Instance): BasePart
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
	local lk = LOOK[p.Name]
	if lk then p.Color, p.Material = lk[1], lk[2] end
	if p:IsA("MeshPart") then p.TextureID = "" end
	for _, d in p:GetChildren() do if d:IsA("SurfaceAppearance") then d:Destroy() end end
	p.Parent = parent
	return p
end

function PolarisCompass.Build(character: Model, opts)
	local tpl = template()
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	if not tpl or not hrp or not torso then return nil end
	local others = opts and opts.others or false
	local low = lowGraphics()
	local share = (if others then S.othersShare else 1) * (if low then 0.5 else 1)
	local self = setmetatable({ _owned = {}, _conns = {}, _lod = 0, _char = character, _others = others, _low = low, _share = share,
		_lastRep = -100, _unleashT = S.unleashFirst, _uAt = -100, _cAt = -100, _calm = reducedMotion() }, PolarisCompass)
	local function own(x) table.insert(self._owned, x) return x end

	local ext = character:GetExtentsSize()
	local kh = math.clamp(ext.Y / 5, 0.7, 3) * (opts and opts.scale or 1)
	local s = S.starFrac * 5 * kh / S.starH -- mesh units -> studs
	self._kh, self._s = kh, s

	local rig = own(Instance.new("Model"))
	rig.Name = "PolarisCompass"
	-- template space: every piece relative to the star's centre (GymAssets.PolarisCompass is normalised: star at the origin, no turn)
	local star = tpl:FindFirstChild("NSC_StarMain", true) :: BasePart?
	local origin = if star then CFrame.new(star.Position) else tpl:GetPivot()
	local parts = { star = {}, ringA = {}, ringB = {}, sigil = {} }
	local shardSrc = {}
	local shardBody = tpl:FindFirstChild("NSC_Shard", true) :: BasePart?
	local shardOrigin = if shardBody then CFrame.new(shardBody.Position) else origin
	for _, p in tpl:GetDescendants() do
		if p:IsA("BasePart") and GROUP[p.Name] then
			local g = GROUP[p.Name]
			local rel = origin:ToObjectSpace(p.CFrame)
			if g == "shard" then
				table.insert(shardSrc, { src = p, rel = shardOrigin:ToObjectSpace(p.CFrame) })
			else
				local c = prep(p:Clone(), rig)
				c.Size = p.Size * s
				table.insert(parts[g], { part = c, rel = rel, size = c.Size })
			end
		end
	end
	self._parts = parts
	-- shards: 8 sets round the star (hidden until an unleash)
	self._shards = {}
	for i = 1, 8 do
		local set = {}
		for _, e in shardSrc do
			local c = prep(e.src:Clone(), rig)
			c.Size = e.src.Size * s
			c.Transparency = 1
			table.insert(set, { part = c, rel = e.rel })
		end
		self._shards[i] = { set = set, a = (i - 1) * math.pi / 4, L = if i % 2 == 1 then 2.1 else 1.68 }
	end
	for _, e in parts.sigil do e.part.Transparency = 1 end

	-- invisible anchors for the light layers
	local function anchor(name: string, size: Vector3?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = name, size or Vector3.new(0.2, 0.2, 0.2), 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
		p.Parent = rig
		return p
	end
	local function att(parent: Instance, pos: Vector3?): Attachment
		local a = Instance.new("Attachment"); a.Position = pos or Vector3.zero; a.Parent = parent; return a
	end
	local function card(name: string, adornee: BasePart, size: number, img: string, col: Color3, transp: number): (BillboardGui, ImageLabel)
		local bb = Instance.new("BillboardGui")
		bb.Name, bb.Size = name, UDim2.fromScale(size, size)
		bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.MaxDistance = 0, 1.3, false, false, 180
		bb.Adornee, bb.Parent = adornee, adornee
		local l = Instance.new("ImageLabel")
		l.BackgroundTransparency, l.Image, l.ImageColor3, l.ImageTransparency = 1, img, col, transp
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
		l.Parent = bb
		return bb, l
	end
	local function trail(a0: Attachment, a1: Attachment, life: number, col: ColorSequence, t0: number): Trail
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Lifetime, tr.MinLength, tr.FaceCamera = life, 0.05, true
		tr.LightEmission, tr.LightInfluence, tr.Brightness = 1, 0, 1.3
		tr.Color = col
		tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, t0), NumberSequenceKeypoint.new(0.6, 0.6), NumberSequenceKeypoint.new(1, 1) })
		tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) })
		tr.Enabled = false
		tr.Parent = a0.Parent
		return tr
	end
	local H = S.starH * s -- star height, studs
	-- GLOW behind the star (camera-facing soft card, 1.35x the star) + the glint on the top ray
	local aGlow = anchor("NSC_GlowAnchor")
	self._glowBB, self._glow = card("Glow", aGlow, H * 1.35, IMG.bloom, LIGHT:Lerp(GOLD, 0.5), S.glowIdle)
	local aGlint = anchor("NSC_GlintAnchor")
	self._glintBB, self._glint = card("Glint", aGlint, H * 0.3, IMG.star4, ICE, 0.2)
	-- FLASH (unleash / crit / roar): one 4-point flash + a horizontal lens streak
	local aFlash = anchor("NSC_FlashAnchor")
	self._flashBB, self._flash = card("Flash", aFlash, H * 1.7, IMG.star4, ICE:Lerp(GOLD, 0.4), 1)
	local st = Instance.new("ImageLabel")
	st.BackgroundTransparency, st.Image, st.ImageColor3, st.ImageTransparency = 1, IMG.streak, WHITE, 1
	st.AnchorPoint, st.Position, st.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(2.6, 0.12)
	st.Parent = self._flashBB
	self._flashBB.ClipsDescendants = false
	self._streak = st
	self._flashBB.Enabled = false
	-- SHOCKWAVE: a Neon copy of ring A that grows and fades
	local wave = nil
	for _, e in parts.ringA do
		if e.part.Name == "NSC_RingA" then
			wave = prep(e.part:Clone(), rig)
			wave.Material, wave.Color, wave.Transparency = Enum.Material.Neon, LIGHT:Lerp(GOLD, 0.6), 1
			self._waveBase = e.part.Size * 1.27 -- (v3 ring A is smaller: the shockwave keeps its size)
		end
	end
	self._wave = wave
	-- RAY-TIP TRAILS (4 long rays; shown while the star turns)
	local starMain = parts.star[1] and parts.star[1].part
	for _, e in parts.star do if e.part.Name == "NSC_StarMain" then starMain = e.part end end
	self._rayTrails = {}
	if starMain then
		for i = 0, 3 do
			local a = i * math.pi / 2
			local dir = Vector3.new(math.sin(a), math.cos(a), 0)
			local tip = dir * (S.starH / 2) * s
			local tr = trail(att(starMain, tip), att(starMain, tip * 0.82), 0.35, cseq(WHITE, LIGHT, GOLD), 0.15)
			table.insert(self._rayTrails, tr)
		end
	end
	-- WISPS round ring A (none on low graphics)
	self._wisps = {}
	if not low then
		local aW = anchor("NSC_Wisps")
		for i = 1, 2 do
			local a0, a1 = att(aW), att(aW)
			local tr = trail(a0, a1, 0.6, cseq(WHITE, LIGHT, GOLD), 0.25)
			table.insert(self._wisps, { a0 = a0, a1 = a1, tr = tr, ph = (i - 1) * math.pi })
		end
	end
	-- DUST: 4-point sparkles drifting off the rings
	local dustPart = anchor("NSC_Dust", Vector3.new(H * 1.3, H * 1.3, 0.6 * kh))
	local dust = Instance.new("ParticleEmitter")
	dust.Texture, dust.LightEmission, dust.LightInfluence = IMG.star4, 1, 0
	dust.Shape, dust.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	dust.Rate = S.dustIdle * share
	dust.Lifetime, dust.Speed, dust.Drag = NumberRange.new(0.8, 1.4), NumberRange.new(0.2 * kh, 0.6 * kh), 1.5
	dust.SpreadAngle, dust.Acceleration = Vector2.new(180, 180), Vector3.new(0, 0.4 * kh, 0)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1 * kh), NumberSequenceKeypoint.new(0.3, 0.28 * kh), NumberSequenceKeypoint.new(1, 0) })
	dust.Transparency = seq(0.1, 0.2, 1)
	dust.Color = cseq(WHITE, LIGHT, GOLD)
	dust.Rotation, dust.RotSpeed = NumberRange.new(0, 45), NumberRange.new(-30, 30)
	dust.Parent = dustPart
	self._dust, self._dustPart = dust, dustPart
	-- LIGHT (yours only)
	if not others then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = GOLD, 6 * kh, 0.7, false
		l.Parent = aGlow
		self._light = l
	end
	-- SERPENT CRIT WISP (spirals up the body on the rear-up)
	local aCW = anchor("NSC_CritWisp")
	local c0, c1 = att(aCW), att(aCW)
	self._critWisp = { a0 = c0, a1 = c1, tr = trail(c0, c1, 0.45, cseq(WHITE, GOLD, MINT), 0.1) }
	rig.Parent = localFolder()
	self._rig = rig
	self._anchors = { glow = aGlow, glint = aGlint, flash = aFlash, wisps = rig:FindFirstChild("NSC_Wisps"), dust = dustPart, crit = aCW }

	-- hooks: North Star reps / crits for THIS character (NorthStarBig fires for every wearer)
	local okB, Big = pcall(require, Shared.VFX.NorthStarBig)
	if okB and type(Big) == "table" and Big.OnRep then
		table.insert(self._conns, Big.OnRep:Connect(function(ch) if ch == character then self._lastRep = os.clock() end end))
		table.insert(self._conns, Big.OnCrit:Connect(function(ch) if ch == character then self:_crit() end end))
	end
	-- the roar = a burst at the serpent's head (chained: other hooks still run)
	local okD, Dragon = pcall(require, Shared.VFX.DragonAura)
	if okD and type(Dragon) == "table" then
		PolarisCompass._roarHandles = PolarisCompass._roarHandles or {}
		PolarisCompass._roarHandles[character] = self
		if not PolarisCompass._roarHooked then
			PolarisCompass._roarHooked = true
			local prev = Dragon.OnRoar
			Dragon.OnRoar = function(ch, headCF)
				if prev then pcall(prev, ch, headCF) end
				local h = PolarisCompass._roarHandles[ch]
				if h then h:_roar(headCF) end
			end
		end
	end

	-- state
	local t0 = os.clock()
	local roll, spinA, spinB, starK, halo = 0, 0, 0, 1, 0
	local cf: CFrame? = nil
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, localFolder() }
	local floorAt, floorY = -1, nil
	local function placeSet(list, base: CFrame, k: number)
		for _, e in list do
			e.part.CFrame = base * (e.rel.Rotation + e.rel.Position * s * k)
			e.part.Size = e.size * k
		end
	end
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not torso.Parent or not hrp.Parent then return end
		local now = os.clock()
		local tl = now - t0
		local lifting = now - self._lastRep < S.liftHold
		local speed = if self._calm then 0.5 else 1
		-- unleash clock (DragonAura's: first 0.4 s into a set, then every 2.5 s, not during a crit)
		if lifting then
			self._unleashT -= dt
			if self._unleashT <= 0 then
				self._unleashT = S.unleashEvery
				if now - self._cAt > 1.6 then self:Unleash() end
			end
		else
			self._unleashT = S.unleashFirst
		end
		local u = now - self._uAt -- time since the unleash started
		local c = now - self._cAt -- time since the crit
		-- halo: rings flat for the crit
		local haloT = if c < 0.15 then ease(c / 0.15) elseif c < 0.95 then 1 elseif c < 1.35 then 1 - ease((c - 0.95) / 0.4) else 0
		halo = haloT
		-- scale / spin
		local goalK = if c < 1.35 then 1.35 elseif lifting then 1.15 else 1
		if u >= 0 and u < 0.3 then goalK += 0.08 * (u / 0.3) end
		starK += (goalK - starK) * math.min(1, dt * 8)
		local spinMul = (if lifting then S.liftSpin else 1) * speed
		spinA = (spinA + dt * S.ringA * spinMul) % 360
		spinB = (spinB + dt * S.ringB * spinMul) % 360
		if lifting and not self._calm then
			roll = (roll + dt * S.starTurn) % 360
		else
			local target = math.floor(roll / 90 + 0.5) * 90 -- settle upright (4-fold star)
			roll += (target - roll) * math.min(1, dt * 3)
		end
		local rock = if lifting then 0 else 6 * math.sin(tl * TAU / 4)
		local breathe = 1 + 0.03 * math.sin(tl * TAU / 2.6)
		-- the compass rides the upper torso, 1.9 studs off the back, eased (it floats, never jitters)
		local tcf = torso.CFrame
		local backOff = torso.Size.Z * 0.5 + S.back * kh
		-- the glb's front (the Neon gem) is -Z after import: turn it round so it faces away from the back (+Z of the torso)
		local goal = tcf * CFrame.new(0, -S.down * kh + (if torso.Name == "UpperTorso" then 0.2 * kh else 0), backOff) * CFrame.Angles(0, math.pi, 0)
		cf = if cf then cf:Lerp(goal, math.min(1, dt * 14)) else goal
		local base = (cf :: CFrame) * CFrame.new(0, 0.06 * kh * math.sin(tl * TAU / 2.6), 0)
		local k = starK * breathe
		local starCF = base * CFrame.Angles(0, 0, math.rad(roll + rock))
		placeSet(parts.star, starCF, k)
		local tiltA, tiltB = math.rad(S.tiltA) * (1 - halo), math.rad(S.tiltB) * (1 - halo) -- (v3) ring A lies behind the star like a bezel, ring B turns round its tips
		local ringK = k * (1 + 0.3 * halo)
		local rA = base * CFrame.new(0, 0, S.ringABack * self._s) * CFrame.fromAxisAngle(Vector3.new(1, 1, 0).Unit, tiltA) * CFrame.Angles(0, 0, math.rad(spinA))
		local rB = base * CFrame.fromAxisAngle(Vector3.new(-1, 1, 0).Unit, tiltB) * CFrame.Angles(0, 0, math.rad(spinB))
		placeSet(parts.ringA, rA, ringK)
		placeSet(parts.ringB, rB, k * (1 + 0.2 * halo))
		local ringT = 0.6 * halo -- CRITICAL halo: 60% see-through over the head
		for _, e in parts.ringA do e.part.Transparency = ringT end
		for _, e in parts.ringB do e.part.Transparency = ringT end
		-- glow, glint
		self._anchors.glow.CFrame = base * CFrame.new(0, 0, 0.35 * kh)
		local hot = if u >= 0 and u < 0.3 then u / 0.3 else 0
		self._glow.ImageTransparency = (if lifting then S.glowLift else S.glowIdle) - 0.04 * math.sin(tl * TAU / 2.6) - 0.15 * hot
		self._glowBB.Size = UDim2.fromScale(H * 1.35 * k * (1 + 0.15 * hot), H * 1.35 * k * (1 + 0.15 * hot))
		local topTip = starCF * Vector3.new(0, S.starH / 2 * s * k * 1.02, -0.3 * kh)
		self._anchors.glint.CFrame = CFrame.new(topTip)
		local gp = (tl % 1.2) / 1.2
		local gl = if gp < 0.15 then gp / 0.15 elseif gp < 0.5 then 1 - (gp - 0.15) / 0.35 else 0
		self._glint.ImageTransparency = 1 - (0.25 + 0.75 * gl)
		self._glintBB.Size = UDim2.fromScale(H * (0.22 + 0.14 * gl) * k, H * (0.22 + 0.14 * gl) * k)
		if self._lod ~= 0 then return end
		-- ray trails while turning (others: only near the camera)
		local cam = workspace.CurrentCamera
		local near = not others or (cam ~= nil and (cam.CFrame.Position - hrp.Position).Magnitude < S.nearDist)
		for _, tr in self._rayTrails do tr.Enabled = lifting and near and not self._calm end
		-- wisps round ring A (1 idle, 2 lifting)
		for i, w in self._wisps do
			local on = near and (i == 1 or lifting)
			w.tr.Enabled = on
			if on then
				local ang = tl * TAU / 1.5 * speed + w.ph
				local rr = 2.6 + 0.22 * math.sin(ang * 3)
				local p = rA * (Vector3.new(math.sin(ang) * rr, math.cos(ang) * rr, 0.22 * math.cos(ang * 3)) * s * ringK)
				local up = rA:VectorToWorldSpace(Vector3.new(0, 0, 1)) * 0.06 * kh
				w.a0.WorldPosition, w.a1.WorldPosition = p + up, p - up
			end
		end
		-- dust
		self._dustPart.CFrame = base
		self._dust.Rate = (if lifting then S.dustLift else S.dustIdle) * share
		-- UNLEASH: flash + streak + shockwave + shards
		local fl = 0
		if u >= 0.3 and u < 0.45 then fl = 1 - (u - 0.3) / 0.15 end
		local cfl = if c >= 0 and c < 0.15 then 1 - c / 0.15 else 0
		local flash = math.max(fl, cfl)
		self._flashBB.Enabled = flash > 0 or (self._roarT and now - self._roarT < 0.15) or false
		if not (self._roarT and now - self._roarT < 0.15) then
			self._anchors.flash.CFrame = base * CFrame.new(0, 0, -0.5 * kh)
			local fs = H * (if cfl > fl then 2.2 else 1.7) * (0.6 + 0.4 * flash)
			self._flashBB.Size = UDim2.fromScale(fs, fs)
			self._flash.ImageTransparency = 1 - flash
			self._streak.ImageTransparency = 1 - flash * 0.9
		end
		if self._wave then
			local wv, wk = 1, 0
			if u >= 0.3 and u < 0.65 then local x = (u - 0.3) / 0.35 wk, wv = 2.2 * ease(x), 0.35 + 0.65 * x end
			if c >= 0 and c < 0.3 then local x = c / 0.3 wk, wv = 2.5 * ease(x), 0.35 + 0.65 * x end
			if self._roarT and now - self._roarT < 0.35 and self._roarCF then
				local x = (now - self._roarT) / 0.35
				self._wave.CFrame = self._roarCF * CFrame.Angles(math.pi / 2, 0, 0)
				self._wave.Size = self._waveBase * math.max(0.05, 2 * ease(x)) * 0.7
				self._wave.Transparency = 0.35 + 0.65 * x
				self._wave.Color = MINT:Lerp(GOLD, x)
			elseif wk > 0 then
				self._wave.CFrame = base * CFrame.new(0, 0, 0.1 * kh)
				self._wave.Size = self._waveBase * math.max(0.05, wk) * k
				self._wave.Transparency = wv
				self._wave.Color = LIGHT:Lerp(GOLD, 0.6)
			else
				self._wave.Transparency = 1
			end
		end
		-- shards: slide in (0-0.3), fly out 1.8 studs (0.3-0.65), back (0.65-1.15), gone
		local so = -1
		if u >= 0 and u < 0.3 then so = 0 elseif u < 0.65 then so = ease((u - 0.3) / 0.35) elseif u < 1.15 then so = 1 - ease((u - 0.65) / 0.5) end
		for _, sh in self._shards do
			local vis = so >= 0
			for _, e in sh.set do
				if vis then
					local out = (sh.L * s * k + 1.8 * kh * so)
					local pos = Vector3.new(math.sin(sh.a) * out, math.cos(sh.a) * out, -0.1 * kh)
					e.part.CFrame = starCF * CFrame.new(pos) * CFrame.Angles(0, 0, -sh.a) * (e.rel.Rotation + e.rel.Position * s * k)
					e.part.Transparency = if u < 0.3 then 1 - u / 0.3 elseif u > 0.9 then (u - 0.9) / 0.25 else 0
				elseif e.part.Transparency < 1 then
					e.part.Transparency = 1
				end
			end
		end
		-- floor sigil on a crit: in 0.15 s, hold 0.4, out 0.6
		local sg = if c >= 0 and c < 0.15 then c / 0.15 elseif c < 0.55 then 1 elseif c < 1.15 then 1 - (c - 0.55) / 0.6 else 0
		if sg > 0 then
			if now - floorAt > 0.25 then
				floorAt = now
				local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -10 * kh, 0), rayParams)
				floorY = if hit then hit.Position.Y else nil
			end
			local fy = floorY or (hrp.Position.Y - ext.Y * 0.5)
			local yaw = select(2, hrp.CFrame:ToEulerAnglesYXZ())
			local sb = CFrame.new(hrp.Position.X, fy + 0.06, hrp.Position.Z) * CFrame.Angles(0, yaw + tl * 0.3, 0)
			for _, e in parts.sigil do
				e.part.CFrame = sb * (e.rel.Rotation + e.rel.Position * s * 0.9)
				e.part.Size = e.size * 0.9
				e.part.Transparency = 1 - 0.75 * sg
			end
		else
			for _, e in parts.sigil do if e.part.Transparency < 1 then e.part.Transparency = 1 end end
		end
		-- serpent crit wisp: a helix up the body during the rear (0-0.55 s)
		local cw = self._critWisp
		if c >= 0 and c < 0.55 and near then
			local x = c / 0.55
			local ang = x * TAU * 1.5
			local rad = math.max(ext.X, ext.Z) * 0.5 + 0.6 * kh
			local hp = hrp.Position + Vector3.new(math.cos(ang) * rad, -ext.Y * 0.45 + ext.Y * 1.1 * ease(x), math.sin(ang) * rad)
			cw.a0.WorldPosition, cw.a1.WorldPosition = hp + Vector3.new(0, 0.12 * kh, 0), hp - Vector3.new(0, 0.12 * kh, 0)
			cw.tr.Enabled = c > 0.02
		elseif cw.tr.Enabled then
			cw.tr.Enabled = false
		end
		if self._light then
			self._light.Brightness = 0.7 + (if lifting then 0.4 else 0) + 2 * flash
		end
	end))
	self:_apply()
	return self
end

function PolarisCompass:Unleash()
	if self._lod > 0 then return end
	local now = os.clock()
	if now - self._uAt < 1.2 then return end
	self._uAt = now
	task.delay(0.3, function()
		if self._dust and self._dust.Parent then self._dust:Emit(math.max(2, math.floor(12 * self._share))) end
	end)
end

function PolarisCompass:_crit()
	if self._lod > 0 then return end
	local now = os.clock()
	if now - self._cAt < 1.6 then return end
	self._cAt = now
	if self._dust and self._dust.Parent then self._dust:Emit(math.max(2, math.floor(16 * self._share))) end
end

function PolarisCompass:_roar(headCF: CFrame)
	if self._lod > 0 or not self._flashBB then return end
	local now = os.clock()
	self._roarT, self._roarCF = now, CFrame.new(headCF.Position)
	self._anchors.flash.CFrame = CFrame.new(headCF.Position)
	local fs = self._s * 4.2 * 1.1
	self._flashBB.Size = UDim2.fromScale(fs, fs)
	self._flash.ImageTransparency = 0.05
	self._flash.ImageColor3 = MINT:Lerp(WHITE, 0.5)
	self._streak.ImageTransparency = 0.2
	self._flashBB.Enabled = true
	task.delay(0.15, function()
		if self._flash then self._flash.ImageTransparency = 1; self._flash.ImageColor3 = ICE:Lerp(GOLD, 0.4) end
		if self._streak then self._streak.ImageTransparency = 1 end
	end)
	if self._dust and self._dust.Parent then
		local old = self._dustPart.CFrame
		self._dustPart.CFrame = CFrame.new(headCF.Position)
		self._dust:Emit(math.max(2, math.floor(10 * self._share)))
		self._dustPart.CFrame = old
	end
end

function PolarisCompass:_apply()
	local lod = self._lod
	local on = lod <= 1
	for _, g in self._parts do for _, e in g do e.part.LocalTransparencyModifier = if on then 0 else 1 end end
	self._glowBB.Enabled = on
	self._glintBB.Enabled = on
	self._dust.Enabled = lod == 0
	if lod ~= 0 then
		for _, tr in self._rayTrails do tr.Enabled = false end
		for _, w in self._wisps do w.tr.Enabled = false end
		self._critWisp.tr.Enabled = false
		self._flashBB.Enabled = false
		if self._wave then self._wave.Transparency = 1 end
		for _, sh in self._shards do for _, e in sh.set do e.part.Transparency = 1 end end
	end
	if self._light then self._light.Enabled = on end
end

function PolarisCompass:SetLOD(level)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
end

function PolarisCompass:Destroy()
	for _, c in self._conns do c:Disconnect() end
	if PolarisCompass._roarHandles and PolarisCompass._roarHandles[self._char] == self then PolarisCompass._roarHandles[self._char] = nil end
	for _, x in self._owned do if x.Parent then x:Destroy() end end
end

return PolarisCompass
