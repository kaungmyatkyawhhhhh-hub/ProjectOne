--[[
	DeckTrim37 (Studio, Edit; 2 Jan 2027, owner: "theres like an invisible wall / slope and my car got under it and its compressed").
	The invisible floor plates of a flyover are wider than the flyover: where a side road runs beside it they stuck out over that road,
	2 to 7 studs up, and pressed the car down. T.scan() looks straight up from every lane (HIGH studs, half a car to both sides),
	T.trim() cuts the plates back there, as far as the lane on top can spare: after each cut every lane near it must still have its
	floor, else the cut gets smaller or is put back. T.walls() after it: no plate past the flyover's own wall. All run in the background: read T.said, T.busy. Plates a road really passes
	under (cut over 10 studs) are left and listed in T.left. T.back = the plates as they were (T.undo()).
]]
local V = Vector3.new
local HIGH, HALF, KEEP = 7.5, 3.6, 3
local T = { said = "", busy = false, hit = {}, left = {}, back = {} }
local map = workspace.Yangon1to1
local rp = RaycastParams.new()
rp.RespectCanCollide = true

local lanes
local function allLanes()
	if not lanes then
		lanes = {}
		for _, m in game.ReplicatedStorage.Shared:GetChildren() do
			if m.Name:match("^YangonLanes1to1_%d+$") then
				local d = require(m)
				for _, l in d.lanes or d.Lanes or d do
					if type(l) == "table" and l.pts and not l.skip then
						table.insert(lanes, l)
					end
				end
			end
		end
	end
	return lanes
end
local function walk(step: number, f: (Vector3, Vector3, any) -> ())
	for n, l in allLanes() do
		local p = l.pts
		for k = 1, #p // 3 - 1 do
			local a, b = V(p[3 * k - 2], p[3 * k - 1], p[3 * k]), V(p[3 * k + 1], p[3 * k + 2], p[3 * k + 3])
			local d = (b - a).Magnitude
			if d > 0.5 then
				local r = (b - a).Unit:Cross(Vector3.yAxis)
				for i = 0, d // step do
					f(a:Lerp(b, math.min(1, i * step / d)), r, l)
				end
			end
		end
		if n % 4 == 0 then
			task.wait()
		end
	end
end
local function plate(p: Instance): boolean
	return p:IsA("BasePart") and p ~= workspace.Terrain and math.min(p.Size.X, p.Size.Z) > 5 and p.Size.Y < 4
		and (p.Parent.Name == "Collide" or p.Parent.Name:find("Floor31") ~= nil)
end
local function above(q: Vector3): RaycastResult?
	local u = workspace:Raycast(q + V(0, 0.3, 0), V(0, HIGH, 0), rp)
	return if u and u.Distance > 0.4 and plate(u.Instance) then u else nil
end
function T.scan()
	T.busy, T.hit = true, {}
	task.spawn(function()
		walk(6, function(at, r, l)
			for _, w in { -HALF, 0, HALF } do
				local g = workspace:Raycast(at + r * w + V(0, 2.2, 0), V(0, -6, 0), rp)
				if g and math.abs(g.Position.Y - at.Y) < 1.5 and above(g.Position) then
					table.insert(T.hit, g.Position)
				end
			end
		end)
		T.said, T.busy = "hits " .. #T.hit, false
	end)
