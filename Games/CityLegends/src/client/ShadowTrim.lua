--!strict
--[[ ShadowTrim (28 Nov, lag cuts round 2; vault `City Legends/2026-11-27 Terrain low-detail when lagging.md`)
The shadow pass redraws every caster. On the Yangon map 19,884 streamed parts cast shadows, most of them small
props and trim whose shadow nobody sees. On this screen only, a part stops casting when:
  * its biggest size is under 3 studs (trim, frames, sign plates, cable pieces, small props), or
  * it stands under 6 studs tall in the world (flat roads / slabs / markings, bins, carts, stalls, fences, kerbs),
unless it is (in) a tree, palm or lamp. Buildings, walls and poles are taller; people (YangonStreetLife), traffic
and player cars live in other folders and are never touched. Watches the map folders so streamed / client-built
parts obey it too.
(24 Dec) Roofs, ceilings and flyover decks are flat too, and without their shadow the noon sun shone through every
roof (white floors in the bank and the gem hall): a flat part at least 12 studs both ways with 5 studs of open space
under it keeps casting. Asked a few seconds after it streams in, when the floor under it is there.
(26 Dec) In low-end mode there are no shadows at all, so nothing is asked there: it cost up to 90 rays and ~950 calls in
one frame while driving. In normal mode 8 parts a frame are asked, not 30. ]]
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local ShadowTrim = {}

local FOLDERS = { "Yangon1to1", "YgnKitNear", "YangonRoadside", "YangonMedians", "City" }
local KEEP = { "tree", "palm", "lamp", "leaf", "trunk" }

-- (owner, 27 Nov: "dont do anything to car") any part inside a car model (showroom, parked, venue display) is left as is
local function isCar(m: Instance): boolean
	return m:IsA("Model") and (m:FindFirstChild("Chassis") ~= nil or m:FindFirstChild("Wheels") ~= nil
		or m:FindFirstChild("DriveSeat") ~= nil or m:FindFirstChildWhichIsA("VehicleSeat") ~= nil or m:GetAttribute("CarId") ~= nil)
end

local function kept(p: Instance): boolean
	local x: Instance? = p
	local depth = 0
	while x and x ~= workspace do
		if depth < 4 then
			local n = string.lower(x.Name)
			for _, k in KEEP do
				if string.find(n, k, 1, true) then
					return true
				end
			end
		end
		if isCar(x) then
			return true
		end
		x = x.Parent
		depth += 1
	end
	return false
end

-- true when this part's shadow is not worth drawing
function ShadowTrim.trims(p: BasePart): boolean
	local cf, h = p.CFrame, p.Size / 2
	local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
	local big = math.max(p.Size.X, p.Size.Y, p.Size.Z)
	-- (ey is half the world height: under 3 = under 6 studs tall, flat pieces included)
	return (big < 3 or ey < 3) and not kept(p)
end

local down = RaycastParams.new()
down.IgnoreWater = true

-- a roof, a ceiling or a deck: open space under it at its middle or half way to a corner
function ShadowTrim.covers(p: BasePart): boolean
	local cf, h = p.CFrame, p.Size / 2
	local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
	for _, k in { 0, 0.5, -0.5 } do
		local at = cf * Vector3.new(h.X * k, h.Y * k, h.Z * k)
		local hit = workspace:Raycast(Vector3.new(at.X, p.Position.Y - ey - 0.3, at.Z), Vector3.new(0, -80, 0), down)
		if hit and hit.Distance >= 5 then
			return true
		end
	end
	return false
end

local ASK_AFTER = 4 -- s
local asked: { { part: BasePart, at: number } } = {}
local first = 1
local function flat(p: BasePart): boolean
	local s = p.Size
	return s.X + s.Y + s.Z - math.max(s.X, s.Y, s.Z) - math.min(s.X, s.Y, s.Z) >= 12
end

local function one(d: Instance)
	if LowEnd.on then
		return
	end
	if d:IsA("BasePart") and d.CastShadow and ShadowTrim.trims(d) then
		if d.Transparency < 0.5 and flat(d) then
			table.insert(asked, { part = d, at = os.clock() + ASK_AFTER })
		else
			d.CastShadow = false
		end
	end
end

-- the flat ones, 8 a frame
local function answer()
	if LowEnd.on or not asked[first] then
		return
	end
	for _ = 1, 8 do
		local q = asked[first]
		if not q or os.clock() < q.at then
			break
		end
		first += 1
		if q.part.Parent and not ShadowTrim.covers(q.part) then
			q.part.CastShadow = false
		end
	end
	if first > 2000 then
		asked = table.move(asked, first, #asked, 1, {})
		first = 1
	end
end

local watched: { [Instance]: boolean } = {}
local function all(f: Instance)
	task.spawn(function()
		for i, d in f:GetDescendants() do
			one(d)
			if i % 4000 == 0 then
				task.wait()
			end
		end
	end)
end
local function watch(f: Instance)
	if watched[f] then
		return
	end
	watched[f] = true
	f.DescendantAdded:Connect(one)
	if not LowEnd.on then
		all(f)
	end
end

function ShadowTrim.start()
	game:GetService("RunService").Heartbeat:Connect(answer)
	LowEnd.changed(function(on)
		if on then
			table.clear(asked)
			first = 1
		else
			for f in watched do
				all(f)
			end
		end
	end)
	for _, name in FOLDERS do
		local f = workspace:FindFirstChild(name)
		if f then
			watch(f)
		end
	end
	workspace.ChildAdded:Connect(function(c)
		if table.find(FOLDERS, c.Name) then
			watch(c)
		end
	end)
end

return ShadowTrim
