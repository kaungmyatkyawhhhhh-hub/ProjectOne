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

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserSettings_ = UserSettings()

local DragonAura = {}
DragonAura.OnRoar = nil :: ((Model, CFrame) -> ())?
DragonAura.StepMs = 0

-- tuning (study.md: Leviathan helix ~2 turns, ~1 turn / 6-8 s; ours 1.25 turns, 7 s / turn)
local TURN_TIME = 7
local SURGE_MUL, SURGE_TIME = 4, 0.6
local REAR_UP, REAR_HOLD, SETTLE = 1.2, 0.45, 0.8 -- body widths above the head, seconds
local CLEAR = 2 -- studs between any dragon piece and the torso / head
local HEAD_K = 1.35 -- dragon skull length = HEAD_K x the player's head height
local SKULL_FRAC = 0.78 -- skull part of the head piece's length (the rest is horns / mane behind the neck)
local LOD_DIST = 60
-- v3 phone budget (founder 8 Dec: 6 dragons on screen): other players' dragons update at 30 Hz within NEAR_DIST, at
-- FAR_HZ out to LOD_DIST, hidden past it. Detail (Neon blade edges, tail trail) only on yours + the near ones.
local NEAR_DIST = 30
local FAR_HZ = 12
local LOW_QUALITY = 3 -- SavedQualityLevel <= this (1-10 scale, 0 = auto) hides it
local CAM_DIP = 0.35 -- on the camera side the head dips (as a share of the hip-to-head span) so it passes below the face
-- the 3D Importer brought the meshes in facing +Z (head toward -LookVector): turn each piece round its spine
local FLIP = CFrame.Angles(0, math.pi, 0)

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
	emitTail: number, emitWh: number,
}

-- ---------- sharp spark VFX (mesh shards) ----------
local SPARK_MAX = 90
local GOLD, WHITE, MINT, RED = Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 250, 240), Color3.fromRGB(150, 255, 210), Color3.fromRGB(235, 30, 45)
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
				math.random() < 0.6 and GOLD or WHITE, (0.10 + math.random() * 0.08) * s * 2.9, 0.35 + math.random() * 0.2)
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
			spark(r, tip, jitter * 2.2 * s + Vector3.new(0, -0.6 * s, 0), MINT, (0.08 + math.random() * 0.06) * s * 2.9, 0.3 + math.random() * 0.2)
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
		spark(r, p.Position, v, c, (0.14 + math.random() * 0.1) * s * 2.9, 0.25 + math.random() * 0.15)
	end
end

local rigs: { [Model]: Rig } = {}
local conn: RBXScriptConnection? = nil

-- body size in root space, from the character's visible parts (muscle meshes included), every 2 s
local CORNERS = { Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1),
	Vector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1) }
local function measure(r: Rig)
	local root = r.root
	local inv = root.CFrame:Inverse()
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
	r.measuredAt = os.clock()
	-- scale the pieces so the dragon's skull is HEAD_K x the player's head height long
	local s = (r.headH * HEAD_K) / math.max(r.headLen * SKULL_FRAC, 0.01)
	if math.abs(s - r.scale) / r.scale > 0.03 then
		r.scale = s
		for i, p in r.pieces do p.Size = r.base[i] * s end
		for _, f in r.followers do f.part.Size = f.size * s end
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
	local R = r.torsoR + CLEAR + 0.75 * r.scale
	local a = r.theta
	-- in the AIR: hips .. just above the head, a 2-wave curve so the slim body trails in S-curves
	local lowY = r.waist
	local span = (r.top + 0.6) - lowY
	local wave = 0.62 * math.sin(a * 0.8) + 0.38 * math.sin(a * 2.4 + 0.7)
	local y = lowY + span * (0.55 + 0.45 * wave) + 0.12 * math.sin(r.t * (2 * math.pi / 2.2))
	local x, z = math.cos(a) * R, math.sin(a) * R
	if camLocal then -- the owner's camera side: pass below the face (never below the hips)
		local w = math.max(0, (x * camLocal.X + z * camLocal.Z) / R)
		y -= w * w * CAM_DIP * span
	end
	y = math.max(y, lowY)
	local p = Vector3.new(x, y, z)
	if r.rear > 0 then -- CRITICAL: rear up over the head, facing forward
		-- (Play test 8 Dec) a straight lift read as a pole: rise as a spiral that keeps circling over the head,
		-- v3: high enough (head top + CLEAR + its own size) and wide enough that it never touches the head
		local up = Vector3.new(math.cos(a * 2.2) * R * 0.7, r.top + CLEAR + 1.2 * r.scale + REAR_UP * 0.5, math.sin(a * 2.2) * R * 0.7 - 0.15 * R)
		local e = r.rear * r.rear * (3 - 2 * r.rear)
		p = p:Lerp(up, e)
	end
	return p
end

