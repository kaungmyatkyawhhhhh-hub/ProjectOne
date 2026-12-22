-- NKWorld.Enemies: draws every monster from the snapshots: walk, hit, slow, exposed, dash into a bush or behind a tree, BOO, stun, death.
-- Only pictures: positions, damage and hiding are the server's. Far or off-screen monsters are posed less often.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("NK"):WaitForChild("Config"))
local Models = require(script.Parent.Models)
local Snapshot = require(script.Parent.Snapshot)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)
local Cameras = require(script.Parent.Cameras)

local Enemies = {}
local ctx: any
local snap = Snapshot.new()
local ents: { [number]: any } = {}
local dead: { [number]: boolean } = {}
local pools: { [string]: { any } } = {}
local halos: { any } = {} -- sets of three stars that circle over somebody dizzy
local bossDying: any = nil
local bossAt: number? = nil -- the boss stays out of sight until then (the arrival)
local bushOf: { [number]: number } = {} -- monster id -> the bush it sneaked into
local booAt: { [number]: number } = {}
local foundAt = -10 -- when somebody found the boss
local rad, ANG, V3, sin, cos, abs = math.rad, CFrame.Angles, Vector3.new, math.sin, math.cos, math.abs
local WHITE, GOLD, RED = Color3.new(1, 1, 1), Color3.fromRGB(255, 214, 70), Color3.fromRGB(255, 92, 72)
local DUST, LEAF, LEAF2, MINT = Color3.fromRGB(150, 136, 140), Color3.fromRGB(142, 214, 70), Color3.fromRGB(178, 236, 98), Color3.fromRGB(150, 255, 226)
local COLORS = {
	Gloop = Color3.fromRGB(255, 104, 178), Zip = Color3.fromRGB(255, 222, 60),
	Chonk = Color3.fromRGB(142, 92, 236), Boss = Color3.fromRGB(78, 214, 170), Visit = Color3.fromRGB(78, 214, 170),
}
local BOSS_STRIDE = 5
local FACE_UP = rad(7) -- faces look up a little: most players look down at them
-- a bunch fills the 12 studs of the road in lanes: { lanes, studs between them }; ids count up, so neighbours take different lanes
local LANES = { Gloop = { 3, 3.3 }, Zip = { 4, 2.6 }, Chonk = { 2, 4.4 } }
local BAR_SEE = 110 -- health bars only this near
local pops: { any } = {} -- groups that go up together, see kill()

------------------------------------------------------------------ the road, rounded off in the bends and measured once
local LENGTH = Config.PathLength
local ROAD_AT: { Vector3 }, ROAD_DIR: { Vector3 } = {}, {}
for i = 0, math.ceil(LENGTH) do
	local soft = math.min(4, i, LENGTH - i)
	local at, dir = Config.pointAt(i)
	if soft >= 1 then
		local a, b = Config.pointAt(i - soft), Config.pointAt(i + soft)
		at, dir = (a + b) / 2, (b - a).Unit
	end
	ROAD_AT[i + 1], ROAD_DIR[i + 1] = at, dir
