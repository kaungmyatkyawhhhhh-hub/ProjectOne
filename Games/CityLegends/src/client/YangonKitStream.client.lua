--[[
	YangonKitStream (2026-11-16, light pass of the 1:1 Yangon buildings): builds the kit detail of the 256-stud tiles near
	the camera on this client, and hides those tiles' shells.

	The place keeps only each building's shell (Workspace.Yangon1to1.Buildings.Shell: boxes in the wall colour that are
	also its collision, plus the pitched roofs). The detail is data (ReplicatedStorage.YgnKit.Data_<district>, decoded
	by Shared.YangonKitData) made from the shared kit templates (ReplicatedStorage.YgnKit.Templates). A tile is built
	when its middle comes within LOAD studs of the camera and taken down past UNLOAD; building runs a few ms a frame,
	nearest tiles first. While a tile is built its shells are hidden on this client only (LocalTransparencyModifier;
	collision and camera rays still use them). Visual parts only: no collision, no rays, no touches.
	Studio test hook: player attribute KitStreamOff = true takes everything down and stops.
	(2026-11-18, Settings > Render distance) player attribute RenderDist (MainMenu: 0.5 / 0.75 / 1 / 1.5; until the
	save is in: 0.5 in low-end mode, else 1)
	multiplies every folder's LOAD; a change re-checks the tiles at once (loads or takes down).
	(2026-11-16, the street detail layer) a data folder whose Meta has LOAD=<studs> (Data_<district>S: poles, cables,
	lamps, signals, stops, stalls ...) is built within its own radius; its tiles are keyed "S<i>_<j>" and hide no shells.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LOAD = 1000
local UNLOAD = 1150
local FINE = 450 -- (26 Dec 2026, FPS) window frames and bars only on tiles this near (keys "F<i>_<j>", see KD.job's `half`)
local FRAME_MS = 3.0 -- building time a frame
local LOW_MS = 1.8 -- ...while driving in low-end mode (28 Dec): it is clock time, so 6 ms at speed was a third of a phone's frame
local STEP_PARTS = 60

local root = ReplicatedStorage:WaitForChild("YgnKit", 60)
if not root then
	return
end
local shared = ReplicatedStorage:WaitForChild("Shared", 60)
local kdModule = shared and shared:WaitForChild("YangonKitData", 60)
if not kdModule then
	warn("YangonKitStream: Shared.YangonKitData missing")
	return
end
local KD = require(kdModule)
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local templates = root:WaitForChild("Templates", 60)
if not templates then
	return
end
local T = KD.index(templates)

-- tiles: key "i_j" -> { { v, meta }, ... } (two districts may share a tile on their border). v = the tile's StringValue:
-- its text is read when the tile is built (24 Dec: a copy of every tile's text here was 25 MB of a phone's memory)
local tiles = {}
local centre = {}
local loadOf = {} -- key -> its build radius
local tileSize = 256
local prefixes = { [""] = LOAD, F = FINE }
local function addData(folder: Instance)
	local meta = KD.meta(folder)
	if not meta then
		return
	end
	tileSize = meta.tile
	local pre = if meta.load then "S" else ""
	if meta.load then
		prefixes[pre] = meta.load
	end
	for _, v in folder:GetChildren() do
		if v:IsA("StringValue") and v.Name ~= "Meta" then
			local i, j = string.match(v.Name, "^(%-?%d+)_(%-?%d+)$")
			if i then
				local key = pre .. v.Name
				tiles[key] = tiles[key] or {}
				local d = { v = v, meta = meta, i = tonumber(i), j = tonumber(j) }
				table.insert(tiles[key], d)
				centre[key] = Vector2.new((tonumber(i) + 0.5) * meta.tile, (tonumber(j) + 0.5) * meta.tile)
				loadOf[key] = meta.load or LOAD
				if not meta.load then
					local fine = "F" .. v.Name
					tiles[fine] = tiles[fine] or {}
					table.insert(tiles[fine], d)
					centre[fine], loadOf[fine] = centre[key], FINE
				end
			end
		end
	end
end
for _, f in root:GetChildren() do
	if f:IsA("Folder") and string.sub(f.Name, 1, 5) == "Data_" then
		addData(f)
	end
end

-- (2026-11-17, the venues on the 1:1 map) nothing is built inside the boxes of ReplicatedStorage.YgnKit.KeepOut (venue lots
-- and the buildings their lots replaced, tools/yangon/YangonSites.luau): those parts are taken out once a tile is built
local keepOut = {}
do
	local ko = root:FindFirstChild("KeepOut")
	for _, b in (if ko then ko:GetChildren() else {}) do
		if b:IsA("BasePart") then
			table.insert(keepOut, { cf = b.CFrame:Inverse(), hx = b.Size.X / 2, hz = b.Size.Z / 2, c = Vector2.new(b.Position.X, b.Position.Z), r = Vector2.new(b.Size.X, b.Size.Z).Magnitude / 2 })
		end
	end
end
local function clearKeepOut(f: Instance, key: string)
	local mine = {}
	for _, k in keepOut do
		if (k.c - centre[key]).Magnitude < k.r + 400 then -- (a tile is at most 256 across)
			table.insert(mine, k)
		end
	end
	if #mine == 0 then
		return
	end
	-- (30 Dec) so do the cables that hung on what the box took out: they ended in the air (Optima)
	for _, d in f:GetDescendants() do
		if d:IsA("Beam") then
			for _, at in { d.Attachment0, d.Attachment1 } do
				for _, k in mine do
					local l = k.cf * (at :: Attachment).WorldPosition
					if math.abs(l.X) < k.hx + 1 and math.abs(l.Z) < k.hz + 1 then
						d:Destroy()
						break
					end
				end
				if not d.Parent then
					break
				end
			end
		end
	end
	local poles = {} -- (30 Dec) a pole inside the box went, its lamp hung just outside and stayed in the air: both go
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			-- (1 Jan) washing and awnings stand out from the wall: outside the box while their house was inside it
			local out = if d.Name:sub(1, 4) == "HNG_" then 5 else 0
			for _, k in mine do
				local l = k.cf * d.Position
				local more = if math.min(k.hx, k.hz) > 8 then out else 0
				if math.abs(l.X) < k.hx + more and math.abs(l.Z) < k.hz + more then
					if d.Name:sub(1, 9) == "SCO_ppole" then
						table.insert(poles, { d.Name:sub(5), d.Position })
					end
					d:Destroy()
					break
				end
			end
		end
	end
	if #poles > 0 then
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") and d.Name:find("^S%u%u_ppole") then
				for _, g in poles do
					local v = d.Position - g[2]
					if d.Name:sub(5) == g[1] and Vector2.new(v.X, v.Z).Magnitude < 8 then
						d:Destroy()
						break
					end
				end
			end
		end
	end
end

local near = Instance.new("Folder")
near.Name = "YgnKitNear"
near.Parent = workspace

-- shells by tile (they stream in and out with StreamingEnabled)
local shells = {} -- key -> { [part] = true }
local built = {} -- key -> true once built
local function hide(q: BasePart, on: boolean)
	q.LocalTransparencyModifier = if on then 1 else 0
	for _, t in q:GetChildren() do
		if t:IsA("Texture") or t:IsA("Decal") then
			t.Transparency = if on then 1 else 0
		end
	end
end
local function watchShells(folder: Instance)
	local function add(d: Instance)
		if d:IsA("BasePart") then
			local key = d:GetAttribute("T")
			if key then
				shells[key] = shells[key] or {}
				shells[key][d] = true
				if built[key] then
					hide(d, true)
				end
			end
		end
	end
	for _, d in folder:GetDescendants() do
		add(d)
	end
	folder.DescendantAdded:Connect(add)
	folder.DescendantRemoving:Connect(function(d)
		local key = d:GetAttribute("T")
		if key and shells[key] then
			shells[key][d] = nil
		end
	end)
end
task.spawn(function()
	local y = workspace:WaitForChild("Yangon1to1", 120)
	local b = y and y:WaitForChild("Buildings", 60)
	local sh = b and b:WaitForChild("Shell", 60)
	if sh then
		watchShells(sh)
	end
end)
-- (2026-11-16, greenery) the far looks of the big trees (Workspace.Yangon1to1.Green.Far, attribute T) hide the same way
-- once their tile's real trees (ReplicatedStorage.YgnKit.Data_<district>G) are built
task.spawn(function()
	local y = workspace:WaitForChild("Yangon1to1", 120)
	local g = y and y:WaitForChild("Green", 60)
	local far = g and g:WaitForChild("Far", 60)
	if far then
		watchShells(far)
	end
end)

local folders = {} -- key -> Folder
local jobs = {} -- key -> { job, job, ... }, k
local queue = {} -- keys waiting, nearest first

local function setShells(key: string, on: boolean)
	local set = shells[key]
	if set then
		for q in set do
			hide(q, on)
		end
	end
end

-- (2026-11-19, owner: "lag spikes") a teleport took ~30 tiles (~6,000 parts) down in one frame (100-230 ms): a tile
-- that goes is taken down a batch of parts at a time, inside the same frame budget as the building
local dying = {}
local function unload(key: string)
	if folders[key] then
		table.insert(dying, folders[key])
		folders[key] = nil
	end
	jobs[key] = nil
	for _, d in tiles[key] do
		d.text = nil
	end
	if built[key] then
		built[key] = nil
		setShells(key, false)
	end
end

local stopped = false
local lastPos: Vector3? = nil
local lastT, vel = 0, Vector2.zero
local AHEAD = 2.5 -- s of look-ahead at the camera's speed
local mult = 1
local function readMult()
	local plr = Players.LocalPlayer
	local v = plr and plr:GetAttribute("RenderDist")
	mult = if type(v) == "number" and v > 0 then v elseif LowEnd.on then 0.5 else 1
	lastPos = nil -- (re-check the tiles on the next beat)
end
if Players.LocalPlayer then
	readMult()
	Players.LocalPlayer:GetAttributeChangedSignal("RenderDist"):Connect(readMult)
end
local function refresh()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local p = cam.CFrame.Position
	-- (27 Nov, owner: "when u go fast, the streetlights ... take time to load") tiles load round where the camera will be
	-- in AHEAD s too, nearest to that point first
	local now = os.clock()
	if lastPos and now > lastT then
		local v = (p - lastPos) / (now - lastT)
		vel = if v.Magnitude > 600 then Vector2.zero else Vector2.new(v.X, v.Z)
	end
	lastPos, lastT = p, now
	local here = Vector2.new(p.X, p.Z)
	local ahead = here + vel * AHEAD
	for key in folders do
		local keep = loadOf[key] * mult + (UNLOAD - LOAD)
		if (centre[key] - here).Magnitude > keep and (centre[key] - ahead).Magnitude > keep then
			unload(key)
		end
	end
	table.clear(queue)
	local r = math.ceil(LOAD * mult / tileSize) + 1
	local seen = {}
	for _, c in { here, ahead } do
		local ci, cj = math.floor(c.X / tileSize), math.floor(c.Y / tileSize)
		for i = ci - r, ci + r do
			for j = cj - r, cj + r do
				for pre in prefixes do
					local key = pre .. i .. "_" .. j
					if tiles[key] and not folders[key] and not seen[key] and (centre[key] - c).Magnitude <= loadOf[key] * mult then
						seen[key] = true
						table.insert(queue, key)
					end
				end
			end
		end
	end
	table.sort(queue, function(a, b)
		return (centre[a] - ahead).Magnitude < (centre[b] - ahead).Magnitude
	end)
end

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	if stopped then
		return
	end
	local plr = Players.LocalPlayer
	if plr and plr:GetAttribute("KitStreamOff") then
		stopped = true
		for key in folders do
			unload(key)
		end
		for _, f in dying do
			f:Destroy()
		end
		table.clear(dying)
		return
	end
	acc += dt
	local cam = workspace.CurrentCamera
	if (acc > 0.3 or not lastPos) and cam and (not lastPos or (cam.CFrame.Position - lastPos).Magnitude > 24) then
		acc = 0
		refresh()
	end
	local t0 = os.clock()
	while dying[1] and (os.clock() - t0) * 1000 < FRAME_MS do
		local f = dying[#dying]
		local kids = f:GetChildren()
		if #kids == 0 then
			f:Destroy()
			table.remove(dying)
		else
			for i = 1, math.min(#kids, 100) do
				kids[i]:Destroy()
			end
		end
	end
	-- start the nearest waiting tile, then keep building until the frame's budget is spent (twice the budget at speed)
	local budget = if vel.Magnitude < 20 then FRAME_MS elseif LowEnd.on then LOW_MS elseif vel.Magnitude > 60 then FRAME_MS * 2 else FRAME_MS
	while (os.clock() - t0) * 1000 < budget do
		local key = next(jobs)
		if not key then
			local nk = table.remove(queue, 1)
			if not nk then
				break
			end
			local f = Instance.new("Folder")
			f.Name = nk
			f.Parent = near
			folders[nk] = f
			local list = {}
			for _, d in tiles[nk] do
				-- (the half built first leaves the laid-out text for the other: laying a dense tile out takes up to 160 ms)
				local half = if d.meta.load then nil elseif string.sub(nk, 1, 1) == "F" then "fine" else "main"
				local job = KD.job(d.text or d.v.Value, d.i, d.j, d.meta, T, f, half)
				table.insert(list, job)
				if half then
					job.home = d
				end
			end
			jobs[nk] = list
			key = nk
		end
		local list = jobs[key]
		local job = list[1]
		if job == nil or job:step(STEP_PARTS, t0 + budget / 1000) then
			if job then
				table.remove(list, 1)
				if job.home then
					job.home.text = if job.home.text then nil else job.s
				end
			end
			if #list == 0 then
				jobs[key] = nil
				clearKeepOut(folders[key], key)
				built[key] = true
				if folders[key] then
					folders[key]:SetAttribute("Built", true) -- (25 Nov) YangonRoadside waits for this before placing poles
				end
				setShells(key, true)
			end
		end
	end
end)
