--[[
	VenueDress (Studio, Edit; 30 Nov 2026, owner: "insert basic items from tool box to make it looks better",
	"for example benches", "not just for the banks"): street furniture from cleaned Creator Store pieces in
	ServerStorage.StreetPropKit (benches, bins, planters; scripts removed, pivot = bottom middle, LookVector =
	the side people use) along the street fronts of the malls and car showrooms built on 30 Nov.

	A mall's street front = its ground-level Wall skins with a carriageway (RoadBox "R") within 40 studs straight
	out; a showroom's = its GlassFront. Props stand 4.5 studs out from the face, never on a carriageway box, never
	where a collidable part already stands, on ground within 2.5 studs of the wall's foot, not in the middle 22
	studs of a face (the entrance). Each venue's props go in a folder "StreetProps" (undo = delete those folders).

	local D = require(ServerStorage.ClaudeTools.VenueDress:Clone())
	D.kit()          -- normalise the pieces' pivots (once)
	D.run()          -> report
	D.showrooms()    -> report (the car showrooms, on their forecourts)
	D.undo()
]]

local ServerStorage = game:GetService("ServerStorage")

local D = {}

local MALLS = { "JunctionSquare", "HledanCentre", "TimesCity", "CityMallStJohn", "TawWinCentre", "DagonCentre", "SuleSquare", "JunctionCity", "CityMallTamwe" }

local function kitFolder(): Folder
	return ServerStorage:FindFirstChild("StreetPropKit") :: Folder
end

