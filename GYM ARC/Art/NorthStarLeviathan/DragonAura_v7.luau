--!strict
-- DragonAura (ReplicatedStorage.Shared.VFX.DragonAura), CLIENT ONLY.
-- The NORTH STAR serpent dragon that coils around a player wearing the North Star aura (8 Dec 2026, worker north-star-pack;
-- owner: "wanna make north star have like a creature, like a north star serpent dragon").
-- Study: Art/NorthStarDragon/study.md. Model: GymAssets.NorthStarDragon = MeshParts Head, Seg01..Seg12, Tail
-- (mesh forward = +Z after the 3D Importer, back = +Y; FLIP turns them to the path) + Neon Head_Glow / Tail_Glow that ride their owner. Each piece carries
-- attributes from Blender (build_info.json, set by install_dragon.lua): Arc = distance of its spine point behind the
-- neck, Joint = its spine point relative to its own centre (piece space). Model attribute Diam = body thickness.
-- No bones: the neck flies a path in the player's root space, every piece sits on that path at its Arc.
--
-- API (lift-vfx wires it from the Config.LiftFX NorthStar entry / the aura equip):
--   DragonAura.Attach(character, isLocal)   spawn (idempotent). isLocal = the camera's own character.
--   DragonAura.Detach(character)
--   DragonAura.Rep(character)               quick surge loop (0.6 s at 4x speed) + flash
--   DragonAura.Crit(character)              rears up over the head, roar flash, settles in 0.8 s
--   DragonAura.OnRoar = function(character, headCFrame) end   optional hook for a burst / shockwave
-- Rules: anchored, CanCollide/CanQuery/CanTouch off, no shadows; hidden past 60 studs and on low graphics;
-- other players get the light version (30 Hz, no light, no sparks).
-- v2 (8 Dec, PEPPERMINT + owner "sharp tip spike with vfx looking nice", vs Blade Ball): small SHARP mesh VFX, no sprites:
--   * sparks = tiny clones of the dragon's own Blender 4-point star (Tail_Glow mesh), Neon, spinning, shrinking: gold/white
--     off the tail star, mint off the two whisker tips (template Head_Glow attributes TipA / TipB, piece space);
--   * a thin gold->mint Trail off the tail star (two attachments 0.1 apart, solid colour, no texture);
--   * rep = a crackle of shards off the body; crit = a burst off the head + one big star flash.
-- v3 (8 Dec, founder review): the head sat ON the player and the body lay on the floor. Now:
--   * size comes from the player's HEAD: the dragon's skull is ~1.35 x the player's head height long (model attr HeadLen
--     = the head piece length, SKULL_FRAC of it is skull), so the head is about the player's head size;
--   * the coil radius keeps every piece >= CLEAR (2 studs) off the torso and head: R = torso half-size + CLEAR + the
--     dragon's own half-width (mane), never hugged in on the camera side;
--   * it flies in the AIR: heights stay between the hips and above the head (never below the hips), riding a 2-wave
--     curve so the slim body reads as elegant S-curves; crit rears up >= CLEAR above the head.

-- v6 (9 Dec, owner shot of the NORTH STAR PACK: "only make the serpent dragon move when the player lifts ... the circle is
-- its head and the other one on the other shoulder is its tail ... must have idle animation"):
--   * REST (default): the serpent drapes over the shoulders like a stole: neck + head on the RIGHT shoulder looking
--     forward, body behind the neck, tail over the LEFT shoulder hanging down the front. It rides the UpperTorso, so it
--     follows walking / lying on a bench. Idle: breathing, head sway + slow look-around, tail flick.
--   * LIFT: every rep (and crit) wakes it for ACTIVE_HOLD s: it blends (MIX_TIME) into the old coil / surge / rear, then
--     settles back onto the shoulders.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserSettings_ = UserSettings()

local DragonAura = {}
DragonAura.OnRoar = nil :: ((Model, CFrame) -> ())?
DragonAura.StepMs = 0

-- tuning (study.md: Leviathan helix ~2 turns, ~1 turn / 6-8 s; ours 1.25 turns, 7 s / turn)
local TURN_TIME = 7
local SURGE_MUL, SURGE_TIME = 4, 0.6
-- v5c (9 Dec): SETTLE 0.8 -> 1.8: the fast drop from the rear back to the coil was a straight dive (chord/arc 0.97)
local REAR_UP, REAR_HOLD, SETTLE = 1.2, 0.45, 1.8 -- body widths above the head, seconds
local RISE = 0.5 -- v5c: 0.25 s shot the head straight up (chord/arc 0.90)
local CLEAR = 2 -- studs between any dragon piece and the torso / head
local HEAD_K = 1.35 -- dragon skull length = HEAD_K x the player's head height
local SKULL_FRAC = 0.78 -- skull part of the head piece's length (the rest is horns / mane behind the neck)
local LOD_DIST = 60
-- v3 phone budget (founder 8 Dec: 6 dragons on screen): other players' dragons update at 30 Hz within NEAR_DIST, at
-- FAR_HZ out to LOD_DIST, hidden past it. Detail (Neon blade edges, tail trail) only on yours + the near ones.
local NEAR_DIST = 30
local FAR_HZ = 12
-- (9 Dec, owner: "the north star serpent doesnt move smoothly") near ones (the stand, the Store preview, players
-- next to you) now update EVERY frame while the CPU budget allows (LOAD >= SMOOTH_LOAD); 30 Hz only when it is tight.
-- At 30 Hz on a 60 fps screen the serpent moved every other frame: it read as steppy.
local SMOOTH_LOAD = 0.8
-- the body box is re-read every 2-5 s; the new numbers ease in at this rate (1/s) instead of jumping (a posed body's
-- arms going up changed the box: the head target popped)
local MEASURE_EASE = 5
local LOW_QUALITY = 3 -- SavedQualityLevel <= this (1-10 scale, 0 = auto) hides it
local CAM_DIP = 0.35 -- on the camera side the head dips (as a share of the hip-to-head span) so it passes below the face
-- the 3D Importer brought the meshes in facing +Z (head toward -LookVector): turn each piece round its spine
local FLIP = CFrame.Angles(0, math.pi, 0)
local ACTIVE_HOLD = 3 -- v6: seconds the coil stays awake after the last rep / crit
local MIX_TIME = 0.8 -- v6: blend time shoulders <-> coil (9 Dec: 0.55 -> 0.8, the settle onto the shoulders stopped hard)

local function template(): Model?
	local assets = ReplicatedStorage:FindFirstChild("GymAssets")
	local m = assets and assets:FindFirstChild("NorthStarDragon")
	return (m and m:IsA("Model")) and m or nil
end

local function quality(): number
	local ok, gs = pcall(function() return UserSettings_:GetService("UserGameSettings") end)
	if not ok or not gs then return 10 end
	local q = (gs :: any).SavedQualityLevel
	local n = tonumber(string.match(tostring(q), "%d+")) or 0
	return n == 0 and 10 or n
end

type Rig = {
	character: Model, root: BasePart, isLocal: boolean, model: Model,
	pieces: { BasePart }, arcs: { number }, joints: { Vector3 }, base: { Vector3 }, scale: number, diam: number,
	followers: { { part: BasePart, owner: number, rel: CFrame, size: Vector3 } }, total: number,
	hist: { Vector3 }, dist: { number }, -- head path in root space, newest last, cumulative arc length
	theta: number, t: number, surge: number, rear: number, rearT: number, roared: boolean,
	halfW: number, width: number, top: number, waist: number, measuredAt: number, torsoR: number, headH: number, headLen: number,
	light: PointLight?, acc: number, visible: boolean,
	sparkTpl: BasePart?, sparkBase: Vector3, tailGlow: BasePart?, headGlow: BasePart?, tipA: Vector3, tipB: Vector3,
	edge: BasePart?, trail: Trail?, detail: boolean?,
	emitTail: number, emitWh: number, floor: number?,
	active: number, mix: number, dr: any?,
	neckUp: boolean, bulbs: any?, bulbAt: number, bulbN: number, -- v7
	goal: any?, -- (9 Dec) the last measure's numbers, eased in by easeMeasure
}

-- ---------- sharp spark VFX (mesh shards) ----------
local SPARK_MAX = 90
-- v7 (23 Dec, POLARIS LEVIATHAN, owner: "completely redesign it" + "it must look like Christmas"): snow blue instead of mint;
-- a model with the attribute NeckUp holds its head up beside the player's (belly forward); bulbs (attribute Bulb) twinkle.
local GOLD, WHITE, MINT, RED = Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 250, 240), Color3.fromRGB(190, 232, 255), Color3.fromRGB(235, 30, 45)
type Spark = { part: BasePart, pos: Vector3, vel: Vector3, rot: CFrame, spin: Vector3, age: number, life: number, base: Vector3, grow: boolean, pool: { BasePart } }
local BUDGET_MS = 1.0 -- on-device CPU budget for ALL dragons; over it, spark emission scales down (to 30% min)
local LOAD = 1
local POOL_MAX = 40 -- dead spark parts kept per dragon for reuse (Clone + Destroy per spark was most of the CPU)
local sparks: { Spark } = {}

