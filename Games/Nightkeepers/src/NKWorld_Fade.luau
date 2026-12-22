-- NKWorld.Fade: scenery between the camera and the player, or around the camera, turns see-through.
-- Roblox's own Invisicam only sees parts that can be queried, and only right on the line; leaves, pines and props cannot be queried (cheaper physics).
-- A whole crown fades together: the parts of one Model are one group, any other part is its own group.
local Fade = {}

local EVERY = 4 -- frames between two looks
local CLEAR = 1 -- gone: anything less leaves a milky haze when many leaves overlap
local SPEED = 7 -- per second
local PAD = 4 -- studs added round a part, so it fades before the camera is inside
local NEAR = 15 -- studs round the camera: a crown this close covers half the screen
local STOP = 6 -- studs before the player where looking ends: what you stand next to stays solid
local BIG = 45 -- ground, road, hills and buildings never fade
local SMALL, LOW = 2.5, 2 -- smaller parts, and parts that end below this height, never hide the game

local ctx: any
local groups: { any } = {}
local busy: { [any]: boolean } = {} -- groups that are fading or faded

local function hides(p: BasePart, from: Vector3, to: Vector3): boolean
	local cf, half = p.CFrame, p.Size / 2 + Vector3.one * PAD
	local a, b = cf:PointToObjectSpace(from), cf:PointToObjectSpace(to)
	local d = b - a
	local low, high = 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local s, v, h = (a :: any)[axis], (d :: any)[axis], (half :: any)[axis]
		if math.abs(v) < 1e-4 then
			if math.abs(s) > h then
				return false
			end
		else
			local t1, t2 = (-h - s) / v, (h - s) / v
			low, high = math.max(low, math.min(t1, t2)), math.min(high, math.max(t1, t2))
			if low > high then
				return false
			end
		end
	end
	return true
end

local function crowds(p: BasePart, from: Vector3): boolean
	local at, half = p.CFrame:PointToObjectSpace(from), p.Size / 2
	local out = Vector3.new(math.max(math.abs(at.X) - half.X, 0), math.max(math.abs(at.Y) - half.Y, 0), math.max(math.abs(at.Z) - half.Z, 0))
	return out.Magnitude < NEAR
end

function Fade.start(c: any)
	ctx = c
	local map = workspace:WaitForChild("Map")
	local bounds = map:FindFirstChild("Bounds")
	local byModel = {}
	local function add(p: Instance)
		if not p:IsA("BasePart") or math.max(p.Size.X, p.Size.Y, p.Size.Z) > BIG or p.Transparency >= 1 or (bounds and p:IsDescendantOf(bounds)) then
			return
		end
		if math.max(p.Size.X, p.Size.Y, p.Size.Z) < SMALL or p.Position.Y + p.Size.Magnitude / 2 < LOW or p.Position.Y < 1 then
			return
		end
		local owner = p.Parent
		-- a hide tree goes as a whole: no bald trunk stays behind
		if owner and (p.Name == "Trunk" or p.Name == "Root" or p.Name == "Hollow" or p.Name == "HollowRim") then
			owner = owner:FindFirstChild("Leaves") or owner
		end
		local g = if owner and owner:IsA("Model") then byModel[owner] else nil
		if not g then
			g = { parts = {}, fade = 0, want = 0, mid = Vector3.zero, reach = 0 }
			table.insert(groups, g)
			if owner and owner:IsA("Model") then
				byModel[owner] = g
			end
		end
		table.insert(g.parts, p)
		-- one ball round the whole group, for a quick no
		local mid = Vector3.zero
		for _, x in g.parts do
			mid += x.Position / #g.parts
		end
		local reach = 0
		for _, x in g.parts do
			reach = math.max(reach, (x.Position - mid).Magnitude + x.Size.Magnitude / 2)
		end
		g.mid, g.reach = mid, reach + PAD + 2
	end
	for _, p in map:GetDescendants() do
		add(p)
	end
	map.DescendantAdded:Connect(add)
end

function Fade.step(dt: number)
	if ctx.frame % EVERY == 0 then
		local from, to = ctx.cam.Position, ctx.focus + Vector3.yAxis
		local line = to - from
		local long = math.max(line.Magnitude, 0.01)
		local dir = line / long
		long = math.max(long - STOP, 0)
		to = from + dir * long
		for _, g in groups do
			local rel = g.mid - from
			local along = math.clamp(rel:Dot(dir), 0, long)
			local want = 0
			if (rel - dir * along).Magnitude < g.reach + NEAR then
				for _, p in g.parts do
					if hides(p, from, to) or crowds(p, from) then
						want = CLEAR
						break
					end
				end
			end
			if want ~= g.want then
				g.want = want
				busy[g] = true
			end
		end
	end
	for g in busy do
		local step = SPEED * dt
		g.fade = if g.fade < g.want then math.min(g.want, g.fade + step) else math.max(g.want, g.fade - step)
		for _, p in g.parts do
			p.LocalTransparencyModifier = g.fade
		end
		if g.fade == g.want then
			busy[g] = nil
		end
	end
end

return Fade