-- pivot: bottom middle of the world box, LookVector = `front`
local function setPivot(m: Model, front: Vector3)
	local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			for _, ox in { -0.5, 0.5 } do
				for _, oy in { -0.5, 0.5 } do
					for _, oz in { -0.5, 0.5 } do
						local w = (p.CFrame * CFrame.new(p.Size.X * ox, p.Size.Y * oy, p.Size.Z * oz)).Position
						mn = mn:Min(w)
						mx = mx:Max(w)
					end
				end
			end
		end
	end
	local b = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
	m.WorldPivot = CFrame.lookAt(b, b + Vector3.new(front.X, 0, front.Z).Unit)
	-- its footprint in its own frame: W across, Dp front to back, H tall
	local pv = m.WorldPivot
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			for _, ox in { -0.5, 0.5 } do
				for _, oy in { -0.5, 0.5 } do
					for _, oz in { -0.5, 0.5 } do
						local l = pv:PointToObjectSpace((p.CFrame * CFrame.new(p.Size.X * ox, p.Size.Y * oy, p.Size.Z * oz)).Position)
						lo = lo:Min(l)
						hi = hi:Max(l)
					end
				end
			end
		end
	end
	m:SetAttribute("W", hi.X - lo.X)
	m:SetAttribute("Dp", hi.Z - lo.Z)
	m:SetAttribute("H", hi.Y - lo.Y)
	-- (the pivot sits mid-box; the box's middle along Z, for placing it clear of a wall)
	m:SetAttribute("Zmid", (hi.Z + lo.Z) / 2)
end

function D.kit(): string
	local f = kitFolder()
	local out = {}
	for _, m in f:GetChildren() do
		if m:IsA("Model") then
			local front = m.WorldPivot.LookVector
			local seat = m:FindFirstChildWhichIsA("Seat", true)
			if seat then
				-- a bench: its front is square to the seat's long side, on the side the seat looks to
				local long = if seat.Size.X >= seat.Size.Z then seat.CFrame.RightVector else seat.CFrame.LookVector
				local n = Vector3.yAxis:Cross(long).Unit
				front = if n:Dot(seat.CFrame.LookVector) >= 0 then n else -n
			end
			setPivot(m, front)
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
					p.CanTouch = false
				end
			end
			table.insert(out, m.Name)
		end
	end
	return "kit: " .. table.concat(out, ", ")
end

local function targets(): { { root: Instance, faces: { BasePart } } }
	local L = workspace.Yangon1to1.Landmarks
	local list = {}
	for _, n in MALLS do
		local m = L:FindFirstChild(n)
		if m then
			local faces = {}
			local lowest = math.huge
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "Wall" then
					lowest = math.min(lowest, d.Position.Y - d.Size.Y / 2)
				end
			end
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "Wall" and d.Position.Y - d.Size.Y / 2 < lowest + 3 and d.Size.X > 30 then
					table.insert(faces, d)
				end
			end
			table.insert(list, { root = m, faces = faces })
		end
	end
	-- (showrooms: D.showrooms, on their own forecourts)
	return list
end

-- the car showrooms (tools/yangon/Dealers.luau): every one has a Forecourt slab in front of its glass, in the
-- showroom's frame (LookVector = towards the road, size X = the front's width, Z = the forecourt's depth). Pieces
-- go on it against the building, beside the door: a planter at each end of the front, then a bench with a bin
-- beside it on each side, all facing the road; the middle third stays free for the cars driving in.
function D.showrooms(): string
	local kit = kitFolder()
	local dealers = workspace.Yangon1to1.Landmarks:FindFirstChild("Dealers")
	local report, total = {}, 0
	for _, m in (if dealers then dealers:GetChildren() else {}) do
		local fc = m:FindFirstChild("Forecourt", true)
		local old = m:FindFirstChild("StreetProps")
		if old then
			old:Destroy()
		end
		if not (fc and fc:IsA("BasePart")) then
			table.insert(report, m.Name .. " -")
			continue
		end
		local folder = Instance.new("Folder")
		folder.Name = "StreetProps"
		local W, FC = fc.Size.X, fc.Size.Z
		local top = fc.Position.Y + fc.Size.Y / 2
		local frame = CFrame.new(fc.Position.X, top, fc.Position.Z) * fc.CFrame.Rotation -- -z = the road side
		local placed = 0
		local function put(name: string, x: number): boolean
			local src = kit:FindFirstChild(name) :: Model?
			if not src then
				return false
			end
			local dp, sw, sh, zm = src:GetAttribute("Dp") or 4, src:GetAttribute("W") or 4, src:GetAttribute("H") or 4, src:GetAttribute("Zmid") or 0
			if math.abs(x) + sw / 2 > W / 2 - 0.5 or dp + 2 > FC then
				return false
			end
			-- against the building: its back edge 1 stud in front of the forecourt's back edge (the glass)
			local zc = FC / 2 - 1 - dp / 2
			local centre = frame * CFrame.new(x, sh / 2 + 0.4, zc)
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Exclude
			op.FilterDescendantsInstances = { folder, fc }
			for _, h in workspace:GetPartBoundsInBox(centre, Vector3.new(sw + 0.6, sh - 0.4, dp + 0.6), op) do
				if h.Transparency < 1 and (h.CanCollide or h.Size.Magnitude > 3) then
					return false
				end
			end
			local c = src:Clone()
			local at = (frame * CFrame.new(x, 0, zc - zm)).Position
			c:PivotTo(CFrame.lookAt(at, at + frame.LookVector))
			c.Parent = folder
			placed += 1
			return true
		end
		for _, sx in { -1, 1 } do
			-- a planter at the end of the front, then a bench and its bin towards the door
			put("Planter", sx * (W / 2 - 3))
			local bx = sx * (W / 2 - 11)
			if math.abs(bx) > W / 6 + 4 and put("Bench", bx) then
				put("Bin", bx - sx * 6)
			end
		end
		if placed > 0 then
			folder.Parent = m
		end
		total += placed
		table.insert(report, m.Name .. " " .. placed)
	end
	return total .. " showroom props: " .. table.concat(report, ", ")
end

function D.run(): string
	local kit = kitFolder()
	local roadRp = RaycastParams.new()
	roadRp.FilterType = Enum.RaycastFilterType.Include
	local rf = {}
	for _, c in workspace.Yangon1to1.Roads:GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(rf, c)
		end
	end
	roadRp.FilterDescendantsInstances = rf
	local function boxAt(x: number, z: number): string?
		local r = workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), roadRp)
		return r and r.Instance:GetAttribute("RoadBox")
	end
	local groundRp = RaycastParams.new()
	groundRp.FilterType = Enum.RaycastFilterType.Exclude
	local report = {}
	local total = 0
	-- (a bench, a bin, a planter, one piece every 16 studs)
	local pattern = { "Bench", "Bin", "Planter" }
	local STEP = 16
	for _, t in targets() do
		local old = t.root:FindFirstChild("StreetProps")
		if old then
			old:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = "StreetProps"
		local cf0, sz0 = (t.root :: any):GetBoundingBox()
		local placed = 0
		for _, w in t.faces do
			local out = (t :: any).out or w.CFrame.LookVector
			if out:Dot(w.Position - cf0.Position) < 0 and not (t :: any).out then
				out = -out
			end
			out = Vector3.new(out.X, 0, out.Z).Unit
			local along = Vector3.yAxis:Cross(out).Unit
			local len = math.abs(w.CFrame.RightVector:Dot(along)) * w.Size.X + math.abs(w.CFrame.LookVector:Dot(along)) * w.Size.Z
			local thick = math.abs(w.CFrame.RightVector:Dot(out)) * w.Size.X + math.abs(w.CFrame.LookVector:Dot(out)) * w.Size.Z
			local foot = w.Position.Y - w.Size.Y / 2
			local mid = Vector3.new(w.Position.X, 0, w.Position.Z)
			-- is this face on a street? a carriageway within 40 studs straight out from 3 points
			local street = 0
			for _, s in { -0.3, 0, 0.3 } do
				for d = 8, 40, 4 do
					local p = mid + along * (len * s) + out * d
					if boxAt(p.X, p.Z) == "R" then
						street += 1
						break
					end
				end
			end
			if street < 2 then
				continue
			end
			local k = 0
			local s = -len / 2 + 6
			while s <= len / 2 - 6 do
				if math.abs(s) > 11 then
					local name = pattern[k % #pattern + 1]
					local src = kit:FindFirstChild(name)
					-- clear of the face by 1.5 studs: the piece's back edge, then its box middle
					local dp = if src then (src:GetAttribute("Dp") or 4) else 4
					local zm = if src then (src:GetAttribute("Zmid") or 0) else 0
					local p = mid + along * s + out * (thick / 2 + 1.5 + dp / 2)
					local pivotAt = p + out * zm -- (the pivot's Z offset from the box middle; -z = front = out)
					local bx = boxAt(p.X, p.Z)
					local ok = src ~= nil and bx ~= "R"
					local gy
					if ok then
						-- (the ground: a level surface near the face's foot; a showroom's own forecourt counts)
						groundRp.FilterDescendantsInstances = { folder }
						local r = workspace:Raycast(Vector3.new(p.X, foot + 6, p.Z), Vector3.new(0, -18, 0), groundRp)
						gy = r and r.Position.Y
						ok = gy ~= nil and (r :: any).Normal.Y > 0.95 and math.abs(gy - foot) < 2.5
					end
					if ok then
						local sw, sh = (src :: Model):GetAttribute("W") or 4, (src :: Model):GetAttribute("H") or 4
						local base = Vector3.new(p.X, (gy :: number) + 0.4 + sh / 2, p.Z)
						local probe = CFrame.lookAt(base, base + out)
						local op = OverlapParams.new()
						op.FilterType = Enum.RaycastFilterType.Exclude
						op.FilterDescendantsInstances = { folder }
						for _, h in workspace:GetPartBoundsInBox(probe, Vector3.new(sw + 0.6, sh - 0.4, dp + 0.6), op) do
							if h.CanCollide and h.Transparency < 1 then
								ok = false
								break
							end
						end
					end
					if ok then
						local c = (src :: Model):Clone()
						local at = Vector3.new(pivotAt.X, gy :: number, pivotAt.Z)
						-- benches face the street (people sit looking out), the rest face out too
						c:PivotTo(CFrame.lookAt(at, at + out))
						c.Parent = folder
						placed += 1
					end
					k += 1
				end
				s += STEP
			end
		end
		if placed > 0 then
			folder.Parent = t.root
		end
		total += placed
		table.insert(report, t.root.Name .. " " .. placed)
	end
	return total .. " props: " .. table.concat(report, ", ")
end

function D.undo(): number
	local n = 0
	for _, d in workspace.Yangon1to1.Landmarks:GetDescendants() do
		if d.Name == "StreetProps" and d:IsA("Folder") then
			d:Destroy()
			n += 1
		end
	end
	return n
end

return D