end
function T.trim()
	T.busy, T.left = true, {}
	task.spawn(function()
		local ok, e = pcall(function()
			local cell, grid = {}, {}
			for _, q in T.hit do
				for dx = -3, 3 do
					for dz = -3, 3 do
						cell[(q.X // 32 + dx) .. "," .. (q.Z // 32 + dz)] = true
					end
				end
			end
			walk(4, function(at, r)
				if cell[(at.X // 32) .. "," .. (at.Z // 32)] then
					for _, s in { -KEEP, 0, KEEP } do
						local a = at + r * s
						local g = workspace:Raycast(a + V(0, 2.2, 0), V(0, -6, 0), rp)
						if g then
							local k = (a.X // 64) .. "," .. (a.Z // 64)
							grid[k] = grid[k] or {}
							table.insert(grid[k], { a, g.Position.Y })
						end
					end
				end
			end)
			local function lost(c: Vector3, rad: number): boolean
				local n = math.ceil(rad / 64)
				for dx = -n, n do
					for dz = -n, n do
						for _, p in grid[(c.X // 64 + dx) .. "," .. (c.Z // 64 + dz)] or {} do
							local r = workspace:Raycast(p[1] + V(0, 2.2, 0), V(0, -6, 0), rp)
							if not r or (r.Position.Y < p[2] - 0.7 and r.Position.Y < p[1].Y - 1) then
								return true
							end
						end
					end
				end
				return false
			end
			local done, skip = 0, {}
			for round = 1, 10 do
				local by, any = {}, false
				for _, q in T.hit do
					local u = above(q)
					if u and not skip[u.Instance] then
						by[u.Instance] = by[u.Instance] or {}
						table.insert(by[u.Instance], u.Instance.CFrame:PointToObjectSpace(q))
					end
				end
				for p, L in by do
					local hx, hz, cf, size = p.Size.X / 2, p.Size.Z / 2, p.CFrame, p.Size
					local cl, cr, z0, z1 = 0, 0, 1e9, -1e9
					for _, l in L do
						if l.X > 0 then
							cr = math.max(cr, hx - l.X + 0.4)
						else
							cl = math.max(cl, l.X + hx + 0.4)
						end
						z0, z1 = math.min(z0, l.Z - 9), math.max(z1, l.Z + 9)
					end
					skip[p] = true
					if cl > 10 or cr > 10 or cl + cr > size.X - 6 then
						table.insert(T.left, string.format("under it: %.0f, %.0f, %.0f", cf.X, cf.Y, cf.Z))
						continue
					end
					z0, z1 = math.max(z0, -hz), math.min(z1, hz)
					local good = false
					for less = 0, math.max(cl, cr) - 0.4, 0.5 do
						local a, b, new = math.max(0, cl - less), math.max(0, cr - less), {}
						local function piece(x0, x1, za, zb)
							if zb - za > 0.3 then
								local q = p:Clone()
								q.Size = V(x1 - x0, size.Y, zb - za)
								q.CFrame = cf * CFrame.new((x0 + x1) / 2, 0, (za + zb) / 2)
								q:SetAttribute("Trim37", true)
								q.Parent = p.Parent
								table.insert(new, q)
								return q
							end
							return nil
						end
						local par = p.Parent
						piece(-hx, hx, -hz, z0)
						local mid = piece(-hx + a, hx - b, z0, z1)
						piece(-hx, hx, z1, hz)
						p.Parent = nil
						if lost(cf.Position, size.Magnitude / 2 + 8) then
							for _, q in new do
								q:Destroy()
							end
							p.Parent = par
						else
							if less > 0 and mid then
								skip[mid] = true
							end
							table.insert(T.back, { p, par, new })
							done += 1
							any, good = true, true
							break
						end
					end
					if not good then
						table.insert(T.left, string.format("no room: %.0f, %.0f, %.0f", cf.X, cf.Y, cf.Z))
					end
					task.wait()
				end
				if not any then
					break
				end
			end
			local n = 0
			for _, q in T.hit do
				n += if above(q) then 1 else 0
			end
			T.said = "cut " .. done .. ", hits left " .. n .. " of " .. #T.hit .. ", plates left alone " .. #T.left
		end)
		if not ok then
			T.said = "FAILED " .. tostring(e)
		end
		T.busy = false
	end)
end
-- what trim() had no room for: a plate never reaches past the flyover's own wall (the thin 6-stud boxes in Roads.Collide)
function T.walls()
	T.busy = true
	task.spawn(function()
		local ok, e = pcall(function()
			local near = {}
			for _, w in map.Roads.Collide:GetChildren() do
				if w:IsA("BasePart") and w.Size.X <= 1.2 and w.Size.Y > 4 and w.Size.Z > 4 then
					local k = (w.Position.X // 16) .. "," .. (w.Position.Z // 16)
					near[k] = near[k] or {}
					table.insert(near[k], w)
				end
			end
			local function wallBy(q: Vector3): BasePart?
				local best, far = nil, 14
				for dx = -1, 1 do
					for dz = -1, 1 do
						for _, w in near[(q.X // 16 + dx) .. "," .. (q.Z // 16 + dz)] or {} do
							local l = w.CFrame:PointToObjectSpace(q)
							if math.abs(l.Z) < w.Size.Z / 2 + 1 and math.abs(l.X) < far then
								best, far = w, math.abs(l.X)
							end
						end
					end
				end
				return best
			end
			local done, under = 0, 0
			for i, q in T.hit do
				for _ = 1, 6 do
					local u = above(q)
					local p = u and u.Instance
					local w = p and wallBy(q)
					if not p or not w then
						break
					end
					local out = math.sign(w.CFrame:PointToObjectSpace(q).X)
					local mid = math.sign(w.CFrame:PointToObjectSpace(p.Position).X)
					if out == mid then
						under += 1
						break
					end
					local cf, size = p.CFrame, p.Size
					local hx, hz = size.X / 2, size.Z / 2
					local at = cf:PointToObjectSpace(q)
					local za, zb = math.max(-hz, at.Z - 5), math.min(hz, at.Z + 5)
					local lim = hx
					for _, z in { -5, 5 } do -- the wall's outer face at both ends of the slice
						local f = cf:PointToObjectSpace(w.CFrame * V(out * 0.6, 0, z))
						lim = math.min(lim, math.abs(f.X))
					end
					if lim >= math.abs(at.X) or lim < 3 then
						break
					end
					local new = {}
					local function piece(x0, x1, a, b)
						if b - a > 0.3 then
							local c = p:Clone()
							c.Size = V(x1 - x0, size.Y, b - a)
							c.CFrame = cf * CFrame.new((x0 + x1) / 2, 0, (a + b) / 2)
							c:SetAttribute("Trim37", true)
							c.Parent = p.Parent
							table.insert(new, c)
						end
					end
					piece(-hx, hx, -hz, za)
					piece(if at.X < 0 then -lim else -hx, if at.X > 0 then lim else hx, za, zb)
					piece(-hx, hx, zb, hz)
					table.insert(T.back, { p, p.Parent, new })
					p.Parent = nil
					done += 1
				end
				if i % 50 == 0 then
					task.wait()
				end
			end
			local n = 0
			for _, q in T.hit do
				n += if above(q) then 1 else 0
			end
			T.said = "cut at walls " .. done .. ", under a deck " .. under .. ", hits left " .. n
		end)
		if not ok then
			T.said = "FAILED " .. tostring(e)
		end
		T.busy = false
	end)
end
-- the same fault outside the traffic's lines: looks along every flyover wall, on the side without a lane at deck height, for a plate with
-- road or ground 1 to 7 studs under it. Fills T.hit: run T.walls() after it
function T.edges()
	T.busy, T.hit = true, {}
	task.spawn(function()
		local ok, e = pcall(function()
			local grid = {}
			walk(5, function(at)
				local k = (at.X // 16) .. "," .. (at.Z // 16)
				grid[k] = grid[k] or {}
				table.insert(grid[k], at)
			end)
			local function used(q: Vector3): boolean -- a lane at this height within 9 studs (without it: 2,600 cuts over plain ground)
				for dx = -1, 1 do
					for dz = -1, 1 do
						for _, at in grid[(q.X // 16 + dx) .. "," .. (q.Z // 16 + dz)] or {} do
							if math.abs(at.Y - q.Y) < 1.5 and ((at - q) * V(1, 0, 1)).Magnitude < 9 then
								return true
							end
						end
					end
				end
				return false
			end
			local n = 0
			for _, w in map.Roads.Collide:GetChildren() do
				if w:IsA("BasePart") and w.Size.X <= 1.2 and w.Size.Y > 4 and w.Size.Z > 4 then
					local side = {} -- a lane at deck height on this side of the wall, 2.5 to 14 studs off
					for dx = -1, 1 do
						for dz = -1, 1 do
							for _, at in grid[(w.Position.X // 16 + dx) .. "," .. (w.Position.Z // 16 + dz)] or {} do
								local l = w.CFrame:PointToObjectSpace(at)
								if math.abs(l.Z) < 8 and math.abs(l.X) > 2.5 and math.abs(l.X) < 14 and math.abs(l.Y) < 3.2 then
									side[math.sign(l.X)] = true
								end
							end
						end
					end
					for _, s in { -1, 1 } do
						if side[-s] and not side[s] then
							for _, z in { -3, 0, 3 } do
								for _, d in { 2, 4, 6, 9, 12 } do
									local u = workspace:Raycast((w.CFrame * V(s * d, 0, z)) + V(0, 4, 0), V(0, -9, 0), rp)
									if u and plate(u.Instance) then
										local q = u.Position - V(0, u.Instance.Size.Y + 0.1, 0)
										local g = workspace:Raycast(q, V(0, -7, 0), rp)
										if g and g.Distance > 0.5 and used(g.Position) and above(g.Position) then
											table.insert(T.hit, g.Position)
										end
									end
								end
							end
						end
					end
					n += 1
					if n % 100 == 0 then
						task.wait()
					end
				end
			end
			T.said = "hits at walls " .. #T.hit .. " of " .. n .. " walls"
		end)
		if not ok then
			T.said = "FAILED " .. tostring(e)
		end
		T.busy = false
	end)
end
function T.undo()
	for i = #T.back, 1, -1 do
		for _, q in T.back[i][3] do
			q:Destroy()
		end
		T.back[i][1].Parent = T.back[i][2]
	end
	T.back = {}
end
return T
