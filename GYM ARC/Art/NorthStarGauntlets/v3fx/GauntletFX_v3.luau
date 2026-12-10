-- GauntletFX v3 (10 Dec 2026, worker ns-gauntlets; founder-approved mock: Art/NorthStarGauntlets/v3fx/gate/vfx_v3_mock_sheet.png)
-- The NORTH STAR GAUNTLETS' VFX "like Blade Ball skins", same style + colours as the North Star aura + serpent
-- (Polaris gold / ice-white / candy-red). CLIENT ONLY. Layers, all low-poly Blender MESH pieces (GymAssets.NSGauntletFX_R / _L):
--   * Energy core: NSGV_Core (ice gem on the back-of-hand star), NSGV_CoreHalo (gold 4-point), NSGV_KnuckleSeam. Breathes idle,
--     brighter while lifting, flares on the unleash beat (every UNLEASH_EVERY s while lifting, same constants as DragonAura).
--   (numbers from north-star's "02 Blade Ball study", 10 Dec: trail, wisps, dust rates, the unleash burst)
--   * Wrist wisps: NSGV_WispA (ice) + NSGV_WispB (gold), thin helix ribbons, 1.5 s a lap; 1 at idle, 2 while lifting,
--     none on low graphics.
--   * Fist trail: 1 Trail per fist, gold -> white -> transparent, 0.35 s, 0.25 studs wide -> 0, only while lifting.
--   * Sparkle dust: pooled NSGV_Dust thin 4-point lens stars; idle 2.5/s, lifting 4/s (others 40%, low graphics half).
--   * Rep hit: NSGV_Flash -> NSGV_Shock ring (0.6 -> 1.1, founder 10 Dec) -> dust.
--   * Unleash (every 2.5 s while lifting): 0.3 s glow build, flash + NSGV_Streak lens streak 0.12 s, NSGV_Shock2 gold
--     ring 0 -> 2.2x in 0.35 s, sparks out, dust lingers 0.8 s. All flashes share one cap (never more than 3 a second).
--   * Crit: flash + streak + gold ring 2.5x + halo flare + 8 NSGV_Shard red blades. Fired by MachineClient on the same frame as
--     LiftFX.Critical, which is what drives the aura's crit (NorthStarBig.FireCrit -> DragonAura.Crit), so they hit together.
-- API (MachineClient):  GauntletFX.Rep(character)   every rep's drive     GauntletFX.Crit(character)   a critical lockout
-- LOD: yours = all; others < NEAR: core + wisps + trail, half dust, no rings; others < FAR: core only; past FAR: hidden.
-- Low graphics (SavedQualityLevel 1-3): dust halved, no wisps. Parts are pooled (no Clone/Destroy per hit: the 8 Dec dragon
-- bench showed Clone + Destroy per spark was most of the CPU). Piece frames: every NSGV_* piece of the FX template sits in the
-- gauntlet's own frame next to anchor copies NSG_Ref / NSG_Shell / NSG_Cuff, so the live fit (k wide, L long, c cuff) maps it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserSettings_ = UserSettings()

local GauntletFX = {}
GauntletFX.StepMs = 0

-- palette = north-star's Polaris compass spec (vfx_v2/sheet/build_spec.json, 10 Dec): gold main, ice, white (the Neon cores),
-- candy red (the serpent's stripes)
local GOLD = Color3.fromHex("#FFC94D")
local ICE = Color3.fromHex("#CFEFFF")
local WHITE = Color3.fromHex("#FFFFFF")
local RED = Color3.fromHex("#E0263A")
local NEAR, FAR = 30, 60
local LIFT_HOLD = 1.5 -- the "lifting" state lasts this long after the last rep (= DragonAura UNLEASH_LIFT)
local UNLEASH_EVERY, UNLEASH_FIRST = 2.5, 0.4 -- DragonAura's soft unleash beat while lifting
local FLASH_GAP = 0.34
local DUST_MAX = 24
local LOW_QUALITY = 3

-- ---------- helpers ----------
local function quality(): number
	local ok, gs = pcall(function() return UserSettings_:GetService("UserGameSettings") end)
	if not ok or not gs then return 10 end
	local n = tonumber(string.match(tostring((gs :: any).SavedQualityLevel), "%d+")) or 0
	return n == 0 and 10 or n
end

local function fxTemplate(side: string): Model?
	local assets = ReplicatedStorage:FindFirstChild("GymAssets")
	local m = assets and assets:FindFirstChild("NSGauntletFX_" .. side)
	return (m and m:IsA("Model")) and m or nil
end

local function gauntletsOf(character: Model?): { Model }
	local out = {}
	local folder = character and character:FindFirstChild("Cosmetics")
	if not folder then return out end
	for _, gear in ipairs(folder:GetChildren()) do
		local kind = gear:IsA("Model") and gear:GetAttribute("GearKind")
		if kind == "NSGauntletR" or kind == "NSGauntletL" then table.insert(out, gear) end
	end
	return out
end

local function setup(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
	p.Material = Enum.Material.Neon
end

local function vmul(a: Vector3, b: Vector3): Vector3 return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
local function vdiv(a: Vector3, b: Vector3): Vector3
	return Vector3.new(a.X / math.max(b.X, 1e-3), a.Y / math.max(b.Y, 1e-3), a.Z / math.max(b.Z, 1e-3))
end

-- ---------- rigs ----------
type Attached = { part: BasePart, rel: CFrame, size: Vector3, cuff: boolean, base: number }
type Anim = { part: BasePart, t: number, dur: number, kind: string, at: Vector3, normal: Vector3, size: Vector3, s0: number, s1: number, vel: Vector3?, rot: CFrame? }
type Rig = {
	gear: Model, folder: Folder, ref: BasePart, shell: BasePart, cuff: BasePart?, knuckles: { BasePart },
	tplShell: Vector3, tplCuff: Vector3, relShell: Vector3, relCuff: Vector3, att: { [string]: Attached }, trails: { Trail }, trailAt: { Attachment },
	pool: { [string]: { BasePart } }, tpl: Model, liftUntil: number, liftStart: number, unleashT: number,
	lastFlash: number, spin: number, dustAcc: number, tier: number, flare: number, isLocal: boolean,
}
local rigs: { [Model]: Rig } = {}
local anims: { Anim } = {}

local ATTACHED = { "NSGV_Core", "NSGV_CoreHalo", "NSGV_KnuckleSeam", "NSGV_WispA", "NSGV_WispB" }
local CUFFED = { NSGV_WispA = true, NSGV_WispB = true } -- (they follow the cuff's scale c, the rest the fist's k / L)

local function makeTrail(r: Rig, name: string, width: number, color: ColorSequence, lifetime: number, t0: number)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = name .. "0", name .. "1"
	a0.Parent, a1.Parent = r.shell, r.shell
	local tr = Instance.new("Trail")
	tr.Name = name
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Color = color
	tr.LightEmission, tr.LightInfluence = 1, 0
	tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, t0), NumberSequenceKeypoint.new(1, 1) })
	tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	tr.Lifetime, tr.MinLength, tr.FaceCamera = lifetime, 0.04, false
	tr.Enabled = false
	tr.Parent = r.shell
	table.insert(r.trails, tr)
	table.insert(r.trailAt, a0)
	table.insert(r.trailAt, a1)
	a0:SetAttribute("W", width)
	a1:SetAttribute("W", -width)