local function spark(r: any, pos: Vector3, vel: Vector3, color: Color3, size: number, life: number, grow: boolean?)
	local tpl = r.sparkTpl
	if not tpl or #sparks >= SPARK_MAX then return end
	r.pool = r.pool or {}
	local p = table.remove(r.pool) or tpl:Clone()
	p.Color = color
	p.Transparency = 0
	local base = r.sparkBase * (size / math.max(r.sparkBase.Y, 0.01))
	p.Size = base
	if p.Parent ~= r.model then p.Parent = r.model end
	table.insert(sparks, {
		part = p, pos = pos, vel = vel, age = 0, life = life, base = base, grow = grow == true, pool = r.pool,
		rot = CFrame.Angles(math.random() * 6.28, math.random() * 6.28, math.random() * 6.28),
		spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 14,
	})
end

local function stepSparks(dt: number)
	if #sparks == 0 then return end
	local parts, cfs = {}, {}
	for i = #sparks, 1, -1 do
		local s = sparks[i]
		s.age += dt
		if s.age >= s.life or not s.part.Parent then
			if s.part.Parent and #s.pool < POOL_MAX then
				s.part.Transparency = 1
				table.insert(s.pool, s.part)
			else
				s.part:Destroy()
			end
			table.remove(sparks, i)
			continue
		end
		local f = s.age / s.life
		s.vel = s.vel * (1 - math.min(1, 3.5 * dt)) + Vector3.new(0, -5 * dt, 0)
		s.pos += s.vel * dt
		s.part.Size = s.grow and s.base * (0.6 + 1.4 * f) or s.base * (1 - 0.75 * f)
		s.part.Transparency = f * f
		table.insert(parts, s.part)
		table.insert(cfs, CFrame.new(s.pos) * s.rot * CFrame.Angles(s.spin.X * s.age, s.spin.Y * s.age, s.spin.Z * s.age))
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end

local function emit(r: any, dt: number)
	local s = r.scale
	local n = #r.pieces
	-- tail star: gold + white sparks streaming back off the tip
	local tg = r.tailGlow
	if tg then
		r.emitTail += dt * (r.surge > 0 and 40 or 16) * LOAD
		local back = (r.pieces[n].Position - r.pieces[n - 1].Position)
		back = back.Magnitude > 1e-3 and back.Unit or Vector3.yAxis
		while r.emitTail >= 1 do
			r.emitTail -= 1
			local jitter = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			spark(r, tg.Position + jitter * 0.15 * s, back * (2.5 + math.random() * 2) * s + jitter * 3 * s,
				math.random() < 0.6 and GOLD or WHITE, (0.10 + math.random() * 0.08) * s * 1.6, 0.35 + math.random() * 0.2)
		end
	end
	-- whisker tips: mint sparks
	local hg = r.headGlow
	if hg then
		r.emitWh += dt * (r.surge > 0 and 24 or 9) * LOAD
		while r.emitWh >= 1 do
			r.emitWh -= 1
			local tip = hg.CFrame * ((math.random() < 0.5 and r.tipA or r.tipB) * s)
			local jitter = Vector3.new(math.random() - 0.5, math.random() * 0.3, math.random() - 0.5)
			spark(r, tip, jitter * 2.2 * s + Vector3.new(0, -0.6 * s, 0), MINT, (0.08 + math.random() * 0.06) * s * 1.6, 0.3 + math.random() * 0.2)
		end
	end
end

