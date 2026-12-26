--[[
	LivingLeaves (26 Dec 2026), item "leaves" of LivingMap: a few dry leaves lie at the kerb under the street trees. A fast
	car pulls them along, they hop after it, turn and lie down again. Running feet and a gust move two or three.
	Rockstar's old way (GTA 3), own art: only the strip just behind a car is looked at, five times a second, and only leaves
	that lie still. A leaf stays in its own strip along the kerb, never over a lane. Wet leaves stay down.
	Off until LivingMap's MESH.leaf has an id.
]]

local Leaves = { id = "leaves", ready = false }

local COUNT, COUNT_LOW = 24, 10
local FLYING, FLYING_LOW = 12, 5
local PER_TREE = 4
local RANGE, GONE = 90, 115 -- studs: laid down this near, taken away past this
local SPEED, FULL = 40, 95 -- studs/s: 45 lifts one or two (35 mph), 95 all of them
local BEHIND = 7 -- studs beside a car that it still pulls
local ROAD_SIDE, PAVE_SIDE = -1.3, 2.6 -- the strip: studs from the kerb, over the road and over the pavement
local REACH = 16 -- studs along the kerb from its tree
local LIFT, LIFT_ROAD = 0.0435, 0.125 -- the leaf's middle over the pavement, and over the road (its paint is at 0.08)
local BROWN = { Color3.new(1, 1, 1), Color3.fromRGB(205, 175, 150) } -- (over the brown that is baked in)

type Leaf = { p: any, tree: any, kerb: any, pos: Vector3, yaw: number, fly: any?, asked: number }
local leaves: { Leaf } = {}
local spare: { Leaf } = {}
local flying = 0
local listT, carT, feetT, gustNo, hops = 0, 0, 0, 0, 0
local rng = Random.new()

function Leaves.start(L: any): boolean
	local proto = L.mesh("leaf")
	if not proto then
		return false
	end
	for i = 1, COUNT do
		local p = L.part(if i == 1 then proto else proto:Clone(), "Leaf")
		p.Color = BROWN[i % 2 + 1]
		table.insert(spare, { p = p, tree = nil, kerb = nil, pos = Vector3.zero, yaw = 0, fly = nil, asked = 0 })
	end
	return true
end

-- a place in the strip along the kerb: `along` studs from its middle, `out` studs from the road
local function spot(kerb: any, along: number, out: number): Vector3
	local p = kerb.edge + kerb.along * along + kerb.out * out
	return Vector3.new(p.X, if out > 0 then kerb.paveY else kerb.roadY, p.Z)