end

local function rigOf(gear: Model): Rig?
	local r = rigs[gear]
	if r then return r end
	local side = gear:GetAttribute("GearKind") == "NSGauntletL" and "L" or "R"
	local tpl = fxTemplate(side)
	local ref, shell = gear:FindFirstChild("NSG_Ref", true), gear:FindFirstChild("NSG_Shell", true)
	if not tpl or not (shell and shell:IsA("BasePart")) then return nil end
	local tRef, tShell, tCuff = tpl:FindFirstChild("NSG_Ref"), tpl:FindFirstChild("NSG_Shell"), tpl:FindFirstChild("NSG_Cuff")
	if not (tRef and tRef:IsA("BasePart") and tShell and tShell:IsA("BasePart")) then return nil end
	local cuff = gear:FindFirstChild("NSG_Cuff", true)
	local folder = Instance.new("Folder")
	folder.Name = "GauntletFXv3"
	local knuckles = {}
	for k = 1, 4 do
		local kn = gear:FindFirstChild("NSG_Knuckle" .. k, true)
		if kn and kn:IsA("BasePart") then table.insert(knuckles, kn) end
	end
	r = {
		gear = gear, folder = folder, ref = ref :: any, shell = shell :: BasePart, cuff = (cuff and cuff:IsA("BasePart")) and cuff or nil,
		knuckles = knuckles, tplShell = (tShell :: BasePart).Size, tplCuff = (tCuff and tCuff:IsA("BasePart")) and tCuff.Size or Vector3.one,
		relShell = (tRef :: BasePart).CFrame:PointToObjectSpace((tShell :: BasePart).Position),
		relCuff = (tCuff and tCuff:IsA("BasePart")) and (tRef :: BasePart).CFrame:PointToObjectSpace(tCuff.Position) or Vector3.zero,
		att = {}, trails = {}, trailAt = {}, pool = {}, tpl = tpl, liftUntil = 0, liftStart = 0, unleashT = UNLEASH_FIRST,
		lastFlash = -10, spin = math.random() * 6.28, dustAcc = 0, tier = -1, flare = 0,
		isLocal = gear:IsDescendantOf(Players.LocalPlayer.Character or workspace.Terrain),
	}
	local rr = r :: Rig
	for _, name in ATTACHED do
		local src = tpl:FindFirstChild(name)
		if src and src:IsA("BasePart") then
			local p = src:Clone()
			setup(p)
			p.Parent = folder
			rr.att[name] = { part = p, rel = (tRef :: BasePart).CFrame:ToObjectSpace(src.CFrame), size = src.Size, cuff = CUFFED[name] == true, base = src.Transparency }
		end
	end
	-- (north-star Blade Ball study 10 Dec: gold -> white -> transparent, 0.35 s, 0.25 studs wide -> 0)
	makeTrail(rr, "NSGV_Trail", 0.125, ColorSequence.new(GOLD, WHITE), 0.35, 0)
	folder.Parent = gear
	rigs[gear] = rr
	gear.Destroying:Connect(function() rigs[gear] = nil end)
	return rr