local function crackle(r: any, count: number, speed: number)
	local s = r.scale
	for k = 1, count do
		local p = r.pieces[math.random(1, #r.pieces)]
		local out = (p.Position - r.root.Position) * Vector3.new(1, 0, 1)
		out = out.Magnitude > 1e-3 and out.Unit or Vector3.xAxis
		local v = (out + Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5)).Unit * speed * s
		local c = ({ WHITE, RED, MINT, GOLD })[math.random(1, 4)]
		spark(r, p.Position, v, c, (0.14 + math.random() * 0.1) * s * 1.6, 0.25 + math.random() * 0.15)
	end
end

local rigs: { [Model]: Rig } = {}
local conn: RBXScriptConnection? = nil

-- v5b (8 Dec, owner shot serpent_lying_on_floor.png: "the serpent rn is like this" = a straight diagonal stick on the floor,
-- head on the carpet). Causes + fixes:
--   * the body sat on a path SHORTER than itself whenever the scale grew after Attach (the avatar's head loads late / grows):
--     sample() then extrapolated the tail as a straight line. Now every scale change re-rolls the path (preroll).
--   * on a bench the root lies on its back: measure() worked in the TILTED root frame (heights = along the body) and
--     ToEulerAnglesYXZ's yaw jumped near vertical. Now both use an UPRIGHT frame with a stable yaw (yawOf).
--   * a floor clamp: the head path (and so every piece) stays >= FLOOR_GAP + its own size above what is under the root.
local FLOOR_GAP = 0.5
local COIL_GAP = 1.6 -- v5c: studs between the torso and the coil's inner edge (founder: 1.5-2.5)
local function yawOf(root: BasePart): number
	local cf = root.CFrame
	local f = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	if f.Magnitude < 0.35 then f = Vector3.new(cf.UpVector.X, 0, cf.UpVector.Z) end -- lying down: the head's direction
	if f.Magnitude < 1e-3 then return 0 end
	return math.atan2(-f.X, -f.Z)
end
local function uprightCF(root: BasePart): CFrame
	return CFrame.new(root.Position) * CFrame.Angles(0, yawOf(root), 0)
end
local preroll: (any) -> () = function() end

-- body size in root space, from the character's visible parts (muscle meshes included), every 2 s
local CORNERS = { Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1),
	Vector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1) }
local EASED = { "halfW", "torsoR", "top", "waist", "floor" }
local EASED_DR = { "shX", "shY", "zf", "zb", "headBack" }
local measureRaw: (Rig) -> ()
local function measure(r: Rig)
	if r.measuredAt == nil or r.measuredAt <= 0 or not r.dr then
		measureRaw(r) -- the first read (and no drape yet): straight in
		r.goal = nil
		return
	end
	local old = {}
	for _, k in EASED do old[k] = r[k] end
	local oldDr = r.dr
	measureRaw(r)
	local goal = {}
	for _, k in EASED do
		if type(old[k]) == "number" and type(r[k]) == "number" then goal[k] = r[k]; r[k] = old[k] end
	end
	if oldDr and r.dr and oldDr.part == r.dr.part then
		goal.dr = r.dr
		local keep = table.clone(r.dr)
		for _, k in EASED_DR do keep[k] = oldDr[k] end
		r.dr = keep
	end
	r.goal = goal
end
local function easeMeasure(r: Rig, h: number)
	local goal = r.goal
	if not goal then return end
	local a = 1 - math.exp(-MEASURE_EASE * h)
	for _, k in EASED do
		local g = goal[k]
		if g then r[k] += (g - r[k]) * a end
	end
	if goal.dr and r.dr then
		for _, k in EASED_DR do r.dr[k] += (goal.dr[k] - r.dr[k]) * a end
	end
