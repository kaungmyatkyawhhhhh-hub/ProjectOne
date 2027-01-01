--!strict
--[[ Pavements that carry a wheel (1 Jan 2027). Owner: "we need to fix how the wheels are in the ground".
The drawn pavement is a mesh nobody can stand on; the floor boxes under it lie up to 0.8 studs too low or are missing. All of them right would be
160,000 parts: too many for a phone. So they lie as text in the map (Roads.Walk, one tiny part per 512 studs, streams in with the map) and
this script lays only the ones round the player, out of a stock of parts that is used again and again. The car and the walker are moved by their own
player's device, so parts on this device are enough. Made by tools/road_surface/walk33.py, put in the map by tools/road_surface/WalkFloor33.luau.
Text of a tile = base64 of zstd of: count, lowest height, then 8 numbers a box, column by column (see `read`). ]]
local RunService = game:GetService("RunService")
local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")

local WalkFloor = {}
local TILE, GRID = 512, 16 -- (GRID: squares inside a tile a box is entered in)
local NEAR = 90 -- studs round the player that carry
local MOVE = 9 -- laid again after this many studs
local STOCK = 300 -- at most this many parts

type Tile = { n: number, cf: { CFrame }, size: { Vector3 }, sq: { [number]: { number } } }
local holders: { [string]: StringValue } = {}
local tiles: { [string]: Tile } = {}

function WalkFloor.read(text: string, tx: number, tz: number): Tile
	local b = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(text)), Enum.CompressionAlgorithm.Zstd)
	local n, y0 = buffer.readu16(b, 0), buffer.readf32(b, 2)
	local t: Tile = { n = n, cf = table.create(n), size = table.create(n), sq = {} }
	local at = 6
	local function col(i: number, c: number): number
		return buffer.readu16(b, at + (c * n + i) * 2)
	end
	for i = 0, n - 1 do
		local x, z = tx * TILE + col(i, 0) / 100, tz * TILE + col(i, 1) / 100
		local y = y0 + col(i, 2) / 100
		local w, l = col(i, 3) / 10, col(i, 4) / 10
		local sx, sz = (col(i, 5) - 32768) / 10000, (col(i, 6) - 32768) / 10000
		local yaw = col(i, 7) / 2000
		local s, c = math.sin(yaw), math.cos(yaw)
		local up = Vector3.new(-sx, 1, -sz).Unit
		local along = Vector3.new(s, sx * s + sz * c, c).Unit
		t.cf[i + 1] = CFrame.fromMatrix(Vector3.new(x, y - 0.02, z) - up * 0.5, up:Cross(along), up, along)
		t.size[i + 1] = Vector3.new(w, 1, l)
		local hx, hz = (math.abs(c) * w + math.abs(s) * l) / 2, (math.abs(s) * w + math.abs(c) * l) / 2
		for gx = (x - hx) // GRID, (x + hx) // GRID do
			for gz = (z - hz) // GRID, (z + hz) // GRID do
				local k = gx * 65536 + gz
				local q = t.sq[k]
				if not q then
					q = {}
					t.sq[k] = q
				end
				table.insert(q, i + 1)
			end
		end
	end
	return t
end

function WalkFloor.start(roads: Instance)
	local walk = roads:WaitForChild("Walk", 60)
	if not walk then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "WalkNear"
	folder.Parent = roads
	local function add(h: Instance)
		local v = h:FindFirstChildWhichIsA("StringValue") or h:WaitForChild("Boxes", 10)
		if v and h.Parent then
			holders[h.Name] = v :: StringValue
		end
	end
	walk.ChildAdded:Connect(add)
	walk.ChildRemoved:Connect(function(h)
		holders[h.Name] = nil
		tiles[h.Name] = nil
	end)
	for _, h in walk:GetChildren() do
		task.spawn(add, h)
	end

	local laid: { [string]: Part } = {} -- which box ("tile:number") has which part
	local free: { Part } = {}
	local made = 0
	local last = Vector3.new(1e9, 0, 0)
	local reads = 0 -- how many tiles this look has unpacked: one at a time
	local AWAY = CFrame.new(0, -400, 0)

	local function lay(p: Vector3)
		local want: { [string]: { any } } = {}
		reads = 0
		local whole = true
		for tx = (p.X - NEAR) // TILE - 1, (p.X + NEAR) // TILE + 1 do
			for tz = (p.Z - NEAR) // TILE - 1, (p.Z + NEAR) // TILE + 1 do
				local name = tx .. "_" .. tz
				local t = tiles[name]
				if not t and holders[name] then
					if reads == 0 then
						reads = 1
						t = WalkFloor.read(holders[name].Value, tx, tz)
						tiles[name] = t
					else
						whole = false
					end
				end
				if t then
					for gx = (p.X - NEAR) // GRID, (p.X + NEAR) // GRID do
						for gz = (p.Z - NEAR) // GRID, (p.Z + NEAR) // GRID do
							for _, i in t.sq[gx * 65536 + gz] or {} do
								want[name .. ":" .. i] = { t, i }
							end
						end
					end
				end
			end
		end
		local parts, cfs = {}, {}
		for k, part in laid do
			if not want[k] then
				laid[k] = nil
				table.insert(free, part)
			end
		end
		for k, w in want do
			if laid[k] then
				continue
			end
			local part = table.remove(free)
			if not part then
				if made >= STOCK then
					break
				end
				made += 1
				local new = Instance.new("Part")
				new.Name = "RCol"
				new.Anchored, new.Transparency = true, 1
				new.CastShadow, new.CanTouch = false, false
				new.Material = Enum.Material.Concrete
				new:SetAttribute("RoadBox", "P")
				new.Parent = folder
				part = new
			end
			local t: Tile = w[1]
			part.Size = t.size[w[2]]
			laid[k] = part :: Part
			table.insert(parts, part)
			table.insert(cfs, t.cf[w[2]])
		end
		for _, part in free do
			table.insert(parts, part)
			table.insert(cfs, AWAY)
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		return whole
	end

	local wait = 0
	RunService.Heartbeat:Connect(function(dt)
		wait -= dt
		local me = Players.LocalPlayer
		local cars, ch = workspace:FindFirstChild("PlayerCars"), me.Character
		local car = cars and cars:FindFirstChild(me.Name) :: Model?
		local root = (ch and ch:FindFirstChild("HumanoidRootPart") or car and car.PrimaryPart) :: BasePart? -- (no character while driving)
		if not root or wait > 0 then
			return
		end
		wait = 0.05
		local v = root.AssemblyLinearVelocity
		local p = root.Position + Vector3.new(v.X, 0, v.Z) * 0.2 -- (a fast car: where it is in a moment)
		if (Vector3.new(p.X, 0, p.Z) - last).Magnitude > MOVE then
			last = if lay(p) then Vector3.new(p.X, 0, p.Z) else Vector3.new(1e9, 0, 0)
		end
	end)
	-- a tile that streams in while the player stands still
	walk.ChildAdded:Connect(function()
		task.wait(0.5)
		last = Vector3.new(1e9, 0, 0)
	end)
end

return WalkFloor
