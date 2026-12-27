--[[ PlateScan (Studio, Edit; 27 Dec 2026): the real outline of a car's nose or tail, for a row in shared/PlateSpots.lua.
	Car parts have simple box collisions, so workspace:Raycast hits a box in front of the bodywork. This casts on the meshes
	themselves. The car stands under the Studio camera: nothing goes to the shared edit server (three test cars built in
	Workspace were followed by three lost connections on 27 Dec).
	  local S = loadstring(source)()
	  S.car("lambrini_lp750", CFrame.new(35470, 341.5, 27880))      -- a car with its plates, to look at
	  print(S.outline("lambrini_lp750", -1))   -- -1 the front, 1 the rear: height, then how far in at x -0.5 / 0 / 0.5
	  print(S.row("lambrini_lp750", -1, 0.62, 0)) -- the row for a plate with its middle 0.62 studs up, tilt 0
	  print(S.map("lambrini_lp750", 1))        -- the bodywork round the row's plate, in 1/100 stud: + sticks out in front of it
	  S.fitAll()  S.say()                      -- every row against the bodywork: is a corner of the plate cut off, does it hang in the air?
	  S.clear() ]]
local AS, RS = game:GetService("AssetService"), game:GetService("ReplicatedStorage")
local CarSkin = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.CarSkin)
local CarBuilder, Cars = require(RS.Shared.CarBuilder), require(RS.Shared.Cars)
local XS = { -0.5, 0, 0.5 }
local S, seen = {}, {}
local hold = workspace.CurrentCamera:FindFirstChild("_Plates") or Instance.new("Folder")
hold.Name, hold.Archivable = "_Plates", false
hold.Parent = workspace.CurrentCamera

function S.clear()
	hold:ClearAllChildren()
end
function S.car(id, at)
	local m = CarBuilder.build(Cars.get(id), { anchored = true, interior = false })
	m:SetAttribute("Plate", "2J-5774")
	m:PivotTo(at)
	m.Parent = hold -- (before CarSkin: it needs the car in the world)
	CarSkin.apply(m, true)
	return m
end
local function reach(cf, h, k)
	return math.abs(cf.RightVector[k]) * h.X + math.abs(cf.UpVector[k]) * h.Y + math.abs(cf.LookVector[k]) * h.Z
end
local function scan(id, side)
	local key = id .. side
	if seen[key] then
		return seen[key]
	end
	local m = S.car(id, CFrame.new(35470, 641.5, 27880))
	local g = m.PrimaryPart.CFrame * CFrame.new(0, -m:GetAttribute("Height") / 2, 0)
	local lo, hi, near = math.huge, -math.huge, {}
	for _, d in m.Skin:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "PlateText" and d.Name ~= "PlateBack" then
			local c = g:ToObjectSpace(d.CFrame)
			local r = reach(c, d.Size / 2, "Z")
			lo, hi = math.min(lo, c.Z - r), math.max(hi, c.Z + r)
		end
	end
	local far = if side > 0 then hi else -lo
	for _, d in m.Skin:GetDescendants() do
		if d:IsA("MeshPart") and d.MeshId ~= "" and d.Transparency < 0.5 then
			local c = g:ToObjectSpace(d.CFrame)
			if c.Z * side + reach(c, d.Size / 2, "Z") > far - 1.6 and math.abs(c.X) - reach(c, d.Size / 2, "X") < 0.6 then
				local ok, em = pcall(function() return AS:CreateEditableMeshAsync(d.MeshContent) end)
				if ok and em then
					table.insert(near, { d = d, em = em, s = d.Size / d.MeshSize:Max(Vector3.one * 1e-6) })
				end
			end
		end
	end
	local rows = {}
	for y = 0.2, 3.41, 0.1 do
		local z = {}
		for i, x in XS do
			local from, dir = g * Vector3.new(x, y, side * (far + 1)), g:VectorToWorldSpace(Vector3.new(0, 0, -side * 5))
			for _, c in near do
				local face, p = c.em:RaycastLocal(c.d.CFrame:PointToObjectSpace(from) / c.s, c.d.CFrame:VectorToObjectSpace(dir) / c.s)
				if face then
					z[i] = math.min(z[i] or math.huge, far - g:PointToObjectSpace(c.d.CFrame * (p * c.s)).Z * side)
				end
			end
		end
		table.insert(rows, { y = y, z = z })
		task.wait()
	end
	for _, c in near do
		c.em:Destroy()
	end
	m:Destroy()
	seen[key] = { rows = rows, len = hi - lo }
	return seen[key]