local function push(r: Rig, p: Vector3)
	local n = #r.hist
	local d = n > 0 and (r.dist[n] + (p - r.hist[n]).Magnitude) or 0
	if n > 0 and (p - r.hist[n]).Magnitude < 0.08 then return end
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

local function place(r: Rig)
	local rootCF = CFrame.new(r.root.Position) * CFrame.fromEulerAnglesYXZ(0, select(2, r.root.CFrame:ToEulerAnglesYXZ()), 0)
	local n = #r.pieces
	local parts = table.create(n + #r.followers) :: { BasePart }
	local j = #r.hist
	local cfs = table.create(n + #r.followers) :: { CFrame }
	for i, p in r.pieces do
		if i > 1 and r.arcs[i] < r.arcs[i - 1] then j = #r.hist end -- (arcs grow head -> tail; reset if not)
		local pos, dir
		pos, dir, j = sample(r, r.arcs[i] * r.scale, j)
		local out = Vector3.new(pos.X, 0, pos.Z)
		out = out.Magnitude > 1e-3 and out.Unit or Vector3.xAxis
		local up = (out - dir * out:Dot(dir))
		up = up.Magnitude > 1e-3 and up.Unit or Vector3.yAxis
		-- the head keeps its crown up (a world-up blend) so the face always reads; harder while rearing
		if i == 1 then up = (up * (1 - 0.6 - 0.3 * r.rear) + Vector3.yAxis * (0.6 + 0.3 * r.rear)).Unit end
		parts[i] = p
		cfs[i] = rootCF * CFrame.lookAt(pos, pos + dir, up) * FLIP * CFrame.new(-r.joints[i] * r.scale)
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
		if not r.isLocal and r.acc < (near and 1 / 30 or 1 / FAR_HZ) then continue end
		local h = r.acc
		r.acc = 0
		if os.clock() - r.measuredAt > (r.isLocal and 2 or 5) then measure(r) end
		r.t += h
		local mul = 1
		if r.surge > 0 then
			local f = r.surge / SURGE_TIME
			mul = 1 + (SURGE_MUL - 1) * math.sin(f * math.pi)
			r.surge = math.max(0, r.surge - h)
		end
		r.theta += h * mul * 2 * math.pi / TURN_TIME
		if r.rearT > 0 then -- rise 0.25 s, hold, settle
			r.rearT -= h
			local total = 0.25 + REAR_HOLD + SETTLE
			local e = total - r.rearT
			r.rear = e < 0.25 and e / 0.25 or (e < 0.25 + REAR_HOLD and 1 or math.max(0, r.rearT / SETTLE))
			if not r.roared and e >= 0.25 then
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
			local yaw = select(2, r.root.CFrame:ToEulerAnglesYXZ())
			local v = CFrame.fromEulerAnglesYXZ(0, yaw, 0):VectorToObjectSpace(cam.CFrame.Position - r.root.Position)
			v = Vector3.new(v.X, 0, v.Z)
			camLocal = v.Magnitude > 1e-3 and v.Unit or nil
		end
		push(r, headTarget(r, camLocal))
		place(r)
		if r.isLocal then emit(r, h) end
	end
	stepSparks(dt)
	debug.profileend()
	-- CPU cost of the whole step (all rigs + sparks), ms, smoothed: the phone-budget check reads this
	DragonAura.StepMs = DragonAura.StepMs * 0.95 + (os.clock() - t0) * 1000 * 0.05
	LOAD = math.clamp(BUDGET_MS / math.max(DragonAura.StepMs, 1e-3), 0.3, 1)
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
	}
	local ed = model:FindFirstChild("Head_Edge")
	if ed and ed:IsA("BasePart") then r.edge = ed end
	-- sparks + trail (v2)
	local tg = model:FindFirstChild("Tail_Glow")
	local hg = model:FindFirstChild("Head_Glow")
	if tg and tg:IsA("BasePart") then
		r.tailGlow = tg
		local st = tg:Clone()
		st:ClearAllChildren()
		for k in st:GetAttributes() do st:SetAttribute(k, nil) end
		st.Material = Enum.Material.Neon
		r.sparkTpl, r.sparkBase = st, tg.Size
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
	-- pre-roll the path so it spawns already coiled
	local th = r.theta
	for k = 600, 0, -1 do
		r.theta = th - k / 60 * 2 * math.pi / TURN_TIME
		r.t = -k / 60
		push(r, headTarget(r, nil))
	end
	r.theta, r.t = th, 0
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
	if r.light then r.light.Brightness = 3.5 end
	if r.isLocal and r.visible then crackle(r, 14, 9) end
end

function DragonAura.Crit(character: Model)
	local r = rigs[character]
	if not r then return end
	r.rearT = 0.25 + REAR_HOLD + SETTLE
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
			end
			task.wait(1)
		end
	end)
end

return DragonAura