end
local function strip(): number
	-- (not on the kerb's own edge)
	return if rng:NextNumber() < 0.4 then rng:NextNumber(ROAD_SIDE, -0.35) else rng:NextNumber(0.45, PAVE_SIDE)
end
local function lift(leaf: Leaf): number
	return if (leaf.pos - leaf.kerb.edge):Dot(leaf.kerb.out) > 0 then LIFT else LIFT_ROAD
end
local function lying(leaf: Leaf): CFrame
	return CFrame.new(leaf.pos + Vector3.new(0, lift(leaf), 0)) * CFrame.Angles(0, leaf.yaw, 0)
end
local function away(L: any, i: number)
	local leaf = table.remove(leaves, i) :: Leaf
	if leaf.fly then
		flying -= 1
	end
	leaf.tree, leaf.fly = nil, nil
	L.put(leaf.p, L.PARK)
	table.insert(spare, leaf)
end

-- the kerb nearest to a tree: from its foot towards the street lamp's head, which hangs over the road
local function treeKerb(L: any, tree: any): any
	if not tree.way and L.now > (tree.again or 0) then
		tree.again = L.now + 4 -- (its lamp may not stand yet)
		local best = 110
		for _, lamp in L.lamps(tree.foot, 110) do
			local d = L.flat(lamp.at - tree.foot)
			if d.Magnitude < best then
				local across = d - lamp.u * d:Dot(lamp.u)
				if across.Magnitude > 1.5 then
					best = d.Magnitude
					tree.way = across.Unit
				end
			end
		end
	end
	return if not tree.way then false else L.kerb(tree, tree.foot + Vector3.new(0, 3, 0), { tree.way })
end

local function lay(L: any)
	for i = #leaves, 1, -1 do
		local leaf = leaves[i]
		if (leaf.pos - L.eye).Magnitude > GONE or (L.low and i > COUNT_LOW) then
			away(L, i)
		end
	end
	local most = if L.low then COUNT_LOW else COUNT
	for _, tree in L.trees do
		if #leaves >= most or tree.d > RANGE then
			return
		end
		if tree.foot.Y > L.pos.Y + 12 or tree.foot.Y < L.pos.Y - 12 or L.holyAt(tree.foot) or (L.speed > 40 and L.flat(tree.foot - L.pos):Dot(L.dir) < 0) then
			continue
		end
		local has = 0
		for _, leaf in leaves do
			has += if leaf.tree == tree then 1 else 0
		end
		if has == 0 then
			local kerb = treeKerb(L, tree)
			if kerb == nil then
				listT = 0 -- (its kerb is being looked for: on with it in the next frame)
				return
			elseif kerb then
				for _ = 1, math.min(PER_TREE, most - #leaves) do
					local leaf = table.remove(spare) :: Leaf
					leaf.tree, leaf.kerb, leaf.fly = tree, kerb, nil
					leaf.pos, leaf.yaw = spot(kerb, rng:NextNumber(-7, 7), strip()), rng:NextNumber(0, 6.28)
					table.insert(leaves, leaf)
					L.put(leaf.p, lying(leaf))
				end
			end
		end
	end
end

-- one hop: `pull` studs along the kerb (minus = the other way), then maybe more
local function hop(L: any, leaf: Leaf, pull: number, high: number, more: number)
	if leaf.fly or flying >= (if L.low then FLYING_LOW else FLYING) then
		return
	end
	local kerb = leaf.kerb
	-- (the kerb is taken as straight only this far)
	local to = spot(kerb, math.clamp((leaf.pos - kerb.edge):Dot(kerb.along) + pull, -REACH, REACH), strip())
	-- the ground where it lands, looked up once; no ray left = it comes down where it was
	local asked, y, kind = L.ground(to, 3, 6)
	if not asked or not y or (kind ~= "R" and kind ~= "P" and kind ~= "M" and kind ~= "T") or math.abs(y - leaf.pos.Y) > 1.5 then
		to = leaf.pos
	else
		to = Vector3.new(to.X, y, to.Z)
	end
	flying += 1
	hops += 1
	leaf.fly = {
		from = leaf.pos, to = to, t = 0, long = rng:NextNumber(0.7, 1.15), high = high * rng:NextNumber(0.7, 1.2),
		yaw = rng:NextNumber(-4, 4), roll = rng:NextInteger(1, 2) * 2 * math.pi * (if pull < 0 then -1 else 1), more = more, pull = pull,
	}
end

function Leaves.step(L: any, dt: number)
	local now = L.now
	if now >= listT then
		listT = now + 0.4
		lay(L)
	end
	-- those in the air
	for _, leaf in leaves do
		local f = leaf.fly
		if f then
			f.t += dt / f.long
			if f.t < 1 then
				local e = f.t * (2 - f.t)
				local p = f.from:Lerp(f.to, e) + Vector3.new(0, lift(leaf) + f.high * math.sin(math.pi * f.t), 0)
				L.move(leaf.p, CFrame.new(p) * CFrame.Angles(0, leaf.yaw + f.yaw * f.t, 0) * CFrame.Angles(f.roll * e, 0, 0))
			else
				leaf.pos, leaf.yaw, leaf.fly = f.to, leaf.yaw + f.yaw, nil
				flying -= 1
				if f.more > 0 then
					hop(L, leaf, f.pull * 0.6, f.high * 0.6, f.more - 1)
				end
				L.put(leaf.p, lying(leaf))
			end
		end
	end
	if #leaves == 0 or L.wet > 0.15 or L.rain > 0.15 then
		return
	end
	if now >= carT then
		local gap = 0.2
		carT = now + gap
		L.cars(L.pos, GONE, function(pos: Vector3, fwd: Vector3, speed: number, half: number, width: number)
			if speed <= SPEED then
				return
			end
			local k = math.clamp((speed - SPEED) / (FULL - SPEED), 0, 1)
			local side = fwd:Cross(Vector3.yAxis)
			for _, leaf in leaves do
				if not leaf.fly then
					local d = leaf.pos - pos
					local back = -d:Dot(fwd) - half
					if back > -2 and back < speed * gap + 6 and math.abs(d:Dot(side)) < width / 2 + BEHIND and math.abs(d.Y) < 6 and rng:NextNumber() < k then
						local way = if fwd:Dot(leaf.kerb.along) > 0 then 1 else -1
						hop(L, leaf, way * (2.5 + 5 * k) * rng:NextNumber(0.6, 1.2), 0.9 + 1.5 * k, if k > 0.6 then 2 else 1)
					end
				end
			end
		end)
	end
	if L.running and now >= feetT then
		feetT = now + 0.25
		for _, leaf in leaves do
			if not leaf.fly and (leaf.pos - L.pos).Magnitude < 6 and rng:NextNumber() < 0.6 then
				hop(L, leaf, (if L.dir:Dot(leaf.kerb.along) > 0 then 1 else -1) * rng:NextNumber(0.8, 2), 0.7, 0)
				L.shot("Leaves", leaf.pos, 0.8)
			end
		end
	end
	if L.gust > 0.5 and gustNo ~= L.gustNo then
		gustNo = L.gustNo
		for _ = 1, 3 do
			local leaf = leaves[rng:NextInteger(1, #leaves)]
			hop(L, leaf, (if L.wind:Dot(leaf.kerb.along) > 0 then 1 else -1) * rng:NextNumber(1, 3), 0.8, 0)
			if not L.driving and leaf.fly and (leaf.pos - L.pos).Magnitude < 35 then
				L.shot("Leaves", leaf.pos, 0.5)
			end
		end
	end
end

function Leaves.reset(L: any)
	for i = #leaves, 1, -1 do
		away(L, i)
	end
	listT = 0
end

function Leaves.stats(): any
	return { lying = #leaves - flying, flying = flying, hops = hops }
end

return Leaves