end

-- the live fit's scale: fist k (wide) x L (long) from the shell, cuff c from the cuff (Gear fit v2: fist pieces at
-- fistO * turn * (rel.Position * S), cuff pieces at cuffO * turn * (p.X c, 0.5 k + (p.Y - 0.5) k, p.Z c) on the forearm;
-- the live NSG_Ref has no `turn`, so the frames are rebuilt from the shell and the cuff themselves)
local function scales(r: Rig): (Vector3, number, number)
	local S = vdiv(r.shell.Size, r.tplShell)
	local c = r.cuff and (r.cuff.Size.X / math.max(r.tplCuff.X, 1e-3)) or S.X
	return S, math.min(S.X, S.Y, S.Z), c
end

local function cuffPos(p: Vector3, k: number, c: number): Vector3
	return Vector3.new(p.X * c, 0.5 * k + (p.Y - 0.5) * k, p.Z * c)
end

-- fist frame F (the template's NSG_Ref frame with the fit's turn) and cuff frame G (on the forearm)
local function frames(r: Rig, S: Vector3, c: number): (CFrame, CFrame)
	local F = r.shell.CFrame * CFrame.new(-vmul(r.relShell, S))
	local G = if r.cuff then r.cuff.CFrame * CFrame.new(-cuffPos(r.relCuff, S.X, c)) else F
	return F, G
end

-- a pooled world piece (flash / rings / shards / dust)
local function take(r: Rig, name: string): BasePart?
	local list = r.pool[name]
	if not list then list = {}; r.pool[name] = list end
	local p = table.remove(list)
	if p then return p end
	local src = r.tpl:FindFirstChild(name)
	if not (src and src:IsA("BasePart")) then return nil end
	local c = src:Clone()
	setup(c)
	c.Transparency = 1
	c.Parent = r.folder
	return c