end
measureRaw = function(r: Rig)
	local root = r.root
	local inv = uprightCF(root):Inverse()
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, d in r.character:GetDescendants() do
		if d:IsA("BasePart") and d ~= root and d.Transparency < 1 and not d:FindFirstAncestorOfClass("Accessory") then
			local c = inv * d.CFrame
			local h = d.Size / 2
			for _, s in CORNERS do
				local p = c * (h * s)
				lo, hi = lo:Min(p), hi:Max(p)
			end
		end
	end
	if lo.X == math.huge then
		lo, hi = Vector3.new(-1, -3, -0.5), Vector3.new(1, 2.5, 0.5)
	end
	r.halfW = math.max(hi.X - lo.X, hi.Z - lo.Z) / 2
	local torso = r.character:FindFirstChild("UpperTorso") or r.character:FindFirstChild("Torso")
	r.width = (torso and torso:IsA("BasePart")) and math.max(torso.Size.X, 1) or 2
	-- torso radius around the root's vertical axis (muscle meshes on the torso count: widest of torso / chest parts)
	local tr = 1
	for _, nm in { "UpperTorso", "LowerTorso", "Torso" } do
		local tp = r.character:FindFirstChild(nm)
		if tp and tp:IsA("BasePart") then
			local c = inv * tp.CFrame
			tr = math.max(tr, Vector2.new(c.X, c.Z).Magnitude + math.max(tp.Size.X, tp.Size.Z) / 2)
		end
	end
	for _, d in r.character:GetDescendants() do -- muscle meshes welded to the torso (Chest / Pec / Ab ...)
		if d:IsA("BasePart") and d.Transparency < 1 and not d:FindFirstAncestorOfClass("Accessory") then
			local n = string.lower(d.Name)
			if string.find(n, "chest") or string.find(n, "pec") or string.find(n, "ab") or string.find(n, "lat") or string.find(n, "back") then
				local c = inv * d.CFrame
				tr = math.max(tr, Vector2.new(c.X, c.Z).Magnitude + math.max(d.Size.X, d.Size.Z) / 2)
			end
		end
	end
	r.torsoR = math.min(tr, r.halfW)
	local head = r.character:FindFirstChild("Head")
	r.headH = (head and head:IsA("BasePart")) and math.max(head.Size.Y, 0.6) or 1.2
	r.top, r.waist = hi.Y, (lo.Y + hi.Y) / 2 - (hi.Y - lo.Y) * 0.08
	-- floor under the root (the bench top when lying on one), in root space
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { r.character, r.model, workspace:FindFirstChild("AuraLocal") :: any }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -14, 0), rp)
	r.floor = if hit then hit.Position.Y - root.Position.Y else lo.Y
	-- (9 Dec, founder check: the coil went through the Comp Bench's bar sleeves / end caps in 18 of 80 frames) lying on a
	-- machine: the coil's low edge goes above the highest part of THAT machine inside the coil's circle (bar, plates,
	-- J-hooks; read from the machine model, most of its parts are CanQuery off). Upright players keep the normal coil.
	r.clear = nil
	if hit and root.CFrame.UpVector.Y < 0.5 then
		local mach = hit.Instance:FindFirstAncestorOfClass("Model")
		while mach and mach.Parent and mach.Parent:IsA("Model") do mach = mach.Parent end
		if mach and mach ~= r.character then
			local R = r.torsoR + COIL_GAP + 0.6 * (r.scale or 1) + 1
			local rp0 = root.Position
			local top = -math.huge
			for _, d in mach:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 0.95 then
					local ax = math.abs(d.CFrame.RightVector.Y) * d.Size.X / 2 + math.abs(d.CFrame.UpVector.Y) * d.Size.Y / 2 + math.abs(d.CFrame.LookVector.Y) * d.Size.Z / 2
					local reach = math.max(d.Size.X, d.Size.Y, d.Size.Z) / 2
					local flat = Vector2.new(d.Position.X - rp0.X, d.Position.Z - rp0.Z).Magnitude - reach
					local ty = d.Position.Y + ax
					if flat < R and ty > rp0.Y - 1 and ty < rp0.Y + 7 and ty > top then top = ty end
				end
			end
			if top > -math.huge then r.clear = top - rp0.Y end
		end
	end
	-- (9 Dec, owner: the NORTH STAR PACK stand's price got covered) a character can carry DragonCeilY (a world height):
	-- the coil's head path eases up to it and never past it (the stand mannequin: the header's stock + price sit above)
	local ceil = r.character:GetAttribute("DragonCeilY")
	r.ceil = if type(ceil) == "number" then ceil - root.Position.Y - 0.3 else nil
	-- v6 shoulder drape: the upper torso's box (muscle stage meshes included) in the torso's own frame
	local tp = r.character:FindFirstChild("UpperTorso") or r.character:FindFirstChild("Torso")
	if tp and tp:IsA("BasePart") then
		local tinv = tp.CFrame:Inverse()
		local tlo, thi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, d in r.character:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 and not d:FindFirstAncestorOfClass("Accessory")
				and (d == tp or string.find(d.Name, "UpperTorso", 1, true)) then
				local c = tinv * d.CFrame
				local h = d.Size / 2
				for _, s in CORNERS do
					local p = c * (h * s)
					tlo, thi = tlo:Min(p), thi:Max(p)
				end
			end
		end
		local hb = 0
		local hd = r.character:FindFirstChild("Head")
		if hd and hd:IsA("BasePart") then hb = (tinv * hd.CFrame).Z + hd.Size.Z / 2 end
		r.dr = { part = tp, shX = math.max(-tlo.X, thi.X) * 0.8, shY = thi.Y, zf = tlo.Z, zb = thi.Z, headBack = hb }
	else
		r.dr = nil
	end
	r.measuredAt = os.clock()
	-- scale the pieces so the dragon's skull is HEAD_K x the player's head height long
	local s = (r.headH * HEAD_K) / math.max(r.headLen * SKULL_FRAC, 0.01)
	if r.neckUp and r.dr then s *= math.clamp(math.sqrt(r.dr.shX / math.max(r.headH * 0.87, 0.1)), 1, 1.35) end -- v7: longer on wide shoulders, so the tail still drapes
	if math.abs(s - r.scale) / r.scale > 0.03 then
		r.scale = s
		for i, p in r.pieces do p.Size = r.base[i] * s end
		for _, f in r.followers do f.part.Size = f.size * s end
		if #r.hist > 0 then preroll(r) end -- the longer body needs a longer path (no straight extrapolated tail)
		local tg = r.tailGlow
		if tg then
			for _, a in tg:GetChildren() do
				if a:IsA("Attachment") then a.Position = Vector3.new(0, (a.Position.Y > 0 and 0.05 or -0.05) * s, 0) end
			end
		end
	end
end

-- where the head wants to be (root space) at the rig's current phase
local function headTarget(r: Rig, camLocal: Vector3?): Vector3
	-- v3: every piece stays CLEAR studs off the torso + head (the dragon's own half-width: mane / whiskers, ~0.7 x scale)
	-- v5c (9 Dec, founder review: frames 5-8 of the v5b sheet = a STRAIGHT bar across the bench) a flat wide circle seen
	-- edge-on reads as a line: the coil is tighter (1.5-2.5 studs off the body) and the height makes ONE full S-wave per
	-- body length, so from any side the body is a wave / helix, never a straight line
	local R = r.torsoR + COIL_GAP + 0.6 * r.scale
	local a = r.theta + (r.spin or 0) -- spin: the extra turn a rear adds (it rises and settles as a tight helix)
	-- in the AIR: hips .. just above the head, a 2-wave curve so the slim body trails in S-curves
	-- never near the floor: the head path stays above the floor by the gap + the body's own thickness (+ it always
	-- has at least 2.5 studs of height span, so a lying body gets a coil ABOVE it, not one on the bench)
	local lowY = math.max(r.waist, (r.floor or -10) + FLOOR_GAP + r.diam * r.scale * 0.9)
	if r.clear then lowY = math.max(lowY, r.clear + 0.8 + r.diam * r.scale * 0.9) end -- above the machine's bar (lying)
	local span = math.max((r.top + 0.6) - lowY, 2.5)
	local bodyAng = math.max((r.total * r.scale) / R, 0.8) -- the angle the whole body covers on this circle
	local k = 2 * math.pi / bodyAng * 1.6 -- 1.6 S-bends per body length (measured: chord/arc up to 0.84 at 0.95, 0.83 on the stand at 1.3)
	local wave = 0.75 * math.sin(a * k) + 0.25 * math.sin(a * 0.6 + 0.7)
	local x, z = math.cos(a) * R, math.sin(a) * R
	-- the owner's camera side: pass below the face (never below the hips). v5c: the dip lowers the wave's CENTRE and
	-- shrinks its swing, so the low point never hits the lowY clamp (a clamped run = a flat straight bar)
	local w = 0
	if camLocal then w = math.max(0, (x * camLocal.X + z * camLocal.Z) / R) end
	local w2 = w * w * (CAM_DIP / 0.35)
	local y = lowY + span * ((0.6 - 0.25 * w2) + (0.44 - 0.12 * w2) * wave) + 0.03 * span * math.sin(r.t * (2 * math.pi / 2.2))
	y = math.max(y, lowY)
	local p = Vector3.new(x, y, z)
	if r.rear > 0 then -- CRITICAL: rear up over the head, facing forward
		-- (Play test 8 Dec) a straight lift read as a pole: rise as a spiral that keeps circling over the head,
		-- v3: high enough (head top + CLEAR + its own size) and wide enough that it never touches the head
		-- v5c (9 Dec): the old lerp to a point spinning at 2.2x the coil's angle cut a straight chord on the way back
		-- down (chord/arc 0.97). Now ONE angle: the radius tightens and the height climbs, so rise, hold and settle are
		-- all a helix round the head (the spin speeds the turn up while it rears)
		local e = r.rear * r.rear * (3 - 2 * r.rear)
		local upY = math.max(r.top + CLEAR + 1.2 * r.scale + REAR_UP * 0.5, lowY + span)
		local rr = R * (1 - 0.45 * e)
		local yy = y + (upY - y) * e + span * 0.25 * e * (1 - e) * 4 * math.sin(a * k) -- the S-wave stays on the way up / down
		p = Vector3.new(math.cos(a) * rr, yy, math.sin(a) * rr)
	end
	if r.ceil then -- a soft ceiling (tanh knee): the path rounds off under it, never a flat clamped bar
		local hi = r.ceil - 0.5 * r.diam * r.scale
		local knee = hi - 1.2
		if p.Y > knee then p = Vector3.new(p.X, knee + 1.2 * math.tanh((p.Y - knee) / 1.2), p.Z) end
	end
	return p
end

local function push(r: Rig, p: Vector3)
	local n = #r.hist
	local d = n > 0 and (r.dist[n] + (p - r.hist[n]).Magnitude) or 0
	-- (9 Dec, smoothness) the path's newest point is the head: a point closer than 0.08 studs to the one before used to be
	-- DROPPED, so the head (and every piece behind it) moved in 0.08-stud steps. Now it moves the live tip instead.
	if n > 0 and (p - r.hist[n]).Magnitude < 1e-3 then return end -- (no zero-length piece: its direction would be NaN)
	if n > 1 and (r.hist[n] - r.hist[n - 1]).Magnitude < 0.08 then
		r.hist[n] = p
		r.dist[n] = r.dist[n - 1] + (p - r.hist[n - 1]).Magnitude
		return
	end
	table.insert(r.hist, p)
	table.insert(r.dist, d)
	-- trim the tail of the path once it is longer than the whole dragon + margin
	local need = r.total * r.scale + 2
	while #r.hist > 3 and d - r.dist[2] > need do
		table.remove(r.hist, 1)
		table.remove(r.dist, 1)
	end
end

-- the point on the path `back` studs behind the newest point, and the path direction there
local function sample(r: Rig, back: number, j: number?): (Vector3, Vector3, number)
	local n = #r.hist
	local want = r.dist[n] - back
	for i = math.min(j or n, n), 2, -1 do
		if r.dist[i - 1] <= want then
			local a, b = r.hist[i - 1], r.hist[i]
			local f = (want - r.dist[i - 1]) / math.max(r.dist[i] - r.dist[i - 1], 1e-4)
			return a:Lerp(b, f), (b - a).Unit, i
		end
	end
	local a, b = r.hist[1], r.hist[math.min(2, n)]
	local dir = (b - a).Magnitude > 1e-4 and (b - a).Unit or Vector3.zAxis
	return a - dir * (r.dist[1] - want), dir, 2
end

-- v6: the shoulder drape path in WORLD space, head (neck point) first, with its cumulative length. Torso space:
-- +X right, +Y up, -Z forward. Idle: breathing, head sway, tail flick (all small, slow).
local function catmull(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local t2, t3 = t * t, t * t * t
	return 0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3)
end
local function drapePath(r: Rig): ({ Vector3 }, { number }, CFrame, Vector3)
	local d = r.dr
	local tcf = d.part.CFrame
	local t = r.t
	local br = 0.5 * r.diam * r.scale + 0.12 -- body radius above the skin
	local shX, shY, zf, zb = d.shX, d.shY, d.zf, d.zb
	local zn = math.max(zb * 0.7, d.headBack) + br + 0.1 -- behind the neck, clear of the back of the head
	local breath = 0.05 * math.sin(t * 2 * math.pi / 3.2)
	local swayX, bobY = 0.1 * math.sin(t * 0.8), 0.07 * math.sin(t * 1.25 + 0.4)
	local flick = math.sin(t * 2.3)
	local ctrl = { -- head first
		Vector3.new(shX * 1.12 + swayX, shY + br * 0.55 + bobY + breath, zf * 0.3),
		Vector3.new(shX * 1.0, shY + br * 0.8 + breath, zb * 0.35),
		Vector3.new(shX * 0.55, shY + br * 0.9 + breath, zn),
		Vector3.new(0, shY + br * 0.45 + breath * 0.6, zn + 0.15),
		Vector3.new(-shX * 0.6, shY + br * 0.85 + breath, zn),
		Vector3.new(-shX * 0.95, shY + br * 0.9 + breath, zf * 0.25),
		Vector3.new(-shX * 1.0 + 0.1 * flick, shY - 0.7, zf - br * 0.8 - 0.05 * flick),
		Vector3.new(-shX * 1.02 + 0.25 * math.sin(t * 2.3 - 0.9), shY - 1.9, zf - br - 0.15 * math.sin(t * 2.3 + 0.2)),
	}
	if r.neckUp then -- the neck climbs in front of the right shoulder; the first point is the neck, the head rides on it
		-- hx: always clear of the player's face, on the smallest body too; the sway only goes outward
		local hx = math.max(shX * 1.38, r.headH * 0.5 + br * 1.1 + 0.3)
		ctrl[1] = Vector3.new(hx * 0.93, shY + br * 0.85 + breath, zf * 0.6)
		table.insert(ctrl, 1, Vector3.new(hx + (swayX + 0.1) * 0.5, shY + br + 0.12 + bobY * 0.5 + breath, zf - 0.38))
		table.insert(ctrl, 1, Vector3.new(hx + swayX + 0.1, shY + br + 0.5 + bobY + breath, zf - 0.65))
	end
	local pts, dist = {}, {}
	local nC = #ctrl
	for k = 1, nC - 1 do
		local p0, p1, p2, p3 = ctrl[math.max(k - 1, 1)], ctrl[k], ctrl[k + 1], ctrl[math.min(k + 2, nC)]
		for s = 0, 5 do
			if s > 0 or k == 1 then
				local w = tcf * catmull(p0, p1, p2, p3, s / 6)
				local m = #pts
				table.insert(dist, m > 0 and dist[m] + (w - pts[m]).Magnitude or 0)
				table.insert(pts, w)
			end
		end
	end
	local last = tcf * ctrl[nC]
	table.insert(dist, dist[#pts] + (last - pts[#pts]).Magnitude)
	table.insert(pts, last)
	return pts, dist, tcf, tcf * Vector3.new(0, shY - 0.8, 0)
end
-- point + direction (toward the head) `back` studs from the neck along the drape path
local function sampleDrape(pts: { Vector3 }, dist: { number }, back: number, j: number): (Vector3, Vector3, number)
	local n = #pts
	for i = math.max(j, 2), n do
		if dist[i] >= back then
			local a, b = pts[i - 1], pts[i]
			local f = (back - dist[i - 1]) / math.max(dist[i] - dist[i - 1], 1e-4)
			local d = a - b
			return a:Lerp(b, f), d.Magnitude > 1e-4 and d.Unit or Vector3.zAxis, i
		end
	end
	local a, b = pts[n - 1], pts[n]
	local d = (a - b).Magnitude > 1e-4 and (a - b).Unit or Vector3.zAxis
	return b - d * (back - dist[n]), d, n
end

local function place(r: Rig)
	local rootCF = uprightCF(r.root)
	local n = #r.pieces
	local parts = table.create(n + #r.followers) :: { BasePart }
	local j = #r.hist
	local cfs = table.create(n + #r.followers) :: { CFrame }
	local m = r.dr and r.mix or 1
	local e = m * m * (3 - 2 * m)
	local dpts, ddist, tcf, centre
	if e < 1 then dpts, ddist, tcf, centre = drapePath(r) end
	local dj = 2
	for i, p in r.pieces do
		local wpos, wdir, wup = Vector3.zero, Vector3.zAxis, Vector3.yAxis
		if e > 0 then
			if i > 1 and r.arcs[i] < r.arcs[i - 1] then j = #r.hist end -- (arcs grow head -> tail; reset if not)
			local pos, dir
			pos, dir, j = sample(r, r.arcs[i] * r.scale, j)
			local out = Vector3.new(pos.X, 0, pos.Z)
			out = out.Magnitude > 1e-3 and out.Unit or Vector3.xAxis
			local up = (out - dir * out:Dot(dir))
			up = up.Magnitude > 1e-3 and up.Unit or Vector3.yAxis
			-- the head keeps its crown up (a world-up blend) so the face always reads; harder while rearing
			if i == 1 then up = (up * (1 - 0.6 - 0.3 * r.rear) + Vector3.yAxis * (0.6 + 0.3 * r.rear)).Unit end
			wpos, wdir, wup = rootCF * pos, rootCF:VectorToWorldSpace(dir), rootCF:VectorToWorldSpace(up)
		end
		if e < 1 then
			if i > 1 and r.arcs[i] < r.arcs[i - 1] then dj = 2 end
			local pos, dir
			pos, dir, dj = sampleDrape(dpts, ddist, r.arcs[i] * r.scale, dj)
			local out = pos - centre -- the back of the body faces away from the shoulders
			if r.neckUp then -- raised neck: belly forward, back behind
				local k = math.sqrt(math.clamp(1 - r.arcs[i] * r.scale / 2.4, 0, 1))
				out = out.Unit * (1 - k) + (tcf.UpVector * 0.35 - tcf.LookVector) * k
			end
			local up = out - dir * out:Dot(dir)
			up = up.Magnitude > 1e-3 and up.Unit or tcf.UpVector
			if i == 1 then
				-- idle look-around: the head turns slowly left / right and a little down, crown up
				-- base: turned ~25 deg OUT from the player's face (the head rests on the right shoulder, looks forward-out)
				local look = -0.45 + 0.3 * math.sin(r.t * 0.5) + 0.1 * math.sin(r.t * 1.7)
				dir = (CFrame.fromAxisAngle(tcf.UpVector, look) * (dir - tcf.UpVector * 0.2)).Unit
				if r.neckUp then
					local lk = 0.12 + 0.22 * math.sin(r.t * 0.5) + 0.06 * math.sin(r.t * 1.7) -- (+ = toward the player's right, never into the face)
					dir = (CFrame.fromAxisAngle(tcf.UpVector, -math.max(lk, -0.05)) * (tcf.LookVector - tcf.UpVector * 0.12)).Unit
					up = tcf.UpVector
				end
				up = (up * 0.3 + tcf.UpVector * 0.7)
				up = (up - dir * up:Dot(dir)).Unit
			end
			wpos = e > 0 and pos:Lerp(wpos, e) or pos
			wdir = e > 0 and dir:Lerp(wdir, e).Unit or dir
			wup = e > 0 and up:Lerp(wup, e).Unit or up
		end
		parts[i] = p
		cfs[i] = CFrame.lookAt(wpos, wpos + wdir, wup) * FLIP * CFrame.new(-r.joints[i] * r.scale)
	end
	for k, f in r.followers do
		local rel = f.rel
		parts[n + k] = f.part
		cfs[n + k] = cfs[f.owner] * (rel - rel.Position + rel.Position * r.scale)
	end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- v3: a client-made folder in workspace, NOT the CurrentCamera (Play test 8 Dec: the menu's PLAY button swaps the
-- camera object, which took the dragon with it). Made on the client, so it never replicates.
local function fxFolder(): Folder
	local f = workspace:FindFirstChild("DragonFX")
	if not f then
		f = Instance.new("Folder")
		f.Name = "DragonFX"
		f.Parent = workspace
	end
	return f :: Folder
end

local function setVisible(r: Rig, on: boolean)
	if r.visible == on then return end
	r.visible = on
	r.model.Parent = on and fxFolder() or nil
end

local qAt, qVal = -1, 10
local function step(dt: number)
	local t0 = os.clock()
	debug.profilebegin("DragonAura")
	local cam = workspace.CurrentCamera
	if t0 - qAt > 1 then qAt, qVal = t0, quality() end
	local q = qVal
	for ch, r in rigs do
		if not ch.Parent or not r.root.Parent then
			DragonAura.Detach(ch)
			continue
		end
		local camDist = cam and (cam.CFrame.Position - r.root.Position).Magnitude or 0
		setVisible(r, camDist <= LOD_DIST and q > LOW_QUALITY)
		if not r.visible then continue end
		-- others: light version, 30 Hz near, FAR_HZ further out; detail (edges, trail) only on yours + near ones
		local near = r.isLocal or camDist < NEAR_DIST
		if r.detail ~= near then
			r.detail = near
			if r.edge then r.edge.Transparency = near and 0 or 1 end
			if r.trail then r.trail.Enabled = near end
		end
		r.acc += dt
		if not r.isLocal and r.acc < (if near then (if LOAD >= SMOOTH_LOAD then 0 else 1 / 30) else 1 / FAR_HZ) then continue end
		local h = r.acc
		r.acc = 0
		if os.clock() - r.measuredAt > (r.isLocal and 2 or 5) then measure(r) end
		easeMeasure(r, h)
		r.t += h
		-- v6: awake only while lifting (reps / crit), else rest on the shoulders
		r.active = math.max(0, r.active - h)
		if r.rearT > 0 then r.active = math.max(r.active, 0.5) end
		r.mix = math.clamp(r.mix + (r.active > 0 and 1 or -1) * h / MIX_TIME, 0, 1)
		local mul = 1
		if r.surge > 0 then
			local f = r.surge / SURGE_TIME
			mul = 1 + (SURGE_MUL - 1) * math.sin(f * math.pi)
			r.surge = math.max(0, r.surge - h)
		end
		-- (9 Dec, smoothness) the coil path keeps going (slower) while it rests on the shoulders: it used to stop, and on the
		-- next rep the head jumped from the stale end of the path to the new target (a pop at every surge start). The speed
		-- eases with the blend: 35% resting -> 100% awake.
		local em = r.mix * r.mix * (3 - 2 * r.mix)
		r.theta += h * mul * (if r.dr then 0.35 + 0.65 * em else 1) * 2 * math.pi / TURN_TIME
		r.spin = (r.spin or 0) + h * r.rear * 2.5 * 2 * math.pi / TURN_TIME
		if r.rearT > 0 then -- rise 0.25 s, hold, settle
			r.rearT -= h
			local total = RISE + REAR_HOLD + SETTLE
			local e = total - r.rearT
			r.rear = e < RISE and e / RISE or (e < RISE + REAR_HOLD and 1 or math.max(0, r.rearT / SETTLE))
			if not r.roared and e >= RISE then
				r.roared = true
				if r.light then r.light.Brightness = 6 end
				if r.isLocal then
					local hp = r.pieces[1].Position
					spark(r, hp, Vector3.zero, GOLD, 1.6 * r.scale, 0.35, true) -- one big sharp star flash
					for _ = 1, 22 do
						local v = Vector3.new(math.random() - 0.5, math.random() * 0.9, math.random() - 0.5).Unit * (10 + math.random() * 6) * r.scale
						spark(r, hp, v, ({ WHITE, RED, MINT, GOLD })[math.random(1, 4)], (0.16 + math.random() * 0.12) * r.scale * 1.6, 0.35 + math.random() * 0.2)
					end
				end
				local hook = DragonAura.OnRoar
				if hook then task.spawn(hook, ch, r.pieces[1].CFrame) end
			end
		else
			r.rear = 0
		end
		if r.light then r.light.Brightness = math.max(1.2, r.light.Brightness - h * 12) end
		local camLocal: Vector3? = nil
		if r.isLocal and cam then
			local v = CFrame.Angles(0, yawOf(r.root), 0):VectorToObjectSpace(cam.CFrame.Position - r.root.Position)
			v = Vector3.new(v.X, 0, v.Z)
			camLocal = v.Magnitude > 1e-3 and v.Unit or nil
		end
		push(r, headTarget(r, camLocal)) -- (always: the coil path stays fresh while it rests, see theta)
		place(r)
		if r.bulbs and near and os.clock() - r.bulbAt > 0.45 then -- string lights: every third bulb rests, in turn
			r.bulbAt, r.bulbN = os.clock(), r.bulbN + 1
			for k, b in r.bulbs do b.part.Color = if (k + r.bulbN) % 3 == 0 then b.dim else b.color end
		end
		if r.isLocal then emit(r, h * (0.3 + 0.7 * r.mix)) end
	end
	stepSparks(dt)
	debug.profileend()
	-- CPU cost of the whole step (all rigs + sparks), ms, smoothed: the phone-budget check reads this
	DragonAura.StepMs = DragonAura.StepMs * 0.95 + (os.clock() - t0) * 1000 * 0.05
	LOAD = math.clamp(BUDGET_MS / math.max(DragonAura.StepMs, 1e-3), 0.3, 1)
end

-- pre-roll the path so it spawns already coiled; long enough for the whole body (+ a turn)
preroll = function(r: any)
	r.hist, r.dist = {}, {}
	local th, t = r.theta, r.t
	local R = r.torsoR + COIL_GAP + 0.6 * r.scale
	local turns = math.max(1.5, (r.total * r.scale + 2) / (2 * math.pi * R) + 0.5)
	local frames = math.ceil(turns * TURN_TIME * 60)
	for k = frames, 0, -1 do
		r.theta = th - k / 60 * 2 * math.pi / TURN_TIME
		r.t = t - k / 60
		push(r, headTarget(r, nil))
	end
	r.theta, r.t = th, t
end

function DragonAura.Attach(character: Model, isLocal: boolean?)
	if rigs[character] then return end
	local tpl = template()
	local root = character:FindFirstChild("HumanoidRootPart")
	if not tpl or not root or not root:IsA("BasePart") then return end
	local model = tpl:Clone()
	model.Name = "NorthStarDragon"
	local pieces: { BasePart } = {}
	local names = { "Head" }
	for k = 1, 99 do
		if not model:FindFirstChild(string.format("Seg%02d", k)) then break end
		table.insert(names, string.format("Seg%02d", k))
	end
	table.insert(names, "Tail")
	local arcs, joints, base = {}, {}, {}
	local total = 0
	for _, nm in names do
		local p = model:FindFirstChild(nm)
		if p and p:IsA("BasePart") then
			table.insert(pieces, p)
			table.insert(arcs, tonumber(p:GetAttribute("Arc")) or 0)
			table.insert(joints, (p:GetAttribute("Joint") :: Vector3?) or Vector3.zero)
			table.insert(base, p.Size)
			total = math.max(total, arcs[#arcs])
		end
	end
	if #pieces < 3 then model:Destroy() return end
	local followers = {}
	for _, d in model:GetChildren() do
		local owner = d:IsA("BasePart") and d:GetAttribute("Owner")
		if owner then
			local oi = table.find(names, owner)
			local op = model:FindFirstChild(owner)
			if oi and op and op:IsA("BasePart") then
				table.insert(followers, { part = d :: BasePart, owner = oi, rel = op.CFrame:ToObjectSpace((d :: BasePart).CFrame), size = (d :: BasePart).Size })
			end
		end
	end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Massless = true
		end
	end
	local r: Rig = {
		character = character, root = root, isLocal = isLocal == true, model = model,
		pieces = pieces, arcs = arcs, joints = joints, base = base, scale = 1, diam = tonumber(model:GetAttribute("Diam")) or 1,
		followers = followers, total = total,
		hist = {}, dist = {}, theta = math.random() * 2 * math.pi, t = 0, surge = 0, rear = 0, rearT = 0, roared = false,
		halfW = 1.5, width = 2, top = 2.5, waist = 0, measuredAt = 0, light = nil, acc = 0, visible = false,
		torsoR = 1, headH = 1.2, headLen = tonumber(model:GetAttribute("HeadLen")) or 3.5,
		sparkTpl = nil, sparkBase = Vector3.one, tailGlow = nil, headGlow = nil, tipA = Vector3.zero, tipB = Vector3.zero,
		emitTail = 0, emitWh = 0, edge = nil, trail = nil, detail = nil,
		active = 0, mix = 0, dr = nil,
		neckUp = model:GetAttribute("NeckUp") == true, bulbs = nil, bulbAt = 0, bulbN = 0,
	}
	for _, f in followers do
		if f.part:GetAttribute("Bulb") then
			r.bulbs = r.bulbs or {}
			table.insert(r.bulbs, { part = f.part, color = f.part.Color, dim = f.part.Color:Lerp(Color3.new(0, 0, 0), 0.62) })
		end
	end
	local ed = model:FindFirstChild("Head_Edge")
	if ed and ed:IsA("BasePart") then r.edge = ed end
	-- sparks + trail (v2)
	local tg = model:FindFirstChild("Tail_Glow")
	local hg = model:FindFirstChild("Head_Glow")
	if tg and tg:IsA("BasePart") then
		r.tailGlow = tg
		local star = model:FindFirstChild("Spark_Star") -- the little 4-point star the sparks are cut from (never shown itself)
		local st = (if star and star:IsA("BasePart") then star else tg):Clone()
		st:ClearAllChildren()
		for k in st:GetAttributes() do st:SetAttribute(k, nil) end
		st.Material = Enum.Material.Neon
		r.sparkTpl, r.sparkBase = st, st.Size
		if star then star:Destroy() end
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, 0.05, 0), Vector3.new(0, -0.05, 0)
		a0.Parent, a1.Parent = tg, tg
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = ColorSequence.new(GOLD, MINT)
		tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
		tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		tr.Lifetime, tr.LightEmission, tr.FaceCamera, tr.MinLength = 0.35, 1, true, 0.05
		tr.Parent = tg
		r.trail = tr
	end
	if hg and hg:IsA("BasePart") then
		r.headGlow = hg
		r.tipA = (hg:GetAttribute("TipA") :: Vector3?) or Vector3.new(hg.Size.X * 0.42, 0, -hg.Size.Z * 0.38)
		r.tipB = (hg:GetAttribute("TipB") :: Vector3?) or Vector3.new(-hg.Size.X * 0.42, 0, hg.Size.Z * 0.38)
	end
	if r.isLocal then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = Color3.fromHex("FFE7EA"), 8, 1.2, false
		l.Parent = pieces[1]
		r.light = l
	end
	measure(r)
	preroll(r)
	rigs[character] = r
	if not conn then conn = RunService.RenderStepped:Connect(step) end
end

function DragonAura.Detach(character: Model)
	local r = rigs[character]
	if not r then return end
	rigs[character] = nil
	r.model:Destroy()
	if not next(rigs) and conn then
		conn:Disconnect()
		conn = nil
	end
end

function DragonAura.Rep(character: Model)
	local r = rigs[character]
	if not r then return end
	r.surge = SURGE_TIME
	r.active = ACTIVE_HOLD
	if r.light then r.light.Brightness = 3.5 end
	if r.isLocal and r.visible then crackle(r, 14, 9) end
end

function DragonAura.Crit(character: Model)
	local r = rigs[character]
	if not r then return end
	r.rearT = RISE + REAR_HOLD + SETTLE
	r.active = math.max(r.active, RISE + REAR_HOLD + SETTLE + 0.5)
	r.roared = false
end

function DragonAura.Has(character: Model): boolean
	return rigs[character] ~= nil
end

-- wire to the North Star aura (lift-fx hooks, Art/NorthStarBig/patch_hooks.luau). Only when
-- Config.LiftFX.northStarCentre == "dragon"; the claws stand down by themselves in that case.
local inited = false
function DragonAura.Init()
	if inited then return end
	inited = true
	local Players = game:GetService("Players")
	local ok, Big = pcall(function() return require(ReplicatedStorage.Shared.VFX.NorthStarBig) end)
	if not ok or type(Big) ~= "table" or not Big.OnAttach then return end
	local function on(): boolean return Big.Centre and Big.Centre() == "dragon" end
	Big.OnAttach:Connect(function(character: Model)
		if on() then DragonAura.Attach(character, character == Players.LocalPlayer.Character) end
	end)
	Big.OnDetach:Connect(function(character: Model) DragonAura.Detach(character) end)
	Big.OnRep:Connect(function(character: Model) DragonAura.Rep(character) end)
	Big.OnCrit:Connect(function(character: Model) DragonAura.Crit(character) end)
	-- test trigger: workspace attribute TestDragon = "rep:<n>" / "crit:<n>" plays it on your own dragon (Test* is cleared on save)
	workspace:GetAttributeChangedSignal("TestDragon"):Connect(function()
		local v = tostring(workspace:GetAttribute("TestDragon") or "")
		local ch = Players.LocalPlayer.Character
		if not ch then return end
		local dummy = workspace:FindFirstChild("TestDragonDummy")
		if string.sub(v, 1, 6) == "attach" and dummy then DragonAura.Attach(dummy, false) return end
		if string.find(v, "dummy", 1, true) and dummy then ch = dummy end
		if string.sub(v, 1, 3) == "rep" then DragonAura.Rep(ch) elseif string.sub(v, 1, 4) == "crit" then DragonAura.Crit(ch) end
	end)
	-- backup sweep (Play test 8 Dec: the aura can attach before this script starts, so the hook is missed):
	-- every player whose Aura attribute is NorthStar gets the dragon, and loses it when the aura changes
	task.spawn(function()
		while true do
			if on() then
				for _, plr in Players:GetPlayers() do
					local ch = plr.Character
					if ch and ch:FindFirstChild("HumanoidRootPart") then
						local wearing = plr:GetAttribute("Aura") == "NorthStar"
						if wearing and not rigs[ch] then
							DragonAura.Attach(ch, plr == Players.LocalPlayer)
						elseif not wearing and rigs[ch] then
							DragonAura.Detach(ch)
						end
					end
				end
			else
				-- (8 Dec, admin panel: dragon off on this server) every dragon goes
				for ch in pairs(rigs) do DragonAura.Detach(ch) end
			end
			task.wait(1)
		end
	end)
end

return DragonAura
