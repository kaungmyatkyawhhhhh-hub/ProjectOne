--[[ BoxDump31 (Studio, Edit; only reads). Every invisible road box as compact text into Studio's own log, so nobody has to copy it.
	paste as it is, wait about a minute, then ask:  return _G.BoxDump31      until it says DONE
	then on this PC:  python build/swarm31/floor/from_log.py        (reads the newest Studio log -> data/live.npz, says what is missing)
A record = 27 characters, each number 3 characters in base 87 (thickness 2): x, y, z of the middle from the page's corner / turn (yaw, pitch, roll) / size x y z / kind. ]]
local ALPHA = {}
for i = 33, 126 do
	if not string.find("\\\"'<>&`", string.char(i), 1, true) then table.insert(ALPHA, string.char(i)) end
end
local N = #ALPHA
local function enc(v, places)
	local i = math.clamp(math.floor(v + 0.5), 0, N ^ places - 1)
	local s = ""
	for _ = 1, places do
		s = ALPHA[i % N + 1] .. s
		i //= N
	end
	return s
end
local roads = workspace.Yangon1to1.Roads
_G.BoxDump31 = "running"
task.spawn(function()
	local ok, why = pcall(function()
		local by, folders, order, total, last = {}, {}, {}, 0, os.clock()
		local function rest() if os.clock() - last > 0.08 then task.wait() last = os.clock() end end
		local list = {}
		for _, c in roads:GetChildren() do
			if c.Name ~= "Meshes" then
				table.insert(list, c)
				for _, p in c:GetDescendants() do table.insert(list, p) end
			end
		end
		for _, p in list do
			local kind = p:IsA("BasePart") and p:GetAttribute("RoadBox")
			if kind then
				local q, s = p.Position, p.Size
				local f = p.Parent.Name
				if not folders[f] then table.insert(order, f) folders[f] = #order end
				local cx, cz = q.X // 1024, q.Z // 1024
				local key = folders[f] .. " " .. cx .. " " .. cz
				by[key] = by[key] or {}
				local rx, ry, rz = p.CFrame:ToEulerAnglesYXZ()
				kind = string.sub(tostring(kind), 1, 1)
				table.insert(by[key], enc((q.X - cx * 1024) * 500, 3) .. enc((q.Y + 200) * 500, 3) .. enc((q.Z - cz * 1024) * 500, 3)
					.. enc((ry + math.pi) * 1e5, 3) .. enc((rx + math.pi) * 1e5, 3) .. enc((rz + math.pi) * 1e5, 3)
					.. enc(s.X * 100, 3) .. enc(s.Y * 100, 2) .. enc(s.Z * 100, 3) .. (if p.CanCollide then kind else string.lower(kind)))
				total += 1
			end
			rest()
		end
		print("[BoxDump31] BEGIN " .. total)
		for i, f in order do print("[BoxDump31] FOLDER " .. i .. " " .. f) end
		local pages = 0
		for key, l in by do
			for i = 1, #l, 30 do -- (the log cuts a line at 1,022)
				local t = table.concat(l, "", i, math.min(i + 29, #l))
				pages += 1
				print("[BoxDump31] B " .. key .. " " .. #t // 27 .. " " .. t)
				if pages % 20 == 0 then task.wait() end
			end
		end
		print("[BoxDump31] END " .. total .. " " .. pages)
		_G.BoxDump31 = "DONE " .. total .. " boxes, " .. pages .. " pages"
	end)
	if not ok then _G.BoxDump31 = "ERROR " .. tostring(why) end
end)
return "started"