end
function S.outline(id, side)
	local e, out = scan(id, side), {}
	for _, r in e.rows do
		local t = {}
		for i in XS do
			t[i] = if r.z[i] then ("%.2f"):format(r.z[i]) else "--"
		end
		table.insert(out, ("%.1f  %s"):format(r.y, table.concat(t, " / ")))
	end
	return ("%s, length %.2f\n%s"):format(id, e.len, table.concat(out, "\n"))
end
function S.row(id, side, up, tilt)
	local e, best = scan(id, side), math.huge
	for _, r in e.rows do
		if math.abs(r.y - up) < 0.27 then
			for i in XS do
				if r.z[i] then
					best = math.min(best, r.z[i] - (r.y - up) * math.tan(math.rad(tilt)))
				end
			end
		end
	end
	return ("{ %.4f, %.4f, %.1f, %.4f, %.4f }"):format(up / e.len, (best - 0.005) / e.len, tilt, 1.04 / e.len, 0.475 / e.len)
end

-- ---- the plate has thickness since 27 Dec: does the bodywork cut through it? The body seen along the plate's own direction
local PlateSpots = require(RS.Shared.PlateSpots)
local STEP, OVER_X, OVER_Y = 0.05, 0.12, 0.3
local maps = {}
local function depth(id, side)
	local key = id .. side
	if maps[key] then
		return maps[key]
	end
	local spot = PlateSpots.of(id)[if side > 0 then "rear" else "front"]
	local t0 = os.clock()
	local m = S.car(id, CFrame.new(35470, 641.5, 27880))
	local root = m.PrimaryPart.CFrame
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, d in m.Skin:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "PlateText" and d.Name ~= "PlateBack" and d.Name ~= "PlateChar" and not (d.Parent and d.Parent.Name == "PlateText") then
			local c = root:ToObjectSpace(d.CFrame)
			local r = Vector3.new(reach(c, d.Size / 2, "X"), reach(c, d.Size / 2, "Y"), reach(c, d.Size / 2, "Z"))
			lo, hi = lo:Min(c.Position - r), hi:Max(c.Position + r)
		end
	end
	local len, t = hi.Z - lo.Z, math.rad(spot[3])
	local n = Vector3.new(0, math.sin(t), side * math.cos(t))
	local at = Vector3.new((lo.X + hi.X) / 2, -m:GetAttribute("Height") / 2 + spot[1] * len, if side > 0 then hi.Z - spot[2] * len else lo.Z + spot[2] * len)
	local frame = root * CFrame.lookAt(at, at + n, Vector3.yAxis)
	local w, h = spot[4] * len, spot[5] * len
	local back = nil -- (as CarSkin does it: a long holder gets a black panel and our plate in its middle)
	if w / h < 1.7 or w / h > 2.8 then
		back = Vector2.new(w, h) * 1.03
		h = math.min(h, w / 2.2)
		w = h * 2.2
	else
		w *= 1.03
		h *= 1.03
	end
	local near, open = {}, 0
	for _, d in m.Skin:GetDescendants() do
		if d:IsA("MeshPart") and d.MeshId ~= "" and d.Transparency < 0.9 and not (d.Name == "PlateText" or d.Parent.Name == "PlateText") then
			local c = frame:ToObjectSpace(d.CFrame)
			local rx, ry = reach(c, d.Size / 2, "X"), reach(c, d.Size / 2, "Y")
			if math.abs(c.X) - rx < w / 2 and math.abs(c.Y) - ry < h / 2 + OVER_Y and c.Z - reach(c, d.Size / 2, "Z") < 0.5 then
				open += 1
				task.spawn(function() -- (all at once: the waiting is for the meshes to load)
					local ok, em = pcall(function() return AS:CreateEditableMeshAsync(d.MeshContent) end)
					if ok and em then
						table.insert(near, { d = d, em = em, s = d.Size / d.MeshSize:Max(Vector3.one * 1e-6), x0 = c.X - rx, x1 = c.X + rx, y0 = c.Y - ry, y1 = c.Y + ry })
					end
					open -= 1
				end)
			end
		end
	end
	while open > 0 do
		task.wait()
	end
	local t1 = os.clock()
	local rows = {}
	local nx, ny = math.ceil((w / 2 + OVER_X) / STEP), math.ceil((h / 2 + OVER_Y) / STEP)
	local dir = frame.LookVector * -1.6
	for j = ny, -ny, -1 do
		local row = {}
		for i = -nx, nx do
			local from, best = frame * Vector3.new(-i * STEP, j * STEP, -1), nil
			for _, c in near do
				if -i * STEP < c.x0 or -i * STEP > c.x1 or j * STEP < c.y0 or j * STEP > c.y1 then
					continue -- (this piece is nowhere near the ray)
				end
				local face, p = c.em:RaycastLocal(c.d.CFrame:PointToObjectSpace(from) / c.s, c.d.CFrame:VectorToObjectSpace(dir) / c.s)
				if face then
					local z = -frame:PointToObjectSpace(c.d.CFrame * (p * c.s)).Z
					best = math.max(best or -9, z)
				end
			end
			row[i] = best or -9
		end
		rows[j] = row
	end
	for _, c in near do
		c.em:Destroy()
	end
	m:Destroy()
	maps[key] = { rows = rows, nx = nx, ny = ny, w = w, h = h, len = len, back = back, spot = spot, meshes = #near, time = ("%.1f+%.1f s"):format(t1 - t0, os.clock() - t1) }
	return maps[key]
end
function S.map(id, side)
	local e, out = depth(id, side), {}
	for j = e.ny, -e.ny, -1 do
		local t = {}
		for i = -e.nx, e.nx do
			local z = e.rows[j][i]
			t[#t + 1] = if z < -5 then "  ." else ("%3d"):format(math.clamp(math.round(z * 100), -99, 99))
		end
		table.insert(out, ("%5.2f %s"):format(j * STEP, table.concat(t, " ")))
	end
	return ("%s %d, plate %.2f x %.2f, %d meshes, %s\n%s"):format(id, side, e.w, e.h, e.meshes, e.time, table.concat(out, "\n"))
end
-- how much of the plate the bodywork covers when it moves dy up and sticks out by `out`; and the air behind its middle
local function covered(e, dy, out, sx, rim)
	local n, bad = 0, 0
	local w, h = e.w * sx / 2, e.h * sx / 2
	for j = -e.ny, e.ny do
		local y = j * STEP
		if math.abs(y - dy) <= h + rim then
			for i = -e.nx, e.nx do
				if math.abs(i * STEP) <= w + 0.01 then
					n += 1
					if e.rows[j][i] > out + 0.045 then
						bad += 1
					end
				end
			end
		end
	end
	return if n > 0 then bad / n else 1
end
local function air(e, dy, out)
	local best = -9
	for j = -e.ny, e.ny do
		if math.abs(j * STEP - dy) <= 0.12 then
			for i = -e.nx, e.nx do
				if math.abs(i * STEP) <= 0.3 then
					best = math.max(best, e.rows[j][i])
				end
			end
		end
	end
	return out - best
end
function S.fit(id, side)
	local e = depth(id, side)
	local now, gap = covered(e, 0, 0, 1, 0.01), air(e, 0, 0)
	local best, cost = nil, math.huge
	for _, sx in { 1, 0.94, 0.88 } do
		for k = -10, 10 do
			for o = -8, 8 do
				local dy, out = k * 0.02, o * 0.02
				local gap2 = air(e, dy, out)
				if gap2 > -0.05 and covered(e, dy, out, sx, 0.03) == 0 then
					local c = math.abs(dy) + math.max(out * 1.5, out * -0.3) + (1 - sx) * 3 + math.max(0, gap2 - 0.05) * 2
					if c < cost then
						best, cost = { dy = dy, out = out, sx = sx, gap = gap2 }, c
					end
				end
			end
		end
	end
	return { now = now, gap = gap, best = best, e = e }
end
S.log, S.busy = {}, nil
function S.fitAll(list)
	local ids = list or {}
	if not list then
		for id in PlateSpots.CARS do
			table.insert(ids, id)
		end
		table.sort(ids)
	end
	S.log = {}
	task.spawn(function()
		for i, id in ids do
			for _, side in { -1, 1 } do
				S.busy = i .. "/" .. #ids .. " " .. id
				local ok, r = pcall(S.fit, id, side)
				local name = id .. (if side > 0 then " rear" else " front")
				if not ok then
					table.insert(S.log, name .. " ERROR " .. tostring(r))
				else
					local b, x = r.best, r.e.spot
					local line = ("%s covered %d%% gap %.2f meshes %d"):format(name, math.round(r.now * 100), r.gap, r.e.meshes)
					if r.now > 0 or r.gap > 0.12 then
						line ..= if b
							then (" -> dy %.2f out %.2f size %.2f gap %.2f = { %.4f, %.4f, %.1f, %.4f, %.4f }"):format(b.dy, b.out, b.sx, b.gap, x[1] + (b.dy * math.cos(math.rad(x[3])) + b.out * math.sin(math.rad(x[3]))) / r.e.len, x[2] + (b.dy * math.sin(math.rad(x[3])) - b.out * math.cos(math.rad(x[3]))) / r.e.len, x[3], x[4] * b.sx, x[5] * b.sx)
							else " -> NO PLACE"
					end
					table.insert(S.log, line)
				end
				task.wait()
			end
		end
		S.busy = "ALL DONE"
	end)
	return #ids .. " cars"
end
function S.say()
	return tostring(S.busy) .. "\n" .. table.concat(S.log, "\n")
end
return S