end

local function give(r: Rig, p: BasePart)
	p.Transparency = 1
	if p.Parent and #(r.pool[p.Name] or {}) < DUST_MAX then table.insert(r.pool[p.Name], p) else p:Destroy() end
end

local function knuckleFront(r: Rig, s: number): (Vector3, Vector3)
	local punch = -r.shell.CFrame.UpVector -- the fit's length axis: +Y toward the elbow, -Y knuckles
	local c = Vector3.zero
	for _, k in r.knuckles do c += k.Position end
	c = #r.knuckles > 0 and c / #r.knuckles or r.shell.Position
	return c + punch * 0.28 * s, punch
end

local function play(r: Rig, name: string, dur: number, kind: string, at: Vector3, normal: Vector3, s0: number, s1: number, vel: Vector3?, rot: CFrame?)
	local p = take(r, name)
	if not p then return end
	local src = r.tpl:FindFirstChild(name) :: BasePart
	table.insert(anims, { part = p, t = 0, dur = dur, kind = kind, at = at, normal = normal, size = src.Size, s0 = s0, s1 = s1, vel = vel, rot = rot, rig = r,
		offset = tonumber(src:GetAttribute("Offset")) } :: any)
end

local function dust(r: Rig, n: number, at: Vector3, speed: number, s: number, colors: { Color3 }, life: number?)
	if quality() <= LOW_QUALITY then n = math.ceil(n / 2) end
	for _ = 1, n do
		local d = Vector3.new(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5)
		d = d.Magnitude > 1e-3 and d.Unit or Vector3.yAxis
		local p = take(r, "NSGV_Dust")
		if not p then return end
		p.Color = colors[math.random(1, #colors)]
		local src = r.tpl:FindFirstChild("NSGV_Dust") :: BasePart
		local sz = s * (0.6 + math.random() * 0.8)
		table.insert(anims, { part = p, t = 0, dur = (life or 0.45) * (0.75 + math.random() * 0.5), kind = "dust", at = at + d * 0.2 * s, normal = d,
			size = src.Size, s0 = sz, s1 = sz * 0.3, vel = d * speed * s, rot = CFrame.Angles(0, 0, math.random() * 6.28), rig = r } :: any)
	end
end

-- ---------- events ----------
-- kind: "rep" (every rep: small, founder-approved: flash + ring 0.6 -> 1.1), "unleash" (the 2.5 s beat, north-star study:
-- flash + lens streak 0.12 s, gold ring 0 -> 2.2x in 0.35 s, sparks out, dust lingers 0.8 s), "crit" (ring 2.5x + flash +
-- halo flare + the red blades). Flashes share one cap: never more than 3 a second.
local function hit(r: Rig, kind: string)
	if r.tier >= 3 then return end -- hidden far away
	local _, s = scales(r)
	local at, punch = knuckleFront(r, s)
	local now = os.clock()
	local mine = r.isLocal
	local crit, unleash = kind == "crit", kind == "unleash"
	if kind == "rep" then r.liftUntil = now + LIFT_HOLD end
	r.flare = 1
	local flash = crit or now - r.lastFlash >= FLASH_GAP
	if flash and (mine or r.tier == 1 or crit) then
		r.lastFlash = now
		play(r, "NSGV_Flash", crit and 0.15 or (unleash and 0.12 or 0.08), "flash", at, punch, (crit and 1.5 or (unleash and 1.2 or 1.0)) * s, (crit and 0.6 or 0.4) * s)
		if crit or unleash then play(r, "NSGV_Streak", crit and 0.15 or 0.12, "flash", at, punch, (crit and 1.6 or 1.2) * s, 0.5 * s) end
	end
	if kind == "rep" and flash and mine then -- (others near: no rings on plain reps)
		play(r, "NSGV_Shock", 0.25, "ring", at, punch, 0.6 * s, 1.1 * s)
	end
	if unleash or crit then
		play(r, "NSGV_Shock2", 0.35, "ring", at - punch * 0.1 * s, punch, 0.05 * s, (crit and 2.5 or 2.2) * s)
	end
	if crit then
		play(r, "NSGV_Shock", 0.25, "ring", at, punch, 1.0 * s, 1.9 * s)
		for k = 0, 7 do
			play(r, "NSGV_Shard", 0.3, "shard", at, punch, (k % 2 == 0 and 1 or 0.62) * s, 0, nil, CFrame.Angles(0, 0, k * math.pi / 4 + 0.2))
		end
	end
	local n = crit and 12 or (unleash and 10 or 6)
	if not mine then n = math.ceil(n * 0.4) end
	dust(r, n, at, (crit or unleash) and 7 or 5, 0.09 * s, crit and { GOLD, WHITE, RED } or { GOLD, WHITE, ICE }, (crit or unleash) and 0.8 or 0.45)
end

function GauntletFX.Rep(character: Model?)
	for _, gear in gauntletsOf(character) do
		local r = rigOf(gear)
		if r then hit(r, "rep") end
	end
end

function GauntletFX.Crit(character: Model?)
	for _, gear in gauntletsOf(character) do
		local r = rigOf(gear)
		if r then hit(r, "crit") end
	end
end

-- ---------- per frame ----------
local scanT, qAt, q = 1, -10, 10
local function step(dt: number)
	local t0 = os.clock()
	debug.profilebegin("GauntletFX")
	local cam = workspace.CurrentCamera
	local eye = cam and cam.CFrame.Position or Vector3.zero
	if t0 - qAt > 1 then qAt, q = t0, quality() end
	scanT += dt
	if scanT >= 0.5 then -- pick up new wearers (cheap: a folder scan per player twice a second)
		scanT = 0
		for _, plr in Players:GetPlayers() do
			for _, gear in gauntletsOf(plr.Character) do rigOf(gear) end
		end
	end
	local parts, cfs = {}, {}
	for gear, r in rigs do
		if not gear.Parent or not r.shell.Parent then rigs[gear] = nil; continue end
		r.isLocal = Players.LocalPlayer.Character ~= nil and gear:IsDescendantOf(Players.LocalPlayer.Character)
		local d = (r.shell.Position - eye).Magnitude
		local tier = r.isLocal and 0 or (d < NEAR and 1 or (d < FAR and 2 or 3))
		local lifting = t0 < r.liftUntil
		if tier ~= r.tier then
			r.tier = tier
			for name, a in r.att do
				local show = tier == 0 or (tier == 1) or (tier == 2 and (name == "NSGV_Core" or name == "NSGV_CoreHalo"))
				a.part.LocalTransparencyModifier = show and 0 or 1
			end
		end
		for _, tr in r.trails do tr.Enabled = lifting and tier <= 1 end
		if tier >= 3 then continue end
		local S, s, c = scales(r)
		-- unleash beat while lifting (same rule as the serpent: first at 0.4 s into a set, then every 2.5 s)
		local build = 0
		if lifting then
			r.unleashT -= dt
			if r.unleashT <= 0 then
				r.unleashT = UNLEASH_EVERY
				hit(r, "unleash")
			elseif r.unleashT < 0.3 then
				build = 1 - r.unleashT / 0.3 -- anticipation: the core's glow builds for 0.3 s
			end
		else
			r.unleashT = UNLEASH_FIRST
		end
		r.flare = math.max(0, r.flare - dt * 3)
		local glow = math.max(r.flare, build)
		r.spin += dt * 2 * math.pi / 1.5 -- (study: about 1.5 s per lap)
		local breathe = 0.5 + 0.5 * math.sin(t0 * 2.1)
		local F, G = frames(r, S, c)
		for name, a in r.att do
			local rel = a.rel
			local cf = if a.cuff then G * CFrame.new(cuffPos(rel.Position, S.X, c)) * rel.Rotation
				else F * CFrame.new(vmul(rel.Position, S)) * rel.Rotation
			local k = a.cuff and c or s
			if name == "NSGV_WispA" or name == "NSGV_WispB" then
				-- spin round the cuff's axis (the frame's Y through x = z = 0), B the other way
				local ang = name == "NSGV_WispA" and r.spin or -r.spin * 0.8
				cf = G * CFrame.Angles(0, ang, 0) * G:ToObjectSpace(cf)
				-- (study: 1 wisp at idle, 2 while lifting, none on low graphics)
				local on = q > LOW_QUALITY and (name == "NSGV_WispA" or lifting)
				a.part.Transparency = on and (lifting and 0.05 or 0.3) or 1
			elseif name == "NSGV_CoreHalo" then
				k *= 1 + 0.12 * glow + (lifting and 0.08 or 0)
				a.part.Transparency = math.clamp((lifting and 0.12 or 0.4 - 0.2 * breathe) - 0.3 * glow, 0, 1)
			elseif name == "NSGV_Core" then
				k *= 1 + 0.35 * glow
			end
			a.part.Size = a.size * k
			table.insert(parts, a.part)
			table.insert(cfs, cf)
		end
		-- trail width follows the fit
		for _, at in r.trailAt do
			at.Position = Vector3.new(0, 0, (at:GetAttribute("W") :: number) * S.Z) -- across the knuckle row (the fit's Z)
		end
		-- sparkle dust (study: idle 2.5/s, lifting 4/s on yours; others 40%; low graphics halves)
		if tier <= 1 then
			r.dustAcc += dt * (lifting and 4 or 2.5) * (r.isLocal and 1 or 0.4) * (q <= LOW_QUALITY and 0.5 or 1)
			if r.dustAcc >= 1 then
				r.dustAcc -= 1
				local at = knuckleFront(r, s)
				dust(r, 1, at - (at - r.shell.Position) * 0.6, 1.2, 0.07 * s, { GOLD, WHITE, ICE })
			end
		end
	end
	-- timed pieces: flash (faces the camera), rings (tilted toward the camera), shards (radiate), dust (drift + fall)
	for i = #anims, 1, -1 do
		local a: any = anims[i]
		a.t += dt
		local f = a.t / a.dur
		if f >= 1 or not a.part.Parent then
			table.remove(anims, i)
			give(a.rig, a.part)
			continue
		end
		local ease = 1 - (1 - f) * (1 - f)
		local sc = a.s0 + (a.s1 - a.s0) * ease
		local toCam = (eye - a.at).Magnitude > 1e-3 and (eye - a.at).Unit or Vector3.zAxis
		local cf
		if a.kind == "flash" then
			cf = CFrame.lookAt(a.at, a.at + toCam)
			a.part.Transparency = f * f
		elseif a.kind == "ring" then
			local n = a.normal:Lerp(toCam, 0.55).Unit
			cf = CFrame.lookAt(a.at, a.at + n)
			a.part.Transparency = 0.1 + 0.9 * f
		elseif a.kind == "shard" then
			-- blades shoot out (0 -> 1) and thin out; the rot turns each round the punch axis
			local n = a.normal:Lerp(toCam, 0.5).Unit
			local grow = math.sin(math.min(1, f * 1.6) * math.pi / 2)
			sc = a.s0 * (0.3 + 0.7 * grow)
			-- (a MeshPart scales about its box centre: the blade's centre sits Offset studs out along its +Y at template size)
			cf = CFrame.lookAt(a.at, a.at + n) * a.rot * CFrame.new(0, (a.offset or 0) * sc, 0)
			a.part.Transparency = f > 0.6 and (f - 0.6) / 0.4 or 0
		else -- dust
			a.vel = a.vel * (1 - math.min(1, 4 * dt)) + Vector3.new(0, -3 * dt, 0)
			a.at += a.vel * dt
			cf = CFrame.lookAt(a.at, a.at + toCam) * a.rot
			a.part.Transparency = f * f
		end
		a.part.Size = a.size * math.max(sc, 0.01)
		table.insert(parts, a.part)
		table.insert(cfs, cf)
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
	debug.profileend()
	GauntletFX.StepMs = GauntletFX.StepMs * 0.95 + (os.clock() - t0) * 1000 * 0.05
end

RunService.RenderStepped:Connect(step)

return GauntletFX
