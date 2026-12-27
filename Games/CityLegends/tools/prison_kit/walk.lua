-- walk.lua: a way through the prison as steps of a tenth of a second (ways_out.lua, test_prison.lua).
-- dofile(...)(J) -> { path = f(points of ways_out.py, studs a second), free = f(step, t): its gates are open, boards = f(t): the truck takes him }
return function(J)
local DT = 0.1
-- s of standing still: the lid = his hands go there, then a pull every beat; the fuses; taking the handle, and the ride
local LONG = { pull = 0.7 + J.Grate.Pulls * J.Grate.Every, drop = 0.3, ride = 0.5 + J.Cable.Seconds, fuse = 0.8 + 3 * 0.35 }
-- the way as steps of a tenth of a second: { p = his middle, zone, does = what starts here, safe = nothing sees him }
local function path(points, speed)
	local out, last = {}, nil
	local function add(x, y, z, does, safe)
		local p = Vector3.new(x, y + 3, z)
		out[#out + 1] = { p = p, zone = J.zone(p), does = does, safe = safe }
	end
	for _, q in ipairs(points) do
		if type(q) == "string" then
			if q == "truck" then out[#out].does = "truck" goto next end
			for i = 1, math.ceil(LONG[q] / DT) do add(last[1], last[2], last[3], nil, q == "ride" and i > 5) end
			out[#out].does = q
		else
			if last then
				local far = math.sqrt((q[1] - last[1]) ^ 2 + (q[3] - last[3]) ^ 2)
				if q[2] > last[2] then far = math.sqrt(far ^ 2 + (q[2] - last[2]) ^ 2) end
				local n = math.max(1, math.ceil(far / (speed * DT)))
				for i = 1, n do local k = i / n add(last[1] + (q[1] - last[1]) * k, last[2] + (q[2] - last[2]) * k, last[3] + (q[3] - last[3]) * k) end
			else add(q[1], q[2], q[3]) end
			last = q
		end
		::next::
	end
	-- the gates each step goes through
	for i = 2, #out do
		local a, b = out[i - 1].p, out[i].p
		for g, gate in ipairs(J.Gates) do
			local side = gate.turn == 90
			local da, db = side and a.X - gate.at.X or a.Z - gate.at.Z, side and b.X - gate.at.X or b.Z - gate.at.Z
			local off = side and b.Z - gate.at.Z or b.X - gate.at.X
			if ((da < 0) ~= (db < 0) or math.abs(db) < 1.2) and math.abs(off) < gate.wall.X / 2 + 1 and b.Y > gate.at.Y and b.Y < gate.at.Y + gate.wall.Y then
				out[i].gates = out[i].gates or {}
				table.insert(out[i].gates, g)
			end
		end
	end
	return out
end
local function free(step, t)
	for _, g in ipairs(step.gates or {}) do if J.gateOpen(g, t) < 0.75 then return false end end
	return true
end
local function boards(t) local r = t % J.Truck.Every return r < J.Truck.Leave + 0.3 or r > J.Truck.Home + 0.4 end
return { path = path, free = free, boards = boards }
end
