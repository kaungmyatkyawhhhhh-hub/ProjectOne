--!nocheck
--[[
	LeftoverWalls (Studio, Edit, no turn needed; 27 Dec 2026). A KeepOut box takes out the kit pieces whose CENTRE is inside it.
	A box as big as the old house's plan leaves that house's outer walls standing: their centres lie a hand's width outside
	(seen at the Novotel: a 13-storey shell through its side). This finds such walls for every box.

	local W = loadstring(<this file>)()   W.start()   -- in the background; W.say() until DONE
	W.rows = { { box, away, near, ox, oz, tall } }: "near" = the walls that look away from the box (the old house's own: seen at the
	Novotel, 25 of them); "away" = a neighbour's walls that look at it (leave those). Remedy: make that box a little bigger
	(attribute WasSize keeps the old size). 27 Dec: 396 boxes, only the Novotel had leftovers in number; it got 16 x 13 studs more.
]]
local W = { rows = {}, state = "not started", RING = 7 }
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("YgnKit", 5)

function W.say()
	local t = {}
	for _, r in W.rows do
		table.insert(t, string.format("%s at (%.0f, %.0f) %.0fx%.0f: %d walls away / %d towards, out %.1f x %.1f z, tall %.0f, %s", r.box.Name, r.box.Position.X, r.box.Position.Z, r.box.Size.X, r.box.Size.Z, r.away, r.near, r.ox, r.oz, r.tall, r.names))
	end
	return W.state .. "\n" .. table.concat(t, "\n")
end

local function run()
	local KD = require(RS.Shared.YangonKitData:Clone())
	local T = KD.index(root.Templates)
	local tiles, size = {}, 256
	for _, f in root:GetDescendants() do
		if f:IsA("Folder") and string.match(f.Name, "^Data_P%d+$") then
			local meta = KD.meta(f)
			size = meta.tile
			for _, v in f:GetChildren() do
				local i, j = string.match(v.Name, "^(%-?%d+)_(%-?%d+)$")
				if v:IsA("StringValue") and i then
					table.insert(tiles, { v = v, i = tonumber(i), j = tonumber(j), meta = meta })
				end
			end
		end
	end
	local boxes = {}
	for _, b in root.KeepOut:GetChildren() do
		if b:IsA("BasePart") then
			table.insert(boxes, { b = b, inv = b.CFrame:Inverse(), hx = b.Size.X / 2, hz = b.Size.Z / 2, c = Vector2.new(b.Position.X, b.Position.Z), r = Vector2.new(b.Size.X, b.Size.Z).Magnitude / 2, away = 0, near = 0, ox = 0, oz = 0, tall = 0, names = {} })
		end
	end
	local todo = {}
	for _, t in tiles do
		local c = Vector2.new((t.i + 0.5) * size, (t.j + 0.5) * size)
		local mine = {}
		for _, k in boxes do
			if (k.c - c).Magnitude < k.r + 400 then
				table.insert(mine, k)
			end
		end
		if #mine > 0 then
			table.insert(todo, { t = t, mine = mine })
		end
	end
	local clock = os.clock()
	for n, job in todo do
		W.state = string.format("tile %d of %d", n, #todo)
		local f = Instance.new("Folder")
		local j = KD.job(job.t.v.Value, job.t.i, job.t.j, job.t.meta, T, f)
		while not j:step(400, os.clock() + 0.02) do
			if os.clock() - clock > 0.03 then
				task.wait()
				clock = os.clock()
			end
		end
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") and string.sub(d.Name, 1, 3) == "KGG" and d.Size.Y > 9 then
				local inside = false
				for _, k in job.mine do
					local l = k.inv * d.Position
					if math.abs(l.X) < k.hx and math.abs(l.Z) < k.hz then
						inside = true
						break
					end
				end
				if not inside then
					for _, k in job.mine do
						local l = k.inv * d.Position
						local dx, dz = math.abs(l.X) - k.hx, math.abs(l.Z) - k.hz
						if dx < W.RING and dz < W.RING then
							local out = if dx > dz then k.b.CFrame.RightVector * math.sign(l.X) else k.b.CFrame.LookVector * -math.sign(l.Z)
							local face = d.CFrame.LookVector:Dot(out)
							if math.abs(face) > 0.8 then
								if face > 0 then
									k.away += 1
								else
									k.near += 1
								end
								k.ox, k.oz = math.max(k.ox, dx), math.max(k.oz, dz)
								k.tall = math.max(k.tall, d.Size.Y)
								k.names[if face > 0 then "+" else "-"] = d.Name .. string.format("(%.0f,%.0f)", d.Position.X, d.Position.Z)
							end
						end
					end
				end
			end
		end
		f:Destroy()
		if os.clock() - clock > 0.03 then
			task.wait()
			clock = os.clock()
		end
	end
	for _, k in boxes do
		if k.away + k.near > 0 then
			table.insert(W.rows, { box = k.b, away = k.away, near = k.near, ox = k.ox, oz = k.oz, tall = k.tall, names = (k.names["+"] or "") .. " " .. (k.names["-"] or "") })
		end
	end
	table.sort(W.rows, function(a, b)
		return a.away + a.near > b.away + b.near
	end)
	W.state = string.format("DONE: %d boxes, %d tiles, %d boxes with walls in the ring", #boxes, #todo, #W.rows)
end

function W.start()
	task.spawn(function()
		local ok, err = pcall(run)
		if not ok then
			W.state = "BROKE " .. tostring(err)
		end
	end)
	return "started"
end
return W