end
-- side = studs to the right of the middle
function Enemies.road(dist: number, side: number): (Vector3, Vector3)
	local i = math.clamp(math.floor(dist), 0, #ROAD_AT - 2)
	local dir = ROAD_DIR[i + 1]:Lerp(ROAD_DIR[i + 2], dist - i)
	return ROAD_AT[i + 1]:Lerp(ROAD_AT[i + 2], dist - i) + V3(-dir.Z, 0, dir.X) * side, dir
end
local onRoad = Enemies.road

-- how far beside the middle of the road this one walks
local function laneOf(kind: string, id: number): number
	local lane = LANES[kind]
	return if lane then (id % lane[1] - (lane[1] - 1) / 2) * lane[2] + ((id * 0.618) % 1 - 0.5) * 0.7 else 0
end

------------------------------------------------------------------ models
local function makeBar(rig: any)
	local boss = rig.kind == "Boss" -- only used on a visit; in the boss fight the bar is on the screen
	local g = Instance.new("BillboardGui")
	-- in pixels: as easy to read far away as near, and never huge
	local small = workspace.CurrentCamera.ViewportSize.Y < 500
	local wide = (if boss then 130 else 58) * (if small then 0.7 else 1)
	g.Size, g.LightInfluence, g.Enabled = UDim2.fromOffset(wide, if small then 8 else 11), 0, false
	g.MaxDistance = if boss then 160 else BAR_SEE
	g.StudsOffsetWorldSpace = V3(0, rig.height - rig.offs[1].Y * rig.base + (if boss then 3 else 0.9), 0)
	g.Adornee = rig.parts[1]
	local back = Instance.new("Frame")
	back.Size, back.BorderSizePixel, back.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.fromRGB(30, 18, 40)
	back.Parent = g
	local fill = Instance.new("Frame")
	fill.Position, fill.BorderSizePixel = UDim2.fromScale(0.04, 0.18), 0
	fill.Parent = back
	g.Parent = rig.model
	rig.bar, rig.fill = g, fill
end

local function build(kind: string): any
	local rig = Models.new(kind, nil, ctx.folder)
	makeBar(rig)
	return rig
end

local function take(kind: string): any
	if kind == "Visit" then
		kind = "Boss"
	end
	return table.remove(pools[kind]) or build(kind)
end

local function dropStars(ent: any)
	if ent.halo then
		for _, s in ent.halo do
			s.CFrame = Models.HIDE
		end
		table.insert(halos, ent.halo)
		ent.halo = nil
	end
end

local function fadeRig(rig: any, fade: number)
	if fade ~= (rig.fade or 0) then
		rig.fade = fade
		for _, p in rig.parts do
			p.LocalTransparencyModifier = fade
		end
	end
end

local function give(ent: any)
	local rig = ent.rig
	dropStars(ent)
	Models.reset(rig)
	rig.bar.Enabled = false
	rig.hp = nil
	fadeRig(rig, 0)
	table.insert(pools[rig.kind], rig)
end

function Enemies.start(c: any)
	ctx = c
	for i = 1, 4 do
		halos[i] = {}
		for k = 1, 3 do
			local p = Instance.new("Part")
			p.Name, p.Shape = "DizzyStar", Enum.PartType.Ball
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Material, p.Color, p.CFrame = Enum.Material.Neon, GOLD, Models.HIDE
			p.Parent = ctx.folder
			halos[i][k] = p
		end
	end
	-- as many as an ordinary run shows at once, so no model is built in the middle of a wave; a few a frame, so joining never freezes
	local want = { Boss = 1, Gloop = 40, Zip = 44, Chonk = 14 }
	for kind in want do
		pools[kind] = {}
	end
	task.spawn(function()
		local made = 0
		for _, kind in { "Boss", "Gloop", "Zip", "Chonk" } do
			for _ = 1, want[kind] do
				table.insert(pools[kind], build(kind))
				made += 1
				if made % 6 == 0 and not ctx.lab then
					task.wait()
				end
			end
		end
	end)
end

function Enemies.push(buf: any)
	local clock, map = Snapshot.decode(buf)
	if clock and map then
		snap:push(clock, map, os.clock())
	end
end

local function release(ent: any)
	if ents[ent.id] == ent then
		ents[ent.id] = nil
	end
	give(ent)
end

function Enemies.clear()
	for _, ent in ents do
		give(ent)
	end
	for _, list in { ents, dead, pops, bushOf, booAt } :: { any } do
		table.clear(list)
	end
	snap:reset()
	bossDying, bossAt, foundAt = nil, nil, -10
end

function Enemies.holdBoss(untilT: number)
	bossAt = untilT
end

function Enemies.get(id: number): any
	return ents[id]
end

-- where shots should land
function Enemies.aim(ent: any): Vector3
	return ent.pos + V3(0, ent.rig.height * 0.45, 0)
end

-- the boss, or the boss on a visit
function Enemies.boss(): any
	for _, ent in ents do
		if ent.boss then
			return ent
		end
	end
	return nil
end

function Enemies.near(pos: Vector3, radius: number): { any }
	local list = {}
	for _, ent in ents do
		if not ent.hidden and ((ent.pos - pos) * V3(1, 0, 1)).Magnitude <= radius then
			table.insert(list, ent)
		end
	end
	return list
end

-- a blast throws bodies up for a blink. Only a picture: the Sim never moves them.
function Enemies.knock(pos: Vector3, radius: number)
	if ctx.reduced then
		return
	end
	for _, ent in Enemies.near(pos, radius) do
		if not ent.boss and not ent.trip and not (ent.hop and ctx.t - ent.hop < 0.3) then
			ent.hop, ent.hopH = ctx.t, (if ent.kind == "Chonk" then 2 else 4) * (0.8 + math.random() * 0.4)
		end
	end
end

function Enemies.hit(id: number, dmg: number, big: boolean)
	local ent = ents[id]
	if not ent or ent.hidden then
		return
	end
	ent.punch = 1
	if ctx.t - ent.hitUntil > 0.25 then
		ent.hitUntil = ctx.t + 0.09 -- blinks, even when nine Hunters shoot at once
	end
	local top = ent.pos + V3(0, ent.rig.height + 0.8, 0)
	Effects.number(top, tostring(math.floor(dmg + 0.5)), if big then GOLD else WHITE, big and (ent.boss or ent.kind == "Chonk"))
end

------------------------------------------------------------------ deaths
-- the body swells for a blink; whoever dies beside it in that time joins the same burst
local function kill(ent: any, coins: number)
	if ents[ent.id] ~= ent or ent.popping then
		return
	end
	dead[ent.id] = true
	ent.popping, ent.dying = true, true
	local group
	for _, g in pops do
		if (g.pos - ent.pos).Magnitude < 11 then
			group = g
			break
		end
	end
	if not group then
		group = { at = ctx.t + 0.09, pos = ent.pos, list = {}, coins = 0 }
		table.insert(pops, group)
	end
	table.insert(group.list, ent)
	group.coins += coins
end

local function burst(g: any)
	local size, mid = 0, Vector3.zero
	for _, ent in g.list do
		mid += Enemies.aim(ent) / #g.list
		size += if ent.kind == "Chonk" then 3 else 1
	end
	local ground = V3(mid.X, 0, mid.Z)
	local color = COLORS[g.list[1].kind]
	Effects.poof(mid, color, math.min(2 + size * 0.5, 7), math.min(6 + size * 2, 22))
	if size >= 3 then
		-- one big pop: a gold heart in the cloud and a ring on the road
		Effects.poof(mid + V3(0, 1, 0), GOLD, math.min(1.5 + size * 0.3, 4), math.min(4 + size, 12))
		Effects.pulse(ground, color, math.min(5 + size, 13), 0.4)
		Effects.sparks(mid, math.min(2 + size, 8), 5)
		ctx.sound("bigpop", mid, 130)
	else
		ctx.sound("pop", mid, 100)
	end
	if size >= 6 then
		Cameras.shake(0.35, mid)
	end
	if g.coins > 0 then
		Effects.bank(ground + V3(0, 2, 0), math.min(1 + size, 10), 2.5)
		Effects.number(ground + V3(0, 4, 0), "+" .. g.coins, GOLD, size >= 3)
		ctx.sound("coin", mid, 120)
	end
	for _, ent in g.list do
		release(ent)
	end
end

local function stepPops()
	for i = #pops, 1, -1 do
		if ctx.t >= pops[i].at then
			burst(table.remove(pops, i))
		end
	end
end

-- the big moment: slow motion, the boss swells up, then one huge poof and the sun rises
local function killBoss(ent: any)
	if bossDying then
		return
	end
	dead[ent.id] = true
	bossDying = { ent = ent, t0 = ctx.t }
	ctx.slow(if ctx.reduced then 0.7 else 0.3, 1)
	Cameras.shake(0.8)
	Sounds.play("bossdie")
	for id, other in ents do
		if other ~= ent then
			Effects.after(0.9 + math.random() * 0.5, function()
				if ents[id] == other then
					kill(other, 0)
				end
			end)
		end
	end
	Effects.after(1.1, function()
		local mid = Enemies.aim(ent)
		for i = 0, 2 do
			Effects.after(i * 0.12 + 0.01, function()
				Effects.pulse(ent.pos, if i == 1 then GOLD else WHITE, 14 + i * 9, 0.7)
				Effects.poof(mid + V3((i - 1) * 4, i * 2, 0), COLORS.Boss, 8, 14)
			end)
		end
		Effects.coins(ent.pos + V3(0, 6, 0), 16, 16)
		Effects.toPlayers(ent.pos + V3(0, 8, 0), 5)
		Effects.sparks(mid, 14, 14)
		Cameras.shake(1.5)
		ctx.dawn()
		release(ent)
		bossDying = nil
	end)
end

function Enemies.die(id: number, coins: number)
	local ent = ents[id]
	if not ent then
		dead[id] = true
		return
	end
	if ent.dying then
		return
	end
	ent.dying = true
	local wait = (ent.impactAt or 0) - ctx.t
	local function go()
		if ent.kind == "Boss" then
			killBoss(ent)
		else
			kill(ent, coins)
		end
	end
	if wait > 0 then
		Effects.after(math.min(wait, 0.6), go)
	else
		go()
	end
end

function Enemies.leak(id: number, n: number)
	local ent = ents[id]
	dead[id] = true
	local pos = Config.pointAt(LENGTH)
	Effects.poof(pos + V3(0, 3, 0), RED, 4, 8)
	Effects.pulse(pos, RED, 9, 0.45)
	Effects.number(pos + V3(-2, 7, 0), "-" .. n, RED, true)
	Cameras.shake(0.7, pos)
	Sounds.play("leak")
	if ent and not ent.dying then
		release(ent)
	end
end

------------------------------------------------------------------ hide and seek
-- a trip is a jump or run between the road and a hiding place: { inward, from, spot, t0, len, boo }
local function spotOf(ent: any): Vector3?
	if ent.boss then
		return Config.Trees[ctx.State:GetAttribute("HintTree") or 0]
	end
	local n = bushOf[ent.id]
	for slot = 1, 2 do
		if not n and ctx.State:GetAttribute("SneakId" .. slot) == ent.id then
			n = ctx.State:GetAttribute("Sneak" .. slot)
		end
	end
	return n and Config.Bushes[n]
end

local function goIn(ent: any, spot: Vector3)
	ent.spot, ent.hop = spot, nil
	dropStars(ent)
	if ent.fresh then
		ent.inside, ent.pos = true, spot -- joined late: already in there
		return
	end
	local far = (spot - ent.pos).Magnitude
	ent.trip = { inward = true, from = ent.pos, spot = spot, t0 = ctx.t, len = math.clamp(far / 45, 0.4, 0.9), far = far }
	if ent.boss then
		Sounds.play("hide")
	end
end

local function goOut(ent: any, boo: boolean)
	local spot = ent.spot or ent.pos
	ent.inside = nil
	ent.trip = { inward = false, from = spot, spot = spot, t0 = ctx.t, len = if boo then 1.05 elseif ent.boss then 0.75 else 0.7, boo = boo, far = 20 }
	if ent.boss then
		Effects.poof(spot + V3(0, 6, 0), LEAF, 6, 14)
		Effects.leaves(spot + V3(0, 9, 0), LEAF, 14, 10, LEAF2)
	elseif not boo then
		Effects.leaves(spot + V3(0, 3, 0), LEAF, 6, 4, LEAF2)
	end
end

-- Fx "sneak": monster id runs into bush n
function Enemies.sneak(id: number, n: number)
	bushOf[id], booAt[id] = n, nil
end

-- Fx "boo": it pops up at once, even when the snapshots still say it hides
function Enemies.boo(id: number)
	booAt[id] = ctx.t
	local ent = ents[id]
	if ent and not ent.dying and (ent.inside or ent.trip) then
		ent.spot = ent.spot or Config.Bushes[bushOf[id] or 0]
		ent.early = true
		goOut(ent, true)
	end
end

-- Fx "tree": somebody found the boss
function Enemies.found()
	foundAt = ctx.t
end

local function landed(ent: any)
	local trip = ent.trip
	ent.trip = nil
	if trip.inward then
		ent.inside, ent.pos = true, trip.spot
		local high = if ent.boss then 8 else 2.5
		Effects.leaves(trip.spot + V3(0, high, 0), LEAF, if ent.boss then 16 else 9, if ent.boss then 10 else 5, LEAF2)
		if ent.boss then
			Effects.poof(trip.spot + V3(0, 5, 0), LEAF, 7, 14)
			Cameras.shake(0.8, trip.spot)
		else
			ctx.sound("sneak", trip.spot, 70)
		end
	elseif ent.boss then
		Sounds.play("stomp")
		Cameras.shake(1.2, ent.pos)
		Effects.pulse(ent.pos, WHITE, 13, 0.45)
		Effects.poof(ent.pos + V3(0, 1, 0), DUST, 4, 8)
		if ent.kind == "Boss" and ctx.t - foundAt > 2 then
			ent.laugh = ctx.t + 1.5
			Effects.number(ent.pos + V3(0, 25, 0), "HA HA!", MINT, true, 1.4)
			Sounds.play("call")
		end
	elseif trip.boo then
		Effects.pulse(ent.pos, GOLD, 4, 0.3)
		Effects.poof(ent.pos + V3(0, 0.6, 0), DUST, 1.6, 5)
	end
end

local function hideAndSeek(ent: any, hiding: boolean)
	local flag
	if ent.boss then
		flag = hiding
	else
		flag = bit32.band(ent.flags, Snapshot.HIDDEN) ~= 0
		if ent.early then -- found: the snapshots are a moment late
			if flag then
				flag = false
			else
				ent.early = nil
			end
		end
	end
	local inward = ent.trip and ent.trip.inward
	if flag and not ent.inside and not inward then
		local spot = spotOf(ent)
		if spot then
			goIn(ent, spot)
		end
	elseif not flag and (ent.inside or inward) then
		goOut(ent, not ent.boss and booAt[ent.id] ~= nil)
		if not ent.boss then
			bushOf[ent.id] = nil
		end
	end
	if ent.trip and ctx.t - ent.trip.t0 >= ent.trip.len then
		landed(ent)
	end
	ent.hidden = ent.inside == true or (ent.trip ~= nil and ent.trip.inward)
end

------------------------------------------------------------------ drawing one monster
local groups: { [string]: CFrame } = {}
local pivot = Models.pivot
local FLAT = V3(1, 0, 1)

-- the nearest player he passes: turn and tilt of his head
local function look(ent: any, dt: number): (number, number)
	local yaw, pitch, best = 0, 0, 48
	for _, who in ctx.people do
		local to = who.root.Position - ent.pos
		local far = (to * FLAT).Magnitude
		if far < best then
			local f = ent.face
			local ahead, side = to.X * f.X + to.Z * f.Z, to.X * f.Z - to.Z * f.X
			local a = math.atan2(side, ahead)
			if abs(a) < 2.1 then
				best, yaw, pitch = far, math.clamp(a, -1.15, 1.15), -math.clamp(math.atan2(13, far), 0, 0.6)
			end
		end
	end
	local k = math.min(1, dt * 5)
	ent.yaw = (ent.yaw or 0) + (yaw - (ent.yaw or 0)) * k
	ent.nod = (ent.nod or 0) + (pitch - (ent.nod or 0)) * k
	return ent.yaw, ent.nod
end

local function draw(ent: any, dt: number, near: number)
	local rig, t = ent.rig, ctx.t
	local flags, kind, trip = ent.flags, ent.kind, ent.trip
	local dist = ent.dist
	if ent.enter then
		-- the Sim walked on while he was out of sight: catch up in a few quick steps
		local k = (t - ent.enter) / 0.9
		if k >= 1 then
			ent.enter = nil
		else
			dist *= k * k * (3 - 2 * k)
		end
	end
	local base, dir = onRoad(dist, ent.side)
	local stunned = bit32.band(flags, Snapshot.STUNNED) ~= 0 and not trip
	local away = bit32.band(flags, Snapshot.AWAY) ~= 0
	if away then
		dir = -dir
	end
	local joints = rig.joints
	local y, tilt, sq = 0, CFrame.identity, Vector3.one
	local scale, walk = 1, dist
	table.clear(groups)

	-- where: on the road, or on the way between the road and a hiding place
	local pos = base
	local roll = 0
	if trip then
		local k = math.clamp((t - trip.t0) / trip.len, 0, 1)
		if trip.inward then
			pos = trip.from:Lerp(trip.spot, k)
			walk = k * trip.far
			dir = trip.spot - trip.from
			if ent.boss then
				-- three giant steps and a belly flop into the tree
				local j = math.max(0, (k - 0.45) / 0.55)
				y = 9 * 4 * j * (1 - j)
				roll = -1.1 * j
			else
				roll = -0.35 -- head first
				scale = 1 - 0.55 * math.max(0, (k - 0.55) / 0.45) -- squeezes in, even a Chonk
				if t > (ent.dustAt or 0) then
					ent.dustAt = t + 0.12
					Effects.poof(pos + V3(0, 0.4, 0), DUST, 0.9, 3)
				end
			end
		elseif trip.boo then
			-- straight up out of the leaves, a surprised hang in the air, then a somersault back to the road
			local up = math.min(1, k / 0.42)
			local j = math.max(0, (k - 0.42) / 0.58)
			pos = trip.from:Lerp(base, j)
			y = 8 * (1 - (1 - up) ^ 3) * (1 - j * j) + 5 * 4 * j * (1 - j)
			roll = if ctx.reduced then 0 else j * math.pi * 2
			dir = ctx.focus - trip.from
			scale = 1 + 0.45 * sin(math.min(1, k * 3) * math.pi)
		else
			pos = trip.from:Lerp(base, k)
			y = (if ent.boss then 13 else 4) * 4 * k * (1 - k)
			dir = base - trip.from
		end
		dir *= FLAT
		dir = if dir.Magnitude > 0.1 then dir.Unit else ent.face
	end
	ent.pos = pos
	local found = ent.boss and t - foundAt < 2
	if found then -- caught: he stares at the player
		local to = (ctx.focus - pos) * FLAT
		dir = if to.Magnitude > 0.5 then to.Unit else dir
	end

	-- turn towards the way, and lean into the bend
	local face = ent.face
	local bend = face.X * dir.Z - face.Z * dir.X
	local turn = face:Lerp(dir, math.min(1, dt * 9))
	face = if turn.Magnitude > 0.05 then turn.Unit else V3(dir.Z, 0, -dir.X) -- a full turn goes over the side
	ent.face = face
	local lean = math.clamp(bend, -1, 1) * -0.45

	ent.punch = math.max(0, ent.punch - dt * 7)
	local punch = ent.punch
	local id = ent.id
	if ent.boss then
		local ph = walk / BOSS_STRIDE * math.pi
		local s = sin(ph)
		local head, armL, armR = joints.head, joints.armL, joints.armR
		if ent.dying then
			-- arms up, spinning and swelling
			local k = if bossDying then math.clamp((t - bossDying.t0) / 1.1, 0, 1) else 0
			local arm = rad(150) * math.min(1, k * 3)
			tilt = ANG(0, k * k * 9, sin(k * 40) * 0.12)
			scale = 1 + k * 0.28
			y = k * 3
			groups.head = pivot(head, ANG(rad(25), 0, 0))
			groups.armL, groups.armR = pivot(armL, ANG(arm, 0, 0)), pivot(armR, ANG(arm, 0, 0))
		elseif stunned then
			tilt = ANG(0, 0, sin(t * 3.2) * 0.13)
			groups.head = pivot(head, ANG(rad(14), 0, cos(t * 3.2) * 0.3))
			groups.armL, groups.armR = pivot(armL, ANG(sin(t * 5) * 0.2, 0, -0.2)), pivot(armR, ANG(cos(t * 5) * 0.2, 0, 0.2))
		else
			local laugh = ent.laugh and t < ent.laugh
			local yaw, nod = look(ent, dt)
			y += abs(cos(ph)) * 0.7
			-- he ducks under the sign at the gate
			local duck = math.clamp(1 - dist / 16, 0, 1) * (if trip then 0 else 0.3)
			tilt = ANG(roll - duck, s * 0.12, s * 0.09)
			groups.legL, groups.legR = pivot(joints.legL, ANG(s * 0.55, 0, 0)), pivot(joints.legR, ANG(-s * 0.55, 0, 0))
			if laugh then
				local h = sin(t * 22)
				groups.head = pivot(head, ANG(0.3 + h * 0.07, yaw, 0))
				groups.armL, groups.armR = pivot(armL, ANG(1.1 + h * 0.1, 0, 0.5)), pivot(armR, ANG(1.1 + h * 0.1, 0, -0.5))
				sq = V3(1 - h * 0.02, 1 + h * 0.03, 1 - h * 0.02)
			else
				local reach = if trip then 2.4 else 0
				groups.armL, groups.armR = pivot(armL, ANG(-s * 0.6 + reach, 0, -0.1)), pivot(armR, ANG(s * 0.6 + reach, 0, 0.1))
				groups.head = pivot(head, ANG(FACE_UP + nod + sin(t * 2) * 0.05, yaw - s * 0.1, 0))
			end
			local stomp = math.floor(ph / math.pi + 0.5)
			if ent.stomp and stomp ~= ent.stomp and not away and (not trip or trip.inward) then
				local foot = pos + V3(-face.Z, 0, face.X) * (if stomp % 2 == 0 then 3 else -3) + face * 2 + V3(0, 0.5, 0)
				ctx.sound("stomp", pos, 130)
				Cameras.shake(0.55, pos)
				Effects.poof(foot, DUST, 1.8, 5)
			end
			ent.stomp = stomp
			sq *= V3(1 + punch * 0.03, 1 - punch * 0.03, 1 + punch * 0.03)
		end
	else
		if stunned then
			-- dizzy: stands and wobbles
			tilt = ANG(sin(t * 4 + id) * 0.12, sin(t * 2.4) * 0.4, cos(t * 4 + id) * 0.16)
			groups.t1, groups.t2 = CFrame.new(sin(t * 6) * 0.4, 0, 0), CFrame.new(sin(t * 6 - 1) * 0.8, 0, 0)
		elseif kind == "Gloop" then
			local h = abs(sin(walk / 3.6 * math.pi + id))
			local flat = (1 - h) ^ 3 * 0.24 + punch * 0.15
			y += h * 1.5
			tilt = ANG(FACE_UP + roll, 0, lean + sin(walk / 3.6 * math.pi + id) * 0.07)
			sq = V3(1 + flat, 1 + h * 0.14 - flat * 1.3, 1 + flat)
			groups.tip = pivot(joints.tip, ANG(sin(t * 9 + id) * 0.3 - 0.25, 0, cos(t * 7 + id) * 0.25))
		elseif kind == "Zip" then
			local a = t * 13 + id
			y += abs(sin(a * 0.8)) * 0.4
			groups.t1 = CFrame.new(sin(a) * 0.35, cos(a) * 0.18, 0)
			groups.t2 = CFrame.new(sin(a - 1) * 0.75, cos(a - 1) * 0.35, 0)
			tilt = ANG(roll - 0.12, 0, lean * 1.5 + sin(a * 0.5) * 0.12)
			sq = V3(1 + punch * 0.12, 1 - punch * 0.12, 1)
		else
			local s = sin(walk * 0.75 + id)
			y += abs(s) * 0.6
			tilt = ANG(FACE_UP * 0.7 + roll, s * 0.1, s * rad(9) + lean * 0.6)
			local flat = (1 - abs(s)) ^ 2 * 0.07 + punch * 0.06
			sq = V3(1 + flat, 1 - flat, 1 + flat)
			groups.horns = pivot(joints.horns, ANG(0, 0, -s * 0.08))
		end
		if trip and trip.boo then
			tilt = ANG(roll, 0, 0) -- the somersault turns around its own middle
		end
		if ent.hop then
			local k = (t - ent.hop) / 0.38
			if k >= 1 then
				ent.hop = nil
			else
				y += ent.hopH * 4 * k * (1 - k)
				tilt *= ANG(sin(k * math.pi) * 0.5, 0, sin(k * math.pi) * (if id % 2 == 0 then 0.5 else -0.5))
			end
		end
		if ent.popping then
			scale *= 1.2
		end
	end

	if t - ent.born < 0.3 then
		scale *= 0.25 + 0.75 * (t - ent.born) / 0.3
	end
	Models.setScale(rig, scale, if near < 75 then sq else nil)
	Models.setCore(rig, bit32.band(flags, Snapshot.EXPOSED) ~= 0)
	Models.tint(rig, if t < ent.hitUntil then "hit" elseif bit32.band(flags, Snapshot.SLOWED) ~= 0 then "slow" else "none")
	if kind ~= "Boss" and rig.hp ~= ent.hp then
		rig.hp = ent.hp
		rig.fill.Size = UDim2.fromScale(0.92 * math.max(ent.hp, 0.03), 0.64)
		rig.fill.BackgroundColor3 = if ent.hp > 0.5 then Color3.fromRGB(120, 235, 90) elseif ent.hp > 0.25 then GOLD else RED
	end
	-- right in front of the camera: see-through and without a bar, so it never hides the game
	fadeRig(rig, if near < 60 and not found and ctx.blocks(pos + V3(0, rig.height * 0.5, 0), if ent.boss then 8 else 4) then 0.75 else 0)
	local bar = kind ~= "Boss" and ent.hp < 0.995 and near > 14
	if rig.bar.Enabled ~= bar then
		rig.bar.Enabled = bar
	end
	if near < 45 or ent.boss then
		Models.idle(rig, t, groups, id)
	end
	local at = pos + V3(0, y, 0)
	local root = CFrame.lookAlong(at, face)
	if trip and trip.boo then
		local half = V3(0, rig.height * 0.45, 0)
		root = root * CFrame.new(half) * tilt * CFrame.new(-half)
	else
		root *= tilt
	end
	Models.pose(rig, root, groups, ctx.P, ctx.C)

	if (stunned or (trip and trip.boo)) and not ent.dying then
		if not ent.halo and #halos > 0 then
			ent.halo = table.remove(halos)
			for _, s in ent.halo do
				s.Size = Vector3.one * (if ent.boss then 1.4 else 0.6)
			end
		end
		local wide = if ent.boss then 5 else 1.9
		for i, s in ent.halo or {} do
			local a = t * 4 + i * math.pi * 2 / 3
			table.insert(ctx.P, s)
			table.insert(ctx.C, CFrame.new(at + V3(cos(a) * wide, rig.height + 0.6 + sin(t * 6 + i) * 0.3, sin(a) * wide)))
		end
	elseif ent.halo then
		dropStars(ent)
	end
end

-- a visit tells the end of his hide in his flags, so a lost packet cannot break it
local function visitMoments(ent: any)
	if ent.told or bit32.band(ent.flags, Snapshot.AWAY) == 0 then
		return
	end
	ent.told = true
	if bit32.band(ent.flags, Snapshot.FOUND) == 0 then
		ent.laugh = ctx.t + 2
		Effects.number(ent.pos + V3(0, 25, 0), "HA HA!", MINT, true, 1.4)
		Sounds.play("call")
		return
	end
	-- found: coins fly out of him to every player when he lands on the road
	Effects.after(0.5, function()
		if ents[ent.id] == ent then
			Effects.number(ent.pos + V3(0, 25, 0), "OW! +" .. Config.Enemies.Visit.Coins, GOLD, true, 1.4)
			local at = ent.pos + V3(0, 9, 0)
			Effects.after(1.1, function() -- not over his face while the camera shows it
				Effects.coins(at, 8, 12)
				Effects.toPlayers(at, 6)
			end)
			Sounds.play("coin")
			Sounds.play("wrong")
		end
	end)
end

function Enemies.step(dt: number, realDt: number)
	stepPops()
	local now = os.clock()
	local a, b, k = snap:view(now, realDt)
	local State = ctx.State
	local phase = State:GetAttribute("Phase")
	local fresh = b ~= nil and snap:idle(now) < 2
	local fighting = phase == "Wave" or phase == "Break" or phase == "Result"
	local seen = if b then b.map else {}
	if fighting and fresh then
		for id, e in seen do
			if dead[id] then
				continue
			end
			local kind = Config.KindOrder[e.kind]
			if not kind then
				continue
			end
			local ent = ents[id]
			if ent and ent.kind ~= kind then
				release(ent)
				ent = nil
			end
			local dist = Snapshot.blend(a.map[id], e, k)
			if not ent then
				local side = laneOf(kind, id)
				local base, dir = onRoad(dist, side)
				ent = {
					id = id, kind = kind, boss = kind == "Boss" or kind == "Visit", rig = take(kind), dist = dist, side = side, pos = base, face = dir,
					hp = 1, flags = 0, hitUntil = 0, punch = 0, born = ctx.t, missing = 0, due = 0, fresh = true,
				}
				ents[id] = ent
				if kind == "Visit" and dist < 12 then
					Sounds.play("roar")
					Cameras.shake(0.8, base)
					Effects.poof(base + V3(0, 4, 0), DUST, 6, 10)
				end
				-- without a wave event yet, his first snapshot starts the arrival; joining late shows him at once
				if kind == "Boss" and (bossAt or dist < 12) then
					ctx.arrive()
					ent.wait = true
				end
			end
			if not ent.dying then
				ent.dist, ent.hp, ent.flags = dist, e.hp, e.flags
			end
			if kind == "Visit" then
				visitMoments(ent)
			end
			ent.missing = 0
		end
	end

	local hiding = State:GetAttribute("Hiding") == true
	for _, ent in ents do
		if not fighting or not fresh or not seen[ent.id] then
			ent.missing += realDt
			if ent.missing > (if phase == "Result" then 2 elseif ent.kind == "Visit" then 0.1 else 0.5) and not ent.dying then
				Effects.poof(ent.pos + V3(0, 2, 0), COLORS[ent.kind], 2, 5)
				release(ent)
				continue
			end
		end
		if ent.wait then
			if ctx.t < (bossAt or 0) and not hiding and not ent.dying then
				ent.hidden = true
				Models.hide(ent.rig)
				continue
			end
			ent.wait, ent.hidden, ent.enter, ent.born = nil, false, ctx.t, ctx.t
			bossAt = nil
			Sounds.play("roar")
			local gate = Config.pointAt(0)
			Cameras.shake(1.2, gate)
			Effects.poof(gate + V3(0, 4, 0), DUST, 6, 10)
		end
		if not ent.dying then
			hideAndSeek(ent, hiding)
		end
		ent.fresh = nil
		if ent.inside and not ent.dying then
			Models.hide(ent.rig)
			continue
		end
		-- far away or out of the picture: not every frame
		local near = ctx.see(ent.pos, if ent.boss then 24 else 8)
		local every = if ent.boss or ent.trip or ent.popping then 1 elseif not near then 8 elseif near < 75 then 1 elseif near < 130 then 2 else 3
		ent.due += dt
		if every == 1 or (ctx.frame + ent.id) % every == 0 or ctx.t - ent.born < 0.05 then
			draw(ent, ent.due, near or 999)
			ent.due = 0
		end
	end
end

return Enemies
